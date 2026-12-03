import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/llm/local_llm_service.dart';
import '../controllers/reframer_controller.dart';

class LlmBrainstormPanel extends StatelessWidget {
  const LlmBrainstormPanel({
    super.key,
    required this.llmConfig,
    required this.brainstormState,
    required this.onBrainstorm,
    required this.onCancelBrainstorm,
    required this.onOpenSettings,
    required this.onDismiss,
    required this.onCopySuggestion,
  });

  final LocalLlmConfig llmConfig;
  final ReframerBrainstormState brainstormState;
  final VoidCallback onBrainstorm;
  final VoidCallback onCancelBrainstorm;
  final VoidCallback onOpenSettings;
  final VoidCallback onDismiss;
  final ValueChanged<String> onCopySuggestion;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Flexible(
              child: Text(
                '4. Balanced Alternative Thought',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            if (llmConfig.enabled)
              Flexible(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      llmConfig.model.isNotEmpty
                          ? '${llmConfig.provider.label} · ${llmConfig.model}'
                          : '${llmConfig.provider.label} · Auto',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (brainstormState.brainstorming)
                      TextButton.icon(
                        onPressed: onCancelBrainstorm,
                        icon: const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        label: const Text('Cancel'),
                      )
                    else
                      TextButton.icon(
                        onPressed: onBrainstorm,
                        icon: const Icon(Icons.auto_awesome, size: 16),
                        label: const Text('Brainstorm'),
                      ),
                  ],
                ),
              )
            else
              TextButton.icon(
                onPressed: onOpenSettings,
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('Enable Local LLM'),
              ),
          ],
        ),
        if (brainstormState.error != null) ...[
          const SizedBox(height: 6),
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
                Text(brainstormState.error!, style: const TextStyle(fontSize: 13)),
                if (brainstormState.error!.contains('988')) ...[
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
        if (brainstormState.suggestion != null) ...[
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
                  brainstormState.brainstorming
                      ? 'Streaming from ${llmConfig.provider.label}...'
                      : 'Local LLM Brainstorm (Edit to make it yours — not therapy):',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.lavender,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(brainstormState.suggestion!),
                if (!brainstormState.brainstorming) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: onDismiss,
                        child: const Text('Dismiss'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: () =>
                            onCopySuggestion(brainstormState.suggestion!),
                        child: const Text('Copy to Field'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
