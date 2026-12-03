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

    test('suggestDistortions throws CrisisKeywordDetectedException before HTTP',
        () async {
      await expectLater(
        () => service.suggestDistortions(
          config: dummyConfig,
          triggerSituation: 'Rough night',
          automaticThought: 'I want to kill myself',
          allowedDistortions: const ['Catastrophizing', 'All-or-Nothing'],
        ),
        throwsA(isA<CrisisKeywordDetectedException>()),
      );
    });

    test(
        'summarizeWeeklyPatterns throws CrisisKeywordDetectedException across all record types',
        () async {
      final now = DateTime(2026, 12, 3);
      final safeEntry = DiaryEntry(
        id: 1,
        uuid: 'd1',
        updatedAt: 1,
        entryDate: now,
        anxiety: 2,
        anger: 0,
        sadness: 1,
        calm: 3,
        skillsUsed: const [],
        notes: 'Ordinary day',
      );
      final crisisCard = DiaryCard(
        id: 1,
        uuid: 'c1',
        updatedAt: 1,
        cardDate: '2026-12-03',
        sleepHours: 6.0,
        anxiety: 4,
        anger: 1,
        sadness: 4,
        shame: 2,
        joy: 0,
        urgeWithdraw: 3,
        urgeAvoid: 2,
        urgeRuminate: 3,
        urgeSnap: 0,
        skillsPracticed: const [],
        notes: 'Thinking I want to end my life',
      );
      final crisisThought = ThoughtRecord(
        id: 1,
        uuid: 't1',
        updatedAt: 1,
        createdAt: now,
        triggerSituation: 'Trigger',
        automaticThought: 'Suicidal urges',
        distortions: const [],
        balancedAlternative: 'Balanced',
      );
      final crisisSkillLog = SkillSessionLog(
        id: 1,
        uuid: 's1',
        updatedAt: 1,
        completedAt: now,
        skillId: 'dbt-tipp',
        skillTitle: 'TIPP',
        source: 'sos',
        notes: 'Tried to hurt myself earlier',
      );

      await expectLater(
        () => service.summarizeWeeklyPatterns(
          config: dummyConfig,
          diaryEntries: [safeEntry],
          diaryCards: [crisisCard],
          thoughtRecords: const [],
          skillLogs: const [],
        ),
        throwsA(isA<CrisisKeywordDetectedException>()),
      );

      await expectLater(
        () => service.summarizeWeeklyPatterns(
          config: dummyConfig,
          diaryEntries: const [],
          diaryCards: const [],
          thoughtRecords: [crisisThought],
          skillLogs: const [],
        ),
        throwsA(isA<CrisisKeywordDetectedException>()),
      );

      await expectLater(
        () => service.summarizeWeeklyPatterns(
          config: dummyConfig,
          diaryEntries: const [],
          diaryCards: const [],
          thoughtRecords: const [],
          skillLogs: [crisisSkillLog],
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

    test('SSE streaming delivers partial tokens and strips <think> tags',
        () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((req) async {
        if (req.uri.path == '/v1/chat/completions') {
          final body = await utf8.decoder.bind(req).join();
          final jsonBody = jsonDecode(body) as Map<String, dynamic>;
          expect(jsonBody['stream'], isTrue);

          req.response.statusCode = 200;
          req.response.headers.set(
            HttpHeaders.contentTypeHeader,
            'text/event-stream; charset=utf-8',
          );
          final chunks = [
            '<think>planning ',
            'quietly</think>',
            '• First ',
            'grounded ',
            'thought.',
          ];
          for (final c in chunks) {
            req.response.write(
              'data: ${jsonEncode({
                    'choices': [
                      {
                        'delta': {'content': c},
                      },
                    ],
                  })}\n\n',
            );
          }
          req.response.write('data: [DONE]\n\n');
          await req.response.close();
        } else {
          req.response.statusCode = 404;
          await req.response.close();
        }
      });

      final partials = <String>[];
      final config = LocalLlmConfig(
        enabled: true,
        provider: LlmProviderType.lmStudio,
        baseUrl: 'http://127.0.0.1:${server.port}/v1',
        model: 'stream-model',
      );

      final result = await service.brainstormReframe(
        config: config,
        triggerSituation: 'Missed a call',
        automaticThought: 'They hate me',
        distortions: const ['Mind Reading'],
        onPartial: partials.add,
      );

      expect(partials, isNotEmpty);
      expect(partials.any((p) => p.contains('<think>')), isFalse);
      expect(result, '• First grounded thought.');
    });

    test('LlmCancellationToken aborts active SSE stream with LlmCancelledException',
        () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      final token = LlmCancellationToken();
      server.listen((req) async {
        if (req.uri.path == '/v1/chat/completions') {
          req.response.statusCode = 200;
          req.response.headers.set(
            HttpHeaders.contentTypeHeader,
            'text/event-stream',
          );
          req.response.write(
            'data: ${jsonEncode({
                  'choices': [
                    {
                      'delta': {'content': 'Start '},
                    },
                  ],
                })}\n\n',
          );
          await req.response.flush();
          // Keep stream open until client cancels/closes.
          Future<void>.delayed(const Duration(seconds: 10), () async {
            try {
              await req.response.close();
            } catch (_) {}
          });
        } else {
          req.response.statusCode = 404;
          await req.response.close();
        }
      });

      final config = LocalLlmConfig(
        enabled: true,
        provider: LlmProviderType.ollama,
        baseUrl: 'http://127.0.0.1:${server.port}/v1',
        model: 'llama3.2',
      );

      await expectLater(
        () => service.brainstormReframe(
          config: config,
          triggerSituation: 'Slow day',
          automaticThought: 'Nothing works',
          distortions: const [],
          cancelToken: token,
          onPartial: (_) => token.cancel(),
        ),
        throwsA(isA<LlmCancelledException>()),
      );
    });

    test('suggestDistortions handles strict JSON, fenced JSON, and malformed fallback',
        () async {
      const allowed = [
        'Catastrophizing',
        'All-or-Nothing',
        'Mind Reading',
        'Overgeneralization',
      ];

      expect(
        LocalLlmService.parseDistortionSuggestions(
          '{"distortions": ["all-or-nothing", "Catastrophizing"]}',
          allowed,
        ),
        ['All-or-Nothing', 'Catastrophizing'],
      );

      expect(
        LocalLlmService.parseDistortionSuggestions(
          '<think>hmm</think>\n```json\n["mind reading"]\n```',
          allowed,
        ),
        ['Mind Reading'],
      );

      expect(
        LocalLlmService.parseDistortionSuggestions(
          'Looks like Catastrophizing and some Overgeneralization here!',
          allowed,
        ),
        ['Catastrophizing', 'Overgeneralization'],
      );

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((req) async {
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({
            'choices': [
              {
                'message': {
                  'content': '{"distortions": ["Mind Reading", "Catastrophizing"]}',
                },
              },
            ],
          }));
        await req.response.close();
      });

      final suggested = await service.suggestDistortions(
        config: LocalLlmConfig(
          enabled: true,
          baseUrl: 'http://127.0.0.1:${server.port}/v1',
          model: 'qwen',
        ),
        triggerSituation: 'No reply',
        automaticThought: 'They are mad at me and I will lose my friend.',
        allowedDistortions: allowed,
      );
      expect(suggested, ['Mind Reading', 'Catastrophizing']);
    });

    test('summarizeWeeklyPatterns streams weekly summary from mock server',
        () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((req) async {
        req.response.statusCode = 200;
        req.response.headers.set(
          HttpHeaders.contentTypeHeader,
          'text/event-stream',
        );
        req.response.write(
          'data: ${jsonEncode({
                'choices': [
                  {
                    'delta': {'content': '- TIPP lowered SUDS by 4 points.'},
                  },
                ],
              })}\n\n',
        );
        req.response.write('data: [DONE]\n\n');
        await req.response.close();
      });

      final partials = <String>[];
      final summary = await service.summarizeWeeklyPatterns(
        config: LocalLlmConfig(
          enabled: true,
          baseUrl: 'http://127.0.0.1:${server.port}/v1',
          model: 'local',
        ),
        diaryEntries: const [],
        diaryCards: [
          DiaryCard(
            id: 1,
            uuid: 'dc1',
            updatedAt: 1,
            cardDate: '2026-12-03',
            sleepHours: 7.5,
            anxiety: 3,
            anger: 1,
            sadness: 1,
            shame: 0,
            joy: 3,
            urgeWithdraw: 1,
            urgeAvoid: 1,
            urgeRuminate: 2,
            urgeSnap: 0,
            skillsPracticed: const ['TIPP'],
          ),
        ],
        thoughtRecords: const [],
        skillLogs: const [],
        onPartial: partials.add,
      );

      expect(partials, ['- TIPP lowered SUDS by 4 points.']);
      expect(summary, '- TIPP lowered SUDS by 4 points.');
    });
  });
}
