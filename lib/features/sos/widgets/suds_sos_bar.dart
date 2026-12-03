import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/widgets/suds_widgets.dart';

class SudsSosBar extends ConsumerStatefulWidget {
  const SudsSosBar({
    super.key,
    required this.activeToolId,
    required this.activeToolTitle,
    required this.sudsBefore,
    required this.onSudsBeforeChanged,
  });

  final String activeToolId;
  final String activeToolTitle;
  final int sudsBefore;
  final ValueChanged<int> onSudsBeforeChanged;

  @override
  ConsumerState<SudsSosBar> createState() => _SudsSosBarState();
}

class _SudsSosBarState extends ConsumerState<SudsSosBar> {
  bool _expanded = false;

  Future<void> _logSession() async {
    final result = await showSudsSessionDialog(
      context,
      skillTitle: widget.activeToolTitle,
      initialBefore: widget.sudsBefore,
    );
    if (result == null) return;

    await ref.read(appDatabaseProvider).insertSkillSessionLog(
          SkillSessionLogsCompanion.insert(
            skillId: widget.activeToolId,
            skillTitle: widget.activeToolTitle,
            source: 'sos',
            sudsBefore: Value(result.before),
            sudsAfter: Value(result.after),
          ),
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('SUDS logged for ${widget.activeToolTitle}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = sudsColor(widget.sudsBefore);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Row(
                  children: [
                    const Text(
                      'Starting SUDS:',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${widget.sudsBefore}/10',
                        style: TextStyle(
                          fontSize: 12,
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: _logSession,
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: const Text('Log SUDS'),
              ),
            ],
          ),
          if (_expanded)
            Slider(
              value: widget.sudsBefore.toDouble(),
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: badgeColor,
              label: '${widget.sudsBefore}',
              onChanged: (v) => widget.onSudsBeforeChanged(v.round()),
            ),
        ],
      ),
    );
  }
}
