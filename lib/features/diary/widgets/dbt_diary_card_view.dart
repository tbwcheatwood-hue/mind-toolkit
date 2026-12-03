import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../controllers/diary_card_controller.dart';

class DbtDiaryCardView extends ConsumerStatefulWidget {
  const DbtDiaryCardView({super.key});

  @override
  ConsumerState<DbtDiaryCardView> createState() => _DbtDiaryCardViewState();
}

class _DbtDiaryCardViewState extends ConsumerState<DbtDiaryCardView> {
  static const _coreSkills = [
    'Paced Breathing',
    'TIPP',
    '5-4-3-2-1',
    'ACCEPTS',
    'Radical Acceptance',
    'Opposite Action',
    'DEAR MAN',
    'Thought Reframe',
    'Behavioral Activation',
  ];

  DateTime _selectedDate = DateTime.now();
  double _sleepHours = 7.0;
  int _anxiety = 1;
  int _anger = 0;
  int _sadness = 1;
  int _shame = 0;
  int _joy = 2;
  int _urgeWithdraw = 1;
  int _urgeAvoid = 1;
  int _urgeRuminate = 1;
  int _urgeSnap = 0;
  final Set<String> _skillsPracticed = {};
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadForDate(_selectedDate);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  String get _cardDateKey => formatCardDate(_selectedDate);

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  Future<void> _loadForDate(DateTime date) async {
    final key = formatCardDate(date);
    final existing =
        await ref.read(diaryCardControllerProvider.notifier).loadByDate(key);
    if (!mounted || key != _cardDateKey) return;
    setState(() {
      if (existing == null) {
        _sleepHours = 7.0;
        _anxiety = 1;
        _anger = 0;
        _sadness = 1;
        _shame = 0;
        _joy = 2;
        _urgeWithdraw = 1;
        _urgeAvoid = 1;
        _urgeRuminate = 1;
        _urgeSnap = 0;
        _skillsPracticed.clear();
        _notesCtrl.clear();
      } else {
        _applyCard(existing);
      }
    });
  }

  void _applyCard(DiaryCard card) {
    _sleepHours = card.sleepHours;
    _anxiety = card.anxiety;
    _anger = card.anger;
    _sadness = card.sadness;
    _shame = card.shame;
    _joy = card.joy;
    _urgeWithdraw = card.urgeWithdraw;
    _urgeAvoid = card.urgeAvoid;
    _urgeRuminate = card.urgeRuminate;
    _urgeSnap = card.urgeSnap;
    _skillsPracticed
      ..clear()
      ..addAll(card.skillsPracticed);
    _notesCtrl.text = card.notes ?? '';
  }

  void _shiftDate(int days) {
    final next = _selectedDate.add(Duration(days: days));
    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);
    final nextDateOnly = DateTime(next.year, next.month, next.day);
    if (nextDateOnly.isAfter(todayDateOnly)) return;

    setState(() => _selectedDate = nextDateOnly);
    _loadForDate(nextDateOnly);
  }

  Future<void> _saveCard() async {
    await ref.read(diaryCardControllerProvider.notifier).saveCard(
          cardDate: _cardDateKey,
          sleepHours: _sleepHours,
          anxiety: _anxiety,
          anger: _anger,
          sadness: _sadness,
          shame: _shame,
          joy: _joy,
          urgeWithdraw: _urgeWithdraw,
          urgeAvoid: _urgeAvoid,
          urgeRuminate: _urgeRuminate,
          urgeSnap: _urgeSnap,
          skillsPracticed: _skillsPracticed.toList(),
          notes: _notesCtrl.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('DBT Diary Card saved for $_cardDateKey.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(allDiaryCardsProvider);
    final customSkills =
        ref.watch(allCustomSkillsProvider).asData?.value ?? const <CustomSkill>[];
    final skillChoices = <String>{
      ..._coreSkills,
      ...customSkills.map((s) => s.title),
      ..._skillsPracticed,
    }.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Previous day',
                      onPressed: () => _shiftDate(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Column(
                      children: [
                        Text(
                          _isToday ? '$_cardDateKey (Today)' : _cardDateKey,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Text(
                          'One editable DBT card per day',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'Next day',
                      onPressed: _isToday ? null : () => _shiftDate(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sleep Hours',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${_sleepHours.toStringAsFixed(1)} hrs',
                      style: const TextStyle(
                        color: AppColors.sage,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _sleepHours,
                  min: 0,
                  max: 14,
                  divisions: 28,
                  activeColor: AppColors.sage,
                  label: '${_sleepHours.toStringAsFixed(1)}h',
                  onChanged: (v) => setState(() => _sleepHours = v),
                ),
                const SizedBox(height: 8),
                Text(
                  'Emotions (0 = none, 5 = intense)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _TapScaleRow(
                  label: 'Anxiety',
                  value: _anxiety,
                  activeColor: AppColors.amber,
                  onSelect: (v) => setState(() => _anxiety = v),
                ),
                _TapScaleRow(
                  label: 'Anger',
                  value: _anger,
                  activeColor: AppColors.sosRed,
                  onSelect: (v) => setState(() => _anger = v),
                ),
                _TapScaleRow(
                  label: 'Sadness',
                  value: _sadness,
                  activeColor: AppColors.lavender,
                  onSelect: (v) => setState(() => _sadness = v),
                ),
                _TapScaleRow(
                  label: 'Shame',
                  value: _shame,
                  activeColor: AppColors.copper,
                  onSelect: (v) => setState(() => _shame = v),
                ),
                _TapScaleRow(
                  label: 'Joy',
                  value: _joy,
                  activeColor: AppColors.sage,
                  onSelect: (v) => setState(() => _joy = v),
                ),
                const SizedBox(height: 12),
                Text(
                  'Target Urges (0 = none, 5 = strong)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _TapScaleRow(
                  label: 'Withdraw',
                  value: _urgeWithdraw,
                  activeColor: AppColors.lavender,
                  onSelect: (v) => setState(() => _urgeWithdraw = v),
                ),
                _TapScaleRow(
                  label: 'Avoid',
                  value: _urgeAvoid,
                  activeColor: AppColors.amber,
                  onSelect: (v) => setState(() => _urgeAvoid = v),
                ),
                _TapScaleRow(
                  label: 'Ruminate',
                  value: _urgeRuminate,
                  activeColor: AppColors.copper,
                  onSelect: (v) => setState(() => _urgeRuminate = v),
                ),
                _TapScaleRow(
                  label: 'Snap / React',
                  value: _urgeSnap,
                  activeColor: AppColors.sosRed,
                  onSelect: (v) => setState(() => _urgeSnap = v),
                ),
                const SizedBox(height: 12),
                Text(
                  'Skills Practiced',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: skillChoices.map((skill) {
                    final selected = _skillsPracticed.contains(skill);
                    return FilterChip(
                      label: Text(skill),
                      selected: selected,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _skillsPracticed.add(skill);
                          } else {
                            _skillsPracticed.remove(skill);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Daily reflection / context (optional)',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saveCard,
                    icon: const Icon(Icons.save_outlined),
                    label: Text('Save Diary Card ($_cardDateKey)'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Saved DBT Diary Cards',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        cardsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (cards) {
            if (cards.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No daily DBT Diary Cards saved yet.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              );
            }
            return Column(
              children: cards.take(14).map((card) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () {
                      final parsed = DateTime.tryParse(card.cardDate);
                      if (parsed != null) {
                        setState(() {
                          _selectedDate = parsed;
                          _applyCard(card);
                        });
                      }
                    },
                    title: Text(
                      '${card.cardDate}  •  Sleep ${card.sleepHours.toStringAsFixed(1)}h',
                    ),
                    subtitle: Text(
                      'Anx ${card.anxiety} | Ang ${card.anger} | Sad ${card.sadness} | '
                      'Shame ${card.shame} | Joy ${card.joy}'
                      '${card.skillsPracticed.isNotEmpty ? '\nSkills: ${card.skillsPracticed.join(', ')}' : ''}',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => ref
                          .read(appDatabaseProvider)
                          .deleteDiaryCard(card.id),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _TapScaleRow extends StatelessWidget {
  const _TapScaleRow({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onSelect,
  });

  final String label;
  final int value;
  final Color activeColor;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            child: Wrap(
              spacing: 6,
              children: List.generate(6, (n) {
                final selected = value == n;
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onSelect(n),
                  child: Container(
                    width: 34,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? activeColor.withValues(alpha: 0.28)
                          : AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? activeColor
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Text(
                      '$n',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                        color: selected ? activeColor : AppColors.textMuted,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
