import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';

enum LlmProviderType {
  lmStudio(
    storageKey: 'lm_studio',
    label: 'LM Studio',
    defaultBaseUrl: 'http://127.0.0.1:1234/v1',
  ),
  ollama(
    storageKey: 'ollama',
    label: 'Ollama',
    defaultBaseUrl: 'http://127.0.0.1:11434/v1',
  ),
  llamaServer(
    storageKey: 'llama_server',
    label: 'llama-server',
    defaultBaseUrl: 'http://127.0.0.1:8080/v1',
  ),
  custom(
    storageKey: 'custom',
    label: 'Custom',
    defaultBaseUrl: '',
  );

  const LlmProviderType({
    required this.storageKey,
    required this.label,
    required this.defaultBaseUrl,
  });

  final String storageKey;
  final String label;
  final String defaultBaseUrl;

  static LlmProviderType fromStorageKey(String? key) {
    for (final value in values) {
      if (value.storageKey == key) return value;
    }
    return LlmProviderType.lmStudio;
  }

  static LlmProviderType inferFromBaseUrl(String url) {
    final lower = url.toLowerCase();
    if (lower.contains(':11434') || lower.contains('ollama')) {
      return LlmProviderType.ollama;
    }
    if (lower.contains(':8080') || lower.contains('llama')) {
      return LlmProviderType.llamaServer;
    }
    if (lower.isEmpty || lower.contains(':1234')) {
      return LlmProviderType.lmStudio;
    }
    return LlmProviderType.custom;
  }
}

class LocalLlmModel {
  const LocalLlmModel({
    required this.id,
    this.isLoaded = false,
    this.isEmbedding = false,
    this.subtitle = '',
  });

  final String id;
  final bool isLoaded;
  final bool isEmbedding;
  final String subtitle;
}

class LocalServerProbeResult {
  const LocalServerProbeResult({
    required this.provider,
    required this.baseUrl,
    required this.online,
    this.models = const [],
    this.error,
  });

  final LlmProviderType provider;
  final String baseUrl;
  final bool online;
  final List<LocalLlmModel> models;
  final String? error;
}

class LocalLlmConfig {
  const LocalLlmConfig({
    this.enabled = false,
    this.provider = LlmProviderType.lmStudio,
    this.baseUrl = 'http://127.0.0.1:1234/v1',
    this.model = '',
    this.apiKey = '',
  });

  final bool enabled;
  final LlmProviderType provider;
  final String baseUrl;
  final String model;
  final String apiKey;

  LocalLlmConfig copyWith({
    bool? enabled,
    LlmProviderType? provider,
    String? baseUrl,
    String? model,
    String? apiKey,
  }) {
    return LocalLlmConfig(
      enabled: enabled ?? this.enabled,
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      apiKey: apiKey ?? this.apiKey,
    );
  }
}

class LocalLlmConfigNotifier extends AsyncNotifier<LocalLlmConfig> {
  static const _kEnabled = 'llm_enabled';
  static const _kProvider = 'llm_provider';
  static const _kBaseUrl = 'llm_base_url';
  static const _kModel = 'llm_model';
  static const _kApiKey = 'llm_api_key';

  @override
  Future<LocalLlmConfig> build() async {
    final db = ref.watch(appDatabaseProvider);
    final enabled = (await db.getMeta(_kEnabled)) == 'true';
    final rawBaseUrl = await db.getMeta(_kBaseUrl) ?? 'http://127.0.0.1:1234/v1';
    final rawProvider = await db.getMeta(_kProvider);
    final provider = rawProvider != null
        ? LlmProviderType.fromStorageKey(rawProvider)
        : LlmProviderType.inferFromBaseUrl(rawBaseUrl);
    final baseUrl = LocalLlmService.normalizeBaseUrl(rawBaseUrl, provider);
    final model = await db.getMeta(_kModel) ?? '';
    final apiKey = await db.getMeta(_kApiKey) ?? '';
    return LocalLlmConfig(
      enabled: enabled,
      provider: provider,
      baseUrl: baseUrl,
      model: model,
      apiKey: apiKey,
    );
  }

  Future<void> save(LocalLlmConfig config) async {
    final db = ref.read(appDatabaseProvider);
    final normalizedUrl =
        LocalLlmService.normalizeBaseUrl(config.baseUrl, config.provider);
    final updated = config.copyWith(
      baseUrl: normalizedUrl,
      model: config.model.trim(),
      apiKey: config.apiKey.trim(),
    );

    await db.setMeta(_kEnabled, updated.enabled ? 'true' : 'false');
    await db.setMeta(_kProvider, updated.provider.storageKey);
    await db.setMeta(_kBaseUrl, updated.baseUrl);
    await db.setMeta(_kModel, updated.model);
    await db.setMeta(_kApiKey, updated.apiKey);

    state = AsyncData(updated);
  }
}

final localLlmConfigProvider =
    AsyncNotifierProvider<LocalLlmConfigNotifier, LocalLlmConfig>(
  LocalLlmConfigNotifier.new,
);

class CrisisKeywordDetectedException implements Exception {
  const CrisisKeywordDetectedException();
}

class LlmCancelledException implements Exception {
  const LlmCancelledException();
}

class LlmCancellationToken {
  bool _isCancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _isCancelled;

  void addListener(void Function() listener) {
    if (_isCancelled) {
      listener();
      return;
    }
    _listeners.add(listener);
  }

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    final copy = List<void Function()>.of(_listeners);
    _listeners.clear();
    for (final cb in copy) {
      try {
        cb();
      } catch (_) {}
    }
  }
}

class LocalLlmService {
  const LocalLlmService();

  static final RegExp _crisisPattern = RegExp(
    r'\b(kill myself|end my life|suicide|suicidal|want to die|hurt myself|self[- ]?harm)\b',
    caseSensitive: false,
  );

  static final RegExp _closedThinkPattern = RegExp(
    r'<(think|thought)>[\s\S]*?</\1>',
    caseSensitive: false,
  );

  static final RegExp _unclosedThinkPattern = RegExp(
    r'<(think|thought)>[\s\S]*$',
    caseSensitive: false,
  );

  /// Enforces the pre-request crisis-keyword safety guard before any network I/O.
  static void assertNoCrisisKeywords(String text) {
    if (text.isNotEmpty && _crisisPattern.hasMatch(text)) {
      throw const CrisisKeywordDetectedException();
    }
  }

  /// Normalizes a server URL to an OpenAI-compatible `/v1` base URL.
  static String normalizeBaseUrl(String raw, LlmProviderType provider) {
    final trimmed = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      return provider.defaultBaseUrl.isNotEmpty
          ? provider.defaultBaseUrl
          : 'http://127.0.0.1:1234/v1';
    }
    if (trimmed.toLowerCase().endsWith('/v1')) {
      return trimmed;
    }
    return '$trimmed/v1';
  }

  /// Extracts the server origin (scheme + host + port + optional prefix before `/v1`).
  static String originFromBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final withoutV1 = trimmed.replaceFirst(
      RegExp(r'/v1$', caseSensitive: false),
      '',
    );
    final uri = Uri.tryParse(withoutV1);
    if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
      final buffer = StringBuffer('${uri.scheme}://${uri.host}');
      if (uri.hasPort) {
        buffer.write(':${uri.port}');
      }
      final path = uri.path.replaceAll(RegExp(r'/+$'), '');
      if (path.isNotEmpty && path != '/') {
        buffer.write(path);
      }
      return buffer.toString();
    }
    return withoutV1;
  }

  /// Strips reasoning/thinking tags (`<think>...</think>`, `<thought>...</thought>`,
  /// and unclosed `<think>`/`<thought>` tails) from model responses.
  static String sanitizeResponse(String raw) {
    return raw
        .replaceAll(_closedThinkPattern, '')
        .replaceAll(_unclosedThinkPattern, '')
        .trim();
  }

  /// Parses structured JSON distortion suggestions with malformed-JSON fallback.
  static List<String> parseDistortionSuggestions(
    String raw,
    List<String> allowedDistortions,
  ) {
    var cleaned = sanitizeResponse(raw);
    final fenceMatch = RegExp(
      r'```(?:json)?\s*([\s\S]*?)```',
      caseSensitive: false,
    ).firstMatch(cleaned);
    if (fenceMatch != null) {
      cleaned = fenceMatch.group(1)?.trim() ?? cleaned;
    }

    final canonicalByLower = <String, String>{
      for (final d in allowedDistortions) d.toLowerCase(): d,
    };
    final matched = <String>[];

    void addMatch(String candidate) {
      final lower = candidate.trim().toLowerCase();
      if (lower.isEmpty) return;
      final exact = canonicalByLower[lower];
      if (exact != null && !matched.contains(exact)) {
        matched.add(exact);
        return;
      }
      for (final entry in canonicalByLower.entries) {
        if ((lower.contains(entry.key) || entry.key.contains(lower)) &&
            !matched.contains(entry.value)) {
          matched.add(entry.value);
          return;
        }
      }
    }

    dynamic tryDecodeJson(String source) {
      try {
        return jsonDecode(source);
      } catch (_) {
        final objMatch = RegExp(r'\{[\s\S]*\}').firstMatch(source);
        if (objMatch != null) {
          try {
            return jsonDecode(objMatch.group(0)!);
          } catch (_) {}
        }
        final arrMatch = RegExp(r'\[[\s\S]*\]').firstMatch(source);
        if (arrMatch != null) {
          try {
            return jsonDecode(arrMatch.group(0)!);
          } catch (_) {}
        }
        return null;
      }
    }

    final decoded = tryDecodeJson(cleaned);
    if (decoded is Map<String, dynamic>) {
      final rawList = decoded['distortions'] ?? decoded['tags'] ?? decoded['items'];
      if (rawList is List) {
        for (final item in rawList) {
          addMatch(item.toString());
        }
      }
    } else if (decoded is List) {
      for (final item in decoded) {
        addMatch(item.toString());
      }
    }

    // Fallback: scan plain/malformed text for canonical distortion names.
    if (matched.isEmpty) {
      final lowerText = cleaned.toLowerCase();
      for (final d in allowedDistortions) {
        if (lowerText.contains(d.toLowerCase()) && !matched.contains(d)) {
          matched.add(d);
        }
      }
    }

    return matched.take(4).toList();
  }

  Future<Map<String, dynamic>> _getJson(
    String url, {
    String apiKey = '',
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final uri = Uri.parse(url);
      final req = await client.getUrl(uri).timeout(timeout);
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (apiKey.isNotEmpty) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $apiKey');
      }
      final res = await req.close().timeout(timeout);
      final body = await res.transform(utf8.decoder).join().timeout(timeout);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw HttpException('HTTP ${res.statusCode}: $body');
      }
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw const FormatException('Expected JSON object response.');
    } finally {
      client.close(force: true);
    }
  }

  static List<LocalLlmModel> _sortAndFilterModels(List<LocalLlmModel> models) {
    final nonEmbedding = models.where((m) => !m.isEmbedding).toList();
    final filtered = nonEmbedding.isNotEmpty ? nonEmbedding : List.of(models);
    filtered.sort((a, b) {
      if (a.isLoaded != b.isLoaded) {
        return a.isLoaded ? -1 : 1;
      }
      return a.id.toLowerCase().compareTo(b.id.toLowerCase());
    });
    return filtered;
  }

  Future<List<LocalLlmModel>> _fetchLmStudioModels(
    LocalLlmConfig config, {
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final origin = originFromBaseUrl(config.baseUrl);
    final decoded = await _getJson(
      '$origin/api/v0/models',
      apiKey: config.apiKey,
      timeout: timeout,
    );
    final data = decoded['data'] as List<dynamic>? ?? [];
    final models = <LocalLlmModel>[];
    for (final rawItem in data) {
      final item = rawItem as Map<String, dynamic>;
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final state = item['state']?.toString().toLowerCase() ?? '';
      final type = item['type']?.toString().toLowerCase() ?? '';
      final quant = item['quantization']?.toString() ?? '';
      final arch = item['arch']?.toString() ?? '';
      final parts = [quant, arch].where((p) => p.isNotEmpty).toList();
      final isEmbedding =
          type == 'embeddings' || id.toLowerCase().contains('embed');
      models.add(
        LocalLlmModel(
          id: id,
          isLoaded: state == 'loaded',
          isEmbedding: isEmbedding,
          subtitle: parts.join(' • '),
        ),
      );
    }
    return _sortAndFilterModels(models);
  }

  Future<List<LocalLlmModel>> _fetchOllamaModels(
    LocalLlmConfig config, {
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final origin = originFromBaseUrl(config.baseUrl);
    final tagsFuture = _getJson(
      '$origin/api/tags',
      apiKey: config.apiKey,
      timeout: timeout,
    );
    final psFuture = _getJson(
      '$origin/api/ps',
      apiKey: config.apiKey,
      timeout: timeout,
    ).catchError((_) => <String, dynamic>{});

    final results = await Future.wait([tagsFuture, psFuture]);
    final tagsJson = results[0];
    final psJson = results[1];

    final runningNames = <String>{};
    for (final rawRunning in (psJson['models'] as List<dynamic>? ?? [])) {
      final m = rawRunning as Map<String, dynamic>;
      final name = m['name']?.toString() ?? '';
      final model = m['model']?.toString() ?? '';
      if (name.isNotEmpty) runningNames.add(name);
      if (model.isNotEmpty) runningNames.add(model);
    }

    final models = <LocalLlmModel>[];
    for (final rawItem in (tagsJson['models'] as List<dynamic>? ?? [])) {
      final item = rawItem as Map<String, dynamic>;
      final id = (item['name'] ?? item['model'])?.toString() ?? '';
      if (id.isEmpty) continue;
      final details = item['details'] as Map<String, dynamic>? ?? {};
      final paramSize = details['parameter_size']?.toString() ?? '';
      final quant = details['quantization_level']?.toString() ?? '';
      final family = details['family']?.toString().toLowerCase() ?? '';
      final parts = [paramSize, quant].where((p) => p.isNotEmpty).toList();
      final lowerId = id.toLowerCase();
      final isEmbedding = lowerId.contains('embed') || family.contains('bert');
      models.add(
        LocalLlmModel(
          id: id,
          isLoaded: runningNames.contains(id) ||
              runningNames.contains(item['model']?.toString() ?? ''),
          isEmbedding: isEmbedding,
          subtitle: parts.join(' • '),
        ),
      );
    }
    return _sortAndFilterModels(models);
  }

  Future<List<LocalLlmModel>> _fetchOpenAiModels(
    LocalLlmConfig config, {
    Duration timeout = const Duration(seconds: 6),
  }) async {
    final normalizedBaseUrl = normalizeBaseUrl(config.baseUrl, config.provider);
    final decoded = await _getJson(
      '$normalizedBaseUrl/models',
      apiKey: config.apiKey,
      timeout: timeout,
    );
    final data = decoded['data'] as List<dynamic>? ?? [];
    final models = <LocalLlmModel>[];
    for (final rawItem in data) {
      final item = rawItem as Map<String, dynamic>;
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      models.add(
        LocalLlmModel(
          id: id,
          isEmbedding: id.toLowerCase().contains('embed'),
        ),
      );
    }
    return _sortAndFilterModels(models);
  }

  /// Fetches available models with provider-specific metadata, falling back
  /// to the OpenAI-compatible `GET /v1/models` endpoint.
  Future<List<LocalLlmModel>> fetchModelsDetailed(
    LocalLlmConfig config, {
    Duration timeout = const Duration(seconds: 4),
  }) async {
    if (config.provider == LlmProviderType.lmStudio) {
      try {
        return await _fetchLmStudioModels(config, timeout: timeout);
      } catch (_) {}
    } else if (config.provider == LlmProviderType.ollama) {
      try {
        return await _fetchOllamaModels(config, timeout: timeout);
      } catch (_) {}
    }
    return _fetchOpenAiModels(config, timeout: timeout);
  }

  /// Queries available model IDs from the configured local server.
  Future<List<String>> fetchModels(LocalLlmConfig config) async {
    final detailed = await fetchModelsDetailed(config);
    return detailed.map((m) => m.id).toList();
  }

  /// Probes default localhost ports for LM Studio (`:1234`) and Ollama (`:11434`)
  /// concurrently with a short timeout.
  Future<List<LocalServerProbeResult>> probeLocalServers({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    Future<LocalServerProbeResult> probeOne(LlmProviderType provider) async {
      final config = LocalLlmConfig(
        enabled: true,
        provider: provider,
        baseUrl: provider.defaultBaseUrl,
      );
      try {
        final models = await fetchModelsDetailed(config, timeout: timeout);
        return LocalServerProbeResult(
          provider: provider,
          baseUrl: provider.defaultBaseUrl,
          online: true,
          models: models,
        );
      } catch (e) {
        return LocalServerProbeResult(
          provider: provider,
          baseUrl: provider.defaultBaseUrl,
          online: false,
          error: e.toString(),
        );
      }
    }

    return Future.wait([
      probeOne(LlmProviderType.lmStudio),
      probeOne(LlmProviderType.ollama),
    ]);
  }

  Future<String> _chatComplete({
    required LocalLlmConfig config,
    required List<Map<String, String>> messages,
    double temperature = 0.5,
    int maxTokens = 1024,
    bool stream = false,
    void Function(String visibleText)? onPartial,
    LlmCancellationToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled == true) {
      throw const LlmCancelledException();
    }

    final normalizedBaseUrl = normalizeBaseUrl(config.baseUrl, config.provider);
    var modelName = config.model.trim();
    if (modelName.isEmpty) {
      final discovered = await fetchModelsDetailed(config);
      if (cancelToken?.isCancelled == true) {
        throw const LlmCancelledException();
      }
      if (discovered.isEmpty) {
        throw FormatException(
          'No model selected and no models were returned by ${config.provider.label}.',
        );
      }
      modelName = discovered.first.id;
    }

    final payload = {
      'model': modelName,
      'temperature': temperature,
      'max_tokens': maxTokens,
      'stream': stream,
      'messages': messages,
    };

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    cancelToken?.addListener(() => client.close(force: true));

    try {
      final uri = Uri.parse('$normalizedBaseUrl/chat/completions');
      final req = await client.postUrl(uri);
      req.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      if (stream) {
        req.headers.set(HttpHeaders.acceptHeader, 'text/event-stream');
      }
      if (config.apiKey.isNotEmpty) {
        req.headers
            .set(HttpHeaders.authorizationHeader, 'Bearer ${config.apiKey}');
      }
      req.add(utf8.encode(jsonEncode(payload)));

      final res = await req.close().timeout(const Duration(seconds: 90));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        final errBody = await res.transform(utf8.decoder).join();
        throw HttpException('HTTP ${res.statusCode}: $errBody');
      }

      final contentType =
          res.headers.value(HttpHeaders.contentTypeHeader)?.toLowerCase() ?? '';
      final isSse = stream && contentType.contains('text/event-stream');

      if (isSse) {
        final rawBuffer = StringBuffer();
        var hasReasoning = false;
        var lastEmitted = '';

        await for (final line
            in utf8.decoder.bind(res).transform(const LineSplitter())) {
          if (cancelToken?.isCancelled == true) {
            throw const LlmCancelledException();
          }
          final trimmedLine = line.trim();
          if (trimmedLine.isEmpty || trimmedLine.startsWith(':')) continue;
          if (!trimmedLine.startsWith('data:')) continue;

          final dataPart = trimmedLine.substring(5).trim();
          if (dataPart == '[DONE]') break;

          dynamic parsed;
          try {
            parsed = jsonDecode(dataPart);
          } catch (_) {
            continue;
          }
          if (parsed is! Map<String, dynamic>) continue;
          final choices = parsed['choices'] as List<dynamic>? ?? [];
          if (choices.isEmpty) continue;
          final firstChoice = choices.first as Map<String, dynamic>;
          final delta = (firstChoice['delta'] as Map<String, dynamic>?) ??
              (firstChoice['message'] as Map<String, dynamic>?);
          if (delta == null) continue;

          final token = delta['content']?.toString() ?? '';
          if (token.isNotEmpty) {
            rawBuffer.write(token);
            final visible = sanitizeResponse(rawBuffer.toString());
            if (visible.isNotEmpty && visible != lastEmitted) {
              lastEmitted = visible;
              onPartial?.call(visible);
            }
          }
          final reasoningDelta =
              (delta['reasoning_content'] ?? delta['reasoning'])?.toString() ??
                  '';
          if (reasoningDelta.isNotEmpty) {
            hasReasoning = true;
          }
        }

        if (cancelToken?.isCancelled == true) {
          throw const LlmCancelledException();
        }

        final rawTotal = rawBuffer.toString();
        final cleaned = sanitizeResponse(rawTotal);
        if (cleaned.isNotEmpty) {
          return cleaned;
        }
        if (hasReasoning || rawTotal.isNotEmpty) {
          throw const FormatException(
            'Model spent its output on internal reasoning tokens without a final answer. '
            'Try again or choose a faster/non-reasoning model.',
          );
        }
        throw const FormatException('Local model returned an empty response.');
      }

      final body = await res.transform(utf8.decoder).join();
      if (cancelToken?.isCancelled == true) {
        throw const LlmCancelledException();
      }

      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List<dynamic>? ?? [];
      if (choices.isEmpty) {
        throw const FormatException('No completion returned from local model.');
      }
      final msg =
          (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>?;
      final rawContent = msg?['content']?.toString() ?? '';
      final cleaned = sanitizeResponse(rawContent);
      if (cleaned.isNotEmpty) {
        onPartial?.call(cleaned);
        return cleaned;
      }

      final reasoning = (msg?['reasoning_content'] ?? msg?['reasoning'])
              ?.toString()
              .trim() ??
          '';
      if (reasoning.isNotEmpty || rawContent.isNotEmpty) {
        throw const FormatException(
          'Model spent its output on internal reasoning tokens without a final answer. '
          'Try again or choose a faster/non-reasoning model.',
        );
      }
      throw const FormatException('Local model returned an empty response.');
    } catch (e) {
      if (cancelToken?.isCancelled == true || e is LlmCancelledException) {
        throw const LlmCancelledException();
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Sends a tiny prompt to verify live inference works end-to-end.
  Future<String> testCompletion(LocalLlmConfig config) {
    return _chatComplete(
      config: config,
      temperature: 0.0,
      maxTokens: 64,
      messages: const [
        {
          'role': 'user',
          'content': 'Reply with OK and nothing else.',
        },
      ],
    );
  }

  /// Brainstorms balanced CBT alternatives (supports SSE token streaming & cancellation).
  Future<String> brainstormReframe({
    required LocalLlmConfig config,
    required String triggerSituation,
    required String automaticThought,
    required List<String> distortions,
    void Function(String visibleText)? onPartial,
    LlmCancellationToken? cancelToken,
  }) async {
    assertNoCrisisKeywords('$triggerSituation $automaticThought');

    final distortionText =
        distortions.isEmpty ? 'None selected' : distortions.join(', ');

    return _chatComplete(
      config: config,
      temperature: 0.5,
      maxTokens: 1024,
      stream: onPartial != null,
      onPartial: onPartial,
      cancelToken: cancelToken,
      messages: [
        {
          'role': 'system',
          'content':
              'You are a concise, practical CBT thought-reframing assistant running locally. '
              'You are NOT a therapist and must never diagnose, prescribe, or give medical advice. '
              'Given a trigger, an automatic thought, and optional cognitive distortions, respond with: '
              '1) Two or three short, grounded, realistic alternative thoughts (not toxic positivity). '
              '2) One brief evidence-checking question the user can ask themselves. '
              'Keep the total response under 150 words and use plain text bullets.',
        },
        {
          'role': 'user',
          'content':
              'Trigger: $triggerSituation\n'
              'Automatic Thought: $automaticThought\n'
              'Cognitive Distortions: $distortionText\n\n'
              'Help me brainstorm a balanced alternative thought.',
        },
      ],
    );
  }

  /// Suggests matching cognitive distortion names as structured JSON with
  /// malformed-JSON fallback. Runs crisis-keyword guard first.
  Future<List<String>> suggestDistortions({
    required LocalLlmConfig config,
    required String triggerSituation,
    required String automaticThought,
    required List<String> allowedDistortions,
    LlmCancellationToken? cancelToken,
  }) async {
    assertNoCrisisKeywords('$triggerSituation $automaticThought');

    final raw = await _chatComplete(
      config: config,
      temperature: 0.2,
      maxTokens: 256,
      cancelToken: cancelToken,
      messages: [
        {
          'role': 'system',
          'content':
              'You are a local CBT educational helper (not therapy). '
              'Pick 1 to 3 cognitive distortions from ONLY this exact list: '
              '${allowedDistortions.join(', ')}. '
              'Respond strictly with valid JSON: {"distortions": ["..."]}.',
        },
        {
          'role': 'user',
          'content':
              'Trigger: $triggerSituation\n'
              'Automatic Thought: $automaticThought',
        },
      ],
    );

    return parseDistortionSuggestions(raw, allowedDistortions);
  }

  /// Summarizes recent Diary Check-In trends and suggests 1-2 DBT/CBT skills.
  Future<String> summarizeDiaryTrends({
    required LocalLlmConfig config,
    required List<DiaryEntry> entries,
  }) async {
    if (entries.isEmpty) {
      throw const FormatException('Log at least 1 Diary Card check-in first.');
    }

    for (final entry in entries) {
      assertNoCrisisKeywords(entry.notes ?? '');
    }

    final lines = entries.take(14).map((e) {
      final date =
          '${e.entryDate.year}-${e.entryDate.month.toString().padLeft(2, '0')}-${e.entryDate.day.toString().padLeft(2, '0')}';
      final skills = e.skillsUsed.isEmpty ? 'none' : e.skillsUsed.join(', ');
      final notePart = (e.notes != null && e.notes!.trim().isNotEmpty)
          ? ' | note: ${e.notes!.trim()}'
          : '';
      return '- $date: Anx ${e.anxiety}/5, Ang ${e.anger}/5, Sad ${e.sadness}/5, Calm ${e.calm}/5 | skills: $skills$notePart';
    }).join('\n');

    return _chatComplete(
      config: config,
      temperature: 0.4,
      maxTokens: 1024,
      messages: [
        {
          'role': 'system',
          'content':
              'You are a concise, non-clinical wellness reflection assistant running locally. '
              'You are NOT a therapist and must never diagnose, prescribe, or give medical advice. '
              'Summarize the 7-day Diary Card emotion pattern in 2-3 plain-language bullets and '
              'suggest 1-2 practical DBT/CBT skills to try next. Keep the response under 150 words.',
        },
        {
          'role': 'user',
          'content':
              'Recent Diary Card entries (0 = none, 5 = intense):\n$lines\n\n'
              'Summarize my pattern and suggest 1-2 helpful skills.',
        },
      ],
    );
  }

  /// Generates a 7-day local pattern summary across Diary Check-Ins, DBT Diary
  /// Cards, Thought Records, and Skill Session SUDS logs. Enforces crisis guard
  /// across every text field before sending any request.
  Future<String> summarizeWeeklyPatterns({
    required LocalLlmConfig config,
    required List<DiaryEntry> diaryEntries,
    required List<DiaryCard> diaryCards,
    required List<ThoughtRecord> thoughtRecords,
    required List<SkillSessionLog> skillLogs,
    void Function(String visibleText)? onPartial,
    LlmCancellationToken? cancelToken,
  }) async {
    for (final e in diaryEntries) {
      assertNoCrisisKeywords(e.notes ?? '');
    }
    for (final c in diaryCards) {
      assertNoCrisisKeywords(c.notes ?? '');
    }
    for (final t in thoughtRecords) {
      assertNoCrisisKeywords(
        '${t.triggerSituation} ${t.automaticThought} ${t.balancedAlternative}',
      );
    }
    for (final l in skillLogs) {
      assertNoCrisisKeywords(l.notes ?? '');
    }

    if (diaryEntries.isEmpty &&
        diaryCards.isEmpty &&
        thoughtRecords.isEmpty &&
        skillLogs.isEmpty) {
      throw const FormatException(
        'Log at least one entry in the past 7 days first.',
      );
    }

    final buf = StringBuffer();
    if (diaryCards.isNotEmpty) {
      buf.writeln('DBT Diary Cards (${diaryCards.length}):');
      for (final c in diaryCards.take(7)) {
        buf.writeln(
          '- ${c.cardDate}: sleep ${c.sleepHours.toStringAsFixed(1)}h, '
          'Anx ${c.anxiety}, Ang ${c.anger}, Sad ${c.sadness}, Shame ${c.shame}, Joy ${c.joy}, '
          'skills: ${c.skillsPracticed.isEmpty ? 'none' : c.skillsPracticed.join(', ')}',
        );
      }
    }
    if (diaryEntries.isNotEmpty) {
      buf.writeln('Quick Check-Ins (${diaryEntries.length}):');
      for (final e in diaryEntries.take(10)) {
        buf.writeln(
          '- Anx ${e.anxiety}/5, Ang ${e.anger}/5, Sad ${e.sadness}/5, Calm ${e.calm}/5'
          '${e.skillsUsed.isNotEmpty ? ' | ${e.skillsUsed.join(', ')}' : ''}',
        );
      }
    }
    if (thoughtRecords.isNotEmpty) {
      buf.writeln('Thought Records (${thoughtRecords.length}):');
      for (final t in thoughtRecords.take(8)) {
        final suds = (t.sudsBefore != null && t.sudsAfter != null)
            ? ' [SUDS ${t.sudsBefore}->${t.sudsAfter}]'
            : '';
        buf.writeln(
          '- Trigger: ${t.triggerSituation} | Traps: ${t.distortions.join(', ')}$suds',
        );
      }
    }
    if (skillLogs.isNotEmpty) {
      buf.writeln('Skill Sessions (${skillLogs.length}):');
      for (final l in skillLogs.take(10)) {
        final suds = (l.sudsBefore != null && l.sudsAfter != null)
            ? ' (SUDS ${l.sudsBefore}->${l.sudsAfter})'
            : '';
        buf.writeln('- ${l.skillTitle} [${l.source}]$suds');
      }
    }

    return _chatComplete(
      config: config,
      temperature: 0.4,
      maxTokens: 1024,
      stream: onPartial != null,
      onPartial: onPartial,
      cancelToken: cancelToken,
      messages: [
        {
          'role': 'system',
          'content':
              'You are a concise, local-only CBT/DBT skills reflection helper. '
              'You are NOT a therapist and must never diagnose or give medical advice. '
              'In under 180 words using plain-text bullets, highlight: '
              '1) Key triggers or sleep/mood patterns from the last 7 days, '
              '2) Recurring cognitive distortions, and '
              '3) Which coping skills reduced SUDS distress most effectively.',
        },
        {
          'role': 'user',
          'content': '7-Day Local Activity:\n${buf.toString()}',
        },
      ],
    );
  }
}

final localLlmServiceProvider = Provider<LocalLlmService>(
  (_) => const LocalLlmService(),
);
