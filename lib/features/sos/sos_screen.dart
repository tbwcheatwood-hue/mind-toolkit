import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/widgets/suds_widgets.dart';
import 'widgets/breathing_tab.dart';
import 'widgets/grounding_tab.dart';
import 'widgets/pinned_skills_strip.dart';
import 'widgets/safety_plan_sheet.dart';
import 'widgets/suds_sos_bar.dart';
import 'widgets/tipp_and_crisis_tab.dart';

class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen> {
  int _tabIndex = 0;
  int _sudsBefore = 6;

  static const _toolMetadata = [
    ('sos-breathing', 'Paced Breathing'),
    ('sos-grounding', '5-4-3-2-1 Grounding'),
    ('sos-tipp', 'TIPP & Crisis Reset'),
  ];

  Future<void> _recordSosSession({
    required String skillId,
    required String skillTitle,
    int? durationSeconds,
  }) async {
    final result = await showSudsSessionDialog(
      context,
      skillTitle: skillTitle,
      initialBefore: _sudsBefore,
    );
    if (result == null) return;

    await ref.read(appDatabaseProvider).insertSkillSessionLog(
          SkillSessionLogsCompanion.insert(
            skillId: skillId,
            skillTitle: skillTitle,
            source: 'sos',
            sudsBefore: Value(result.before),
            sudsAfter: Value(result.after),
            durationSeconds: Value(durationSeconds),
          ),
        );

    if (!mounted) return;
    final delta = (result.after ?? 0) - (result.before ?? 0);
    final deltaStr = delta <= 0 ? '$delta' : '+$delta';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved $skillTitle • SUDS ${result.before} → ${result.after} ($deltaStr)',
        ),
      ),
    );
  }

  Future<void> _callQuickContact(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+*#]'), '');
    await launchUrl(Uri.parse('tel:$cleaned'));
  }

  @override
  Widget build(BuildContext context) {
    final activeTool = _toolMetadata[_tabIndex];
    final safetyPlanAsync = ref.watch(allSafetyPlanItemsProvider);
    final safetyItems = safetyPlanAsync.asData?.value ?? const <SafetyPlanItem>[];
    final quickContact = safetyItems
        .where(
          (i) => i.category == 'contact' && (i.phone?.trim().isNotEmpty ?? false),
        )
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS / Grounding Mode'),
        backgroundColor: AppColors.surface,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Material(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => showSafetyPlanSheet(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        color: AppColors.copper,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Personal Safety Plan',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              safetyItems.isEmpty
                                  ? 'Tap to set warning signs, coping steps & contacts'
                                  : '${safetyItems.length} item(s) saved • Tap to open',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (quickContact != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: FilledButton.tonalIcon(
                            onPressed: () =>
                                _callQuickContact(quickContact.phone!),
                            icon: const Icon(Icons.phone, size: 15),
                            label: Text(
                              quickContact.title,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Breathe'), icon: Icon(Icons.air)),
                ButtonSegment(
                  value: 1,
                  label: Text('5-4-3-2-1'),
                  icon: Icon(Icons.spa),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text('TIPP & 988'),
                  icon: Icon(Icons.shield),
                ),
              ],
              selected: {_tabIndex},
              onSelectionChanged: (s) => setState(() => _tabIndex = s.first),
            ),
          ),
          SudsSosBar(
            activeToolId: activeTool.$1,
            activeToolTitle: activeTool.$2,
            sudsBefore: _sudsBefore,
            onSudsBeforeChanged: (v) => setState(() => _sudsBefore = v),
          ),
          PinnedSkillsStrip(initialSuds: _sudsBefore),
          Expanded(
            child: IndexedStack(
              index: _tabIndex,
              children: [
                BreathingTab(onCompleteSession: _recordSosSession),
                GroundingTab(onCompleteSession: _recordSosSession),
                TippAndCrisisTab(onCompleteSession: _recordSosSession),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
