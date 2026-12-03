import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/features/library/library_screen.dart';

void main() {
  test('assets/content/skills_library.json matches required schema', () {
    final file = File('assets/content/skills_library.json');
    expect(file.existsSync(), isTrue);

    final decoded = jsonDecode(file.readAsStringSync());
    expect(decoded, isA<List<dynamic>>());
    final rawList = decoded as List<dynamic>;
    expect(rawList, isNotEmpty);

    const allowedCategories = {
      'DBT Distress Tolerance',
      'DBT Interpersonal',
      'CBT Core',
      'Psychoeducation',
    };

    final seenIds = <String>{};
    for (final raw in rawList) {
      expect(raw, isA<Map<String, dynamic>>());
      final map = raw as Map<String, dynamic>;

      final id = map['id'];
      expect(id, isA<String>());
      expect((id as String).trim(), isNotEmpty);
      expect(seenIds.add(id), isTrue, reason: 'Duplicate skill id: $id');

      expect(map['title'], isA<String>());
      expect((map['title'] as String).trim(), isNotEmpty);

      expect(map['category'], isA<String>());
      expect(allowedCategories.contains(map['category']), isTrue,
          reason: 'Unexpected category: ${map['category']}');

      expect(map['summary'], isA<String>());
      expect((map['summary'] as String).trim(), isNotEmpty);

      expect(map['whenToUse'], isA<String>());
      expect((map['whenToUse'] as String).trim(), isNotEmpty);

      expect(map['steps'], isA<List<dynamic>>());
      final steps = map['steps'] as List<dynamic>;
      expect(steps, isNotEmpty);
      for (final step in steps) {
        expect(step, isA<String>());
        expect((step as String).trim(), isNotEmpty);
      }

      final item = LibraryItem.fromJson(map);
      expect(item.id, id);
      expect(item.steps.length, steps.length);
    }
  });
}
