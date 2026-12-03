import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../models/skill_card.dart';

final bundledLibraryItemsProvider = FutureProvider<List<LibraryItem>>((ref) async {
  final raw = await rootBundle.loadString('assets/content/skills_library.json');
  final decoded = jsonDecode(raw) as List<dynamic>;
  return decoded
      .map((e) => LibraryItem.fromJson(e as Map<String, dynamic>))
      .toList();
});

final mergedSkillCardsProvider = Provider<AsyncValue<List<SkillCardItem>>>((ref) {
  final bundledAsync = ref.watch(bundledLibraryItemsProvider);
  final customAsync = ref.watch(allCustomSkillsProvider);
  final pinnedAsync = ref.watch(pinnedSkillsProvider);

  if (bundledAsync.hasError) {
    return AsyncError(bundledAsync.error!, bundledAsync.stackTrace!);
  }
  if (customAsync.hasError) {
    return AsyncError(customAsync.error!, customAsync.stackTrace!);
  }
  if (pinnedAsync.hasError) {
    return AsyncError(pinnedAsync.error!, pinnedAsync.stackTrace!);
  }

  final bundled = bundledAsync.asData?.value;
  if (bundled == null) {
    return const AsyncLoading();
  }

  final customList = customAsync.asData?.value ?? const <CustomSkill>[];
  final pinnedList = pinnedAsync.asData?.value ?? const <PinnedSkill>[];
  final pinOrderMap = <String, int>{
    for (final p in pinnedList) p.skillRef: p.sortOrder,
  };

  final merged = <SkillCardItem>[
    for (final c in customList)
      SkillCardItem(
        id: c.uuid,
        title: c.title,
        category: c.category,
        summary: c.summary,
        whenToUse: c.whenToUse,
        steps: c.steps,
        isCustom: true,
        customDbId: c.id,
        isPinned: pinOrderMap.containsKey(c.uuid),
        pinSortOrder: pinOrderMap[c.uuid] ?? 999999,
      ),
    for (final b in bundled)
      SkillCardItem(
        id: b.id,
        title: b.title,
        category: b.category,
        summary: b.summary,
        whenToUse: b.whenToUse,
        steps: b.steps,
        isCustom: false,
        isPinned: pinOrderMap.containsKey(b.id),
        pinSortOrder: pinOrderMap[b.id] ?? 999999,
      ),
  ];

  merged.sort((a, b) {
    if (a.isPinned != b.isPinned) {
      return a.isPinned ? -1 : 1;
    }
    if (a.isPinned && b.isPinned) {
      return a.pinSortOrder.compareTo(b.pinSortOrder);
    }
    if (a.isCustom != b.isCustom) {
      return a.isCustom ? -1 : 1;
    }
    return 0;
  });

  return AsyncData(merged);
});
