import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/llm/local_llm_service.dart';

class LocalLlmSection extends StatelessWidget {
  const LocalLlmSection({
    super.key,
    required this.llmEnabled,
    required this.provider,
    required this.baseUrlCtrl,
    required this.modelCtrl,
    required this.apiKeyCtrl,
    required this.discoveredModels,
    required this.probeResults,
    required this.probing,
    required this.testingLlm,
    required this.testingPrompt,
    required this.llmStatus,
    required this.onToggleEnabled,
    required this.onProbeServers,
    required this.onSelectProbe,
    required this.onSelectProvider,
    required this.onModelSelected,
    required this.onTestConnection,
    required this.onTestPrompt,
    required this.onSaveEndpoint,
  });

  final bool llmEnabled;
  final LlmProviderType provider;
  final TextEditingController baseUrlCtrl;
  final TextEditingController modelCtrl;
  final TextEditingController apiKeyCtrl;
  final List<LocalLlmModel> discoveredModels;
  final List<LocalServerProbeResult> probeResults;
  final bool probing;
  final bool testingLlm;
  final bool testingPrompt;
  final String? llmStatus;

  final ValueChanged<bool> onToggleEnabled;
  final VoidCallback onProbeServers;
  final ValueChanged<LocalServerProbeResult> onSelectProbe;
  final ValueChanged<LlmProviderType> onSelectProvider;
  final ValueChanged<String> onModelSelected;
  final VoidCallback onTestConnection;
  final VoidCallback onTestPrompt;
  final VoidCallback onSaveEndpoint;

  @override
  Widget build(BuildContext context) {
    final dropdownValue =
        discoveredModels.any((m) => m.id == modelCtrl.text) ? modelCtrl.text : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Local LLM Companion (Optional)'),
          subtitle: const Text(
            'Connect to LM Studio, Ollama, or llama-server (localhost or Tailscale) '
            'to brainstorm CBT reframes and 7-day Diary reflections. Off by default.',
          ),
          value: llmEnabled,
          activeThumbColor: AppColors.copper,
          onChanged: onToggleEnabled,
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Detected Local Servers',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            TextButton.icon(
              onPressed: probing ? null : onProbeServers,
              icon: probing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh, size: 16),
              label: const Text('Detect Local Servers'),
            ),
          ],
        ),
        if (probeResults.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: probeResults.map((probe) {
              final portLabel = probe.provider == LlmProviderType.lmStudio
                  ? ':1234'
                  : ':11434';
              final statusText = probe.online
                  ? '${probe.provider.label} ($portLabel) • Online (${probe.models.length})'
                  : '${probe.provider.label} ($portLabel) • Offline';
              return ActionChip(
                avatar: Icon(
                  probe.online ? Icons.check_circle : Icons.cancel_outlined,
                  size: 16,
                  color: probe.online ? AppColors.sage : AppColors.textMuted,
                ),
                label: Text(statusText),
                onPressed: () => onSelectProbe(probe),
              );
            }).toList(),
          ),
        if (llmEnabled) ...[
          const SizedBox(height: 12),
          const Text(
            'Provider Preset',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: LlmProviderType.values.map((preset) {
              final portHint = switch (preset) {
                LlmProviderType.lmStudio => 'LM Studio (:1234)',
                LlmProviderType.ollama => 'Ollama (:11434)',
                LlmProviderType.llamaServer => 'llama-server (:8080)',
                LlmProviderType.custom => 'Custom',
              };
              return ChoiceChip(
                label: Text(portHint),
                selected: provider == preset,
                onSelected: (_) => onSelectProvider(preset),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: baseUrlCtrl,
            decoration: const InputDecoration(
              labelText: 'Server Base URL (auto-adds /v1 if omitted)',
              hintText: 'http://127.0.0.1:1234/v1 or http://100.x.y.z:11434/v1',
            ),
          ),
          if (discoveredModels.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: dropdownValue,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Select Discovered Model (${discoveredModels.length})',
              ),
              menuMaxHeight: 320,
              items: discoveredModels.map((m) {
                return DropdownMenuItem<String>(
                  value: m.id,
                  child: Row(
                    children: [
                      if (m.isLoaded) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sage.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Loaded',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.sage,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          m.subtitle.isNotEmpty
                              ? '${m.id} (${m.subtitle})'
                              : m.id,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (selected) {
                if (selected != null) onModelSelected(selected);
              },
            ),
          ],
          const SizedBox(height: 10),
          TextField(
            controller: modelCtrl,
            decoration: const InputDecoration(
              labelText: 'Model ID (auto-filled on test, or type custom)',
              hintText: 'e.g., qwen2.5-7b-instruct or llama3.1',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: apiKeyCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'API Key (leave blank for local servers)',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed:
                    (testingLlm || testingPrompt) ? null : onTestConnection,
                icon: testingLlm
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.wifi_tethering),
                label: const Text('Test & Fetch Models'),
              ),
              OutlinedButton.icon(
                onPressed: (testingLlm || testingPrompt) ? null : onTestPrompt,
                icon: testingPrompt
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.bolt),
                label: const Text('Test Prompt'),
              ),
              FilledButton(
                onPressed: (testingLlm || testingPrompt) ? null : onSaveEndpoint,
                child: const Text('Save Endpoint'),
              ),
            ],
          ),
          if (llmStatus != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                llmStatus!,
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ),
          ],
        ],
      ],
    );
  }
}
