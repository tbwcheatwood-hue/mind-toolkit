class LibraryItem {
  const LibraryItem({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.steps,
    required this.whenToUse,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final List<String> steps;
  final String whenToUse;

  factory LibraryItem.fromJson(Map<String, dynamic> json) {
    return LibraryItem(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      steps: (json['steps'] as List<dynamic>).map((e) => e.toString()).toList(),
      whenToUse: json['whenToUse'] as String,
    );
  }
}

class SkillCardItem {
  const SkillCardItem({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.whenToUse,
    required this.steps,
    this.isCustom = false,
    this.customDbId,
    this.isPinned = false,
    this.pinSortOrder = 999999,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final String whenToUse;
  final List<String> steps;
  final bool isCustom;
  final int? customDbId;
  final bool isPinned;
  final int pinSortOrder;
}
