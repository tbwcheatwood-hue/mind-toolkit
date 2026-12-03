import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';

class DiaryReflectionBanner extends StatelessWidget {
  const DiaryReflectionBanner({
    super.key,
    required this.providerLabel,
    required this.reflection,
    required this.reflectionError,
    required this.onDismiss,
  });

  final String providerLabel;
  final String? reflection;
  final String? reflectionError;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (reflectionError != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.sosRed.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.sosRed.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reflectionError!, style: const TextStyle(fontSize: 13)),
                if (reflectionError!.contains('988')) ...[
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.sosRed,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => context.push('/sos'),
                    icon: const Icon(Icons.emergency_outlined, size: 16),
                    label: const Text('Open SOS & 988 Support'),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (reflection != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.lavender.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '7-Day Reflection ($providerLabel — not therapy):',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.lavender,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(reflection!),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onDismiss,
                    child: const Text('Dismiss'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
