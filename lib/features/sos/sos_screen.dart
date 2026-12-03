import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'widgets/breathing_tab.dart';
import 'widgets/grounding_tab.dart';
import 'widgets/tipp_and_crisis_tab.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS / Grounding Mode'),
        backgroundColor: AppColors.surface,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
          Expanded(
            child: IndexedStack(
              index: _tabIndex,
              children: const [
                BreathingTab(),
                GroundingTab(),
                TippAndCrisisTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
