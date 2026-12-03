import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme.dart';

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

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final Future<List<LibraryItem>> _itemsFuture;
  String _selectedCategory = 'All';
  String _query = '';

  static const _categories = [
    'All',
    'DBT Distress Tolerance',
    'DBT Interpersonal',
    'CBT Core',
    'Psychoeducation',
  ];

  @override
  void initState() {
    super.initState();
    _itemsFuture = _loadLibrary();
  }

  Future<List<LibraryItem>> _loadLibrary() async {
    final raw = await rootBundle.loadString('assets/content/skills_library.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => LibraryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LibraryItem>>(
      future: _itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Could not load library: ${snapshot.error}'));
        }

        final allItems = snapshot.data ?? [];
        final filtered = allItems.where((item) {
          final matchCat =
              _selectedCategory == 'All' || item.category == _selectedCategory;
          final matchQuery = _query.isEmpty ||
              item.title.toLowerCase().contains(_query) ||
              item.summary.toLowerCase().contains(_query) ||
              item.steps.any((s) => s.toLowerCase().contains(_query));
          return matchCat && matchQuery;
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Skills & Info Library',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            const Text(
              'Offline CBT/DBT quick-reference cards and plain-English mental health overviews.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search skills (e.g., DEAR MAN, anxiety, TIPP)...',
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No skills matched your search.',
                      style: TextStyle(color: AppColors.textMuted)),
                ),
              )
            else
              ...filtered.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    title: Text(item.title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${item.category} • ${item.summary}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Best used when: ${item.whenToUse}',
                        style: const TextStyle(
                          color: AppColors.copper,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...item.steps.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ',
                                  style: TextStyle(color: AppColors.sage)),
                              Expanded(child: Text(s)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
