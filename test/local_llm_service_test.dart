import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:mind_toolkit/core/llm/local_llm_service.dart';

void main() {
  const service = LocalLlmService();

  group('URL normalization & origin helpers', () {
    test('normalizeBaseUrl appends /v1 when omitted and strips trailing slashes',
        () {
      expect(
        LocalLlmService.normalizeBaseUrl(
          'http://127.0.0.1:1234',
          LlmProviderType.lmStudio,
        ),
        'http://127.0.0.1:1234/v1',
      );
      expect(
        LocalLlmService.normalizeBaseUrl(
          ' http://100.64.0.5:11434/// ',
          LlmProviderType.ollama,
        ),
        'http://100.64.0.5:11434/v1',
      );
      expect(
        LocalLlmService.normalizeBaseUrl(
          'http://127.0.0.1:1234/v1/',
          LlmProviderType.lmStudio,
        ),
        'http://127.0.0.1:1234/v1',
      );
      expect(
        LocalLlmService.normalizeBaseUrl('', LlmProviderType.ollama),
        'http://127.0.0.1:11434/v1',
      );
    });

    test('originFromBaseUrl strips /v1 cleanly', () {
      expect(
        LocalLlmService.originFromBaseUrl('http://127.0.0.1:1234/v1'),
        'http://127.0.0.1:1234',
      );
      expect(
        LocalLlmService.originFromBaseUrl('http://100.10.20.30:11434/v1/'),
        'http://100.10.20.30:11434',
      );
      expect(
        LocalLlmService.originFromBaseUrl('http://127.0.0.1:11434'),
        'http://127.0.0.1:11434',
      );
    });
  });

  group('sanitizeResponse', () {
    test('strips complete <think> and <thought> blocks including multiline', () {
      const raw = '<think>\nLet me analyze this carefully.\nStep 1...\n</think>\n'
          '• Alternative 1: One mistake does not erase prior effort.\n'
          '<thought>double check</thought>\n'
          '• Question: What evidence supports the worst case?';
      expect(
        LocalLlmService.sanitizeResponse(raw),
        '• Alternative 1: One mistake does not erase prior effort.\n\n'
        '• Question: What evidence supports the worst case?',
      );
    });

    test('strips unclosed <think> tail', () {
      const raw =
          '• Grounded perspective here.<think>unfinished internal monologue';
      expect(
        LocalLlmService.sanitizeResponse(raw),
        '• Grounded perspective here.',
      );
    });
  });

  group('Crisis keyword guard', () {
    const dummyConfig = LocalLlmConfig(
      enabled: true,
      provider: LlmProviderType.lmStudio,
      baseUrl: 'http://127.0.0.1:9/v1',
      model: 'test-model',
    );

    test('brainstormReframe throws CrisisKeywordDetectedException before HTTP',
        () async {
      await expectLater(
        () => service.brainstormReframe(
          config: dummyConfig,
          triggerSituation: 'Bad evening',
          automaticThought: 'I feel like I want to die',
          distortions: const ['Catastrophizing'],
        ),
        throwsA(isA<CrisisKeywordDetectedException>()),
      );
    });

    test(
        'summarizeDiaryTrends throws CrisisKeywordDetectedException on diary notes',
        () async {
      final entry = DiaryEntry(
        id: 1,
        uuid: 'test-diary-uuid-1',
        updatedAt: 1796112000000,
        entryDate: DateTime(2026, 12, 1),
        anxiety: 5,
        anger: 2,
        sadness: 5,
        calm: 0,
        skillsUsed: const [],
        notes: 'Having thoughts of self-harm tonight',
      );

      await expectLater(
        () => service.summarizeDiaryTrends(
          config: dummyConfig,
          entries: [entry],
        ),
        throwsA(isA<CrisisKeywordDetectedException>()),
      );
    });
  });

  group('Mock HTTP server integration', () {
    test('LM Studio /api/v0/models filters embeddings and sorts loaded first',
        () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((req) async {
        if (req.uri.path == '/api/v0/models') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'data': [
                {
                  'id': 'text-embedding-nomic',
                  'type': 'embeddings',
                  'state': 'loaded',
                },
                {
                  'id': 'zeta-not-loaded',
                  'type': 'llm',
                  'state': 'not-loaded',
                  'quantization': 'Q4_K_M',
                  'arch': 'qwen2',
                },
                {
                  'id': 'alpha-loaded',
                  'type': 'llm',
                  'state': 'loaded',
                  'quantization': 'Q8_0',
                  'arch': 'llama',
                },
              ],
            }));
        } else {
          req.response.statusCode = 404;
        }
        await req.response.close();
      });

      final config = LocalLlmConfig(
        enabled: true,
        provider: LlmProviderType.lmStudio,
        baseUrl: 'http://127.0.0.1:${server.port}/v1',
      );

      final models = await service.fetchModelsDetailed(config);
      expect(models.map((m) => m.id).toList(), [
        'alpha-loaded',
        'zeta-not-loaded',
      ]);
      expect(models.first.isLoaded, isTrue);
      expect(models.first.subtitle, 'Q8_0 • llama');
      expect(models.last.isLoaded, isFalse);
    });

    test('Ollama /api/tags + /api/ps marks running model loaded and filters embeds',
        () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((req) async {
        if (req.uri.path == '/api/tags') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'models': [
                {
                  'name': 'nomic-embed-text:latest',
                  'model': 'nomic-embed-text:latest',
                  'details': {'family': 'nomic-bert'},
                },
                {
                  'name': 'llama3.2:3b',
                  'model': 'llama3.2:3b',
                  'details': {
                    'parameter_size': '3.2B',
                    'quantization_level': 'Q4_K_M',
                    'family': 'llama',
                  },
                },
                {
                  'name': 'qwen2.5:7b',
                  'model': 'qwen2.5:7b',
                  'details': {
                    'parameter_size': '7.6B',
                    'quantization_level': 'Q4_K_M',
                    'family': 'qwen2',
                  },
                },
              ],
            }));
        } else if (req.uri.path == '/api/ps') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'models': [
                {'name': 'qwen2.5:7b', 'model': 'qwen2.5:7b'},
              ],
            }));
        } else {
          req.response.statusCode = 404;
        }
        await req.response.close();
      });

      final config = LocalLlmConfig(
        enabled: true,
        provider: LlmProviderType.ollama,
        baseUrl: 'http://127.0.0.1:${server.port}',
      );

      final models = await service.fetchModelsDetailed(config);
      expect(models.map((m) => m.id).toList(), ['qwen2.5:7b', 'llama3.2:3b']);
      expect(models.first.isLoaded, isTrue);
      expect(models.first.subtitle, '7.6B • Q4_K_M');
      expect(models.last.isLoaded, isFalse);
    });

    test('Falls back to /v1/models and strips <think> in chat completions',
        () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      String? capturedModel;
      server.listen((req) async {
        if (req.uri.path == '/v1/models') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'data': [
                {'id': 'fallback-chat-model'},
              ],
            }));
        } else if (req.uri.path == '/v1/chat/completions') {
          final body = await utf8.decoder.bind(req).join();
          final jsonBody = jsonDecode(body) as Map<String, dynamic>;
          capturedModel = jsonBody['model'] as String?;
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'choices': [
                {
                  'message': {
                    'content':
                        '<think>internal reasoning</think>\n- Realistic thought\n- Evidence question?',
                  },
                },
              ],
            }));
        } else {
          req.response.statusCode = 404;
        }
        await req.response.close();
      });

      final config = LocalLlmConfig(
        enabled: true,
        provider: LlmProviderType.lmStudio,
        baseUrl: 'http://127.0.0.1:${server.port}/v1',
        model: '',
      );

      final models = await service.fetchModels(config);
      expect(models, ['fallback-chat-model']);

      final reframe = await service.brainstormReframe(
        config: config,
        triggerSituation: 'Missed a deadline by 2 hours',
        automaticThought: 'I am completely unreliable.',
        distortions: const ['All-or-Nothing'],
      );
      expect(capturedModel, 'fallback-chat-model');
      expect(reframe, '- Realistic thought\n- Evidence question?');
    });
  });
}
