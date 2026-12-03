import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme.dart';
import '../../../core/database/database_provider.dart';
import 'safety_plan_sheet.dart';
import 'tipp_timer_card.dart';

class TippAndCrisisTab extends ConsumerWidget {
  const TippAndCrisisTab({
    super.key,
    required this.onCompleteSession,
  });

  final Future<void> Function({
    required String skillId,
    required String skillTitle,
    int? durationSeconds,
  }) onCompleteSession;

  static const _tippCards = [
    (
      'T — Temperature',
      'Splash ice-cold water on your face or hold an ice pack across your eyes/cheeks for 30 seconds to trigger the mammalian dive reflex.',
    ),
    (
      'I — Intense Exercise',
      'Burn off acute adrenaline with 60 seconds of jumping jacks, brisk stairs, or push-ups.',
    ),
    (
      'P — Paced Breathing',
      'Make your exhale longer than your inhale (e.g., 4 seconds in, 6–8 seconds out) to downshift heart rate.',
    ),
    (
      'P — Paired Muscle Relaxation',
      'Tense one muscle group hard for 5 seconds as you inhale, then release completely on the exhale.',
    ),
  ];

  Future<void> _launch(Uri uri, BuildContext context) async {
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${uri.toString()} on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safetyPlanAsync = ref.watch(allSafetyPlanItemsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TippTimerCard(onCompleteSession: onCompleteSession),
        const SizedBox(height: 14),
        Card(
          color: AppColors.sosRed.withValues(alpha: 0.16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.sosRed),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Immediate Crisis Support (US & Canada)',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Free, confidential 24/7 support via the 988 Suicide & Crisis Lifeline.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.sosRed,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _launch(Uri.parse('tel:988'), context),
                      icon: const Icon(Icons.phone),
                      label: const Text('Call 988'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _launch(Uri.parse('sms:988'), context),
                      icon: const Icon(Icons.sms),
                      label: const Text('Text 988'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          _launch(Uri.parse('https://988lifeline.org'), context),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('988 Chat'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'DBT TIPP Reference',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ..._tippCards.map(
          (c) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(c.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  c.$2,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: const Icon(Icons.shield_outlined, color: AppColors.copper),
            title: const Text('My Personal Safety Plan'),
            subtitle: safetyPlanAsync.when(
              loading: () => const Text('Loading safety plan...'),
              error: (e, _) => Text('Error: $e'),
              data: (items) => Text(
                items.isEmpty
                    ? 'Tap to add warning signs, coping steps, distractions, and trusted contacts.'
                    : '${items.length} item(s) saved locally — tap to view or edit.',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showSafetyPlanSheet(context),
          ),
        ),
      ],
    );
  }
}
