import 'package:flutter/material.dart';
import '../../core/theme/phasis_theme.dart';
import '../../data/models/cycle_models.dart';
import '../../data/services/phasis_store.dart';

class TrackScreen extends StatefulWidget {
  final PhasisStore store;
  const TrackScreen({super.key, required this.store});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  DateTime _startDate = dateOnly(DateTime.now());
  DateTime? _endDate;
  String? _periodError;

  String? _flow;
  String? _mood;
  final Set<String> _symptoms = {};
  final _noteCtrl = TextEditingController();
  DateTime? _lastSyncedDate;

  void _syncLogFields(DateTime date) {
    final log = widget.store.logFor(date);
    _flow = log.flow;
    _mood = log.mood;
    _symptoms
      ..clear()
      ..addAll(log.symptoms);
    _noteCtrl.text = log.note;
    _lastSyncedDate = date;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  static const _reliefTips = [
    (
      'Heat therapy helps',
      'Applying a warm heating pad to your lower abdomen helps relax uterine muscles (ACOG).',
    ),
    (
      'Stay gently hydrated',
      'Warm water or herbal tea can help reduce bloating and ease cramp discomfort (Mayo Clinic).',
    ),
    (
      'Light movement works',
      'Gentle stretching or a short walk supports circulation and natural endorphins (Cleveland Clinic).',
    ),
    (
      'Rest & magnesium-rich foods',
      'Quality rest paired with leafy greens, nuts, or bananas may ease tension (Harvard Health).',
    ),
  ];

  void _showCalmConfirmation(String heading) {
    final tip = _reliefTips[DateTime.now().second % _reliefTips.length];
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.18),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: GlassCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 28,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PhasisColors.berry.withValues(alpha: 0.12),
                  ),
                  child: const Icon(
                    Icons.spa_rounded,
                    color: PhasisColors.berry,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  heading,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: PhasisTheme.displayFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: PhasisColors.berry.withValues(alpha: 0.12),
                ),
                const SizedBox(height: 12),
                Text(
                  tip.$1,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PhasisColors.berry,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip.$2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: PhasisColors.lightMuted,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: PhasisColors.berry,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<DateTime?> _pickDate(DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final date = store.selectedDate;
    if (_lastSyncedDate != date) {
      _syncLogFields(date);
    }
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final periodCard = _buildPeriodCard(store);
    final logCard = _buildDailyLogCard(store, date);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, isWide ? 32 : 104),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Track',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: periodCard),
                    const SizedBox(width: 16),
                    Expanded(child: logCard),
                  ],
                )
              else ...[
                periodCard,
                const SizedBox(height: 14),
                logCard,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodCard(PhasisStore store) {
    final history = [...store.periods]..sort((a, b) => b.start.compareTo(a.start));
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
            const Text(
              'My Cycle Days',
              style: TextStyle(
                fontFamily: PhasisTheme.displayFont,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mark when it began, and when it eased.',
              style: TextStyle(fontSize: 13, color: PhasisColors.lightMuted),
            ),
            const SizedBox(height: 14),
            _DatePickerTile(
              label: 'Start Date',
              value: formatReadable(_startDate),
              icon: Icons.calendar_today_rounded,
              onTap: () async {
                final picked = await _pickDate(_startDate);
                if (picked != null) setState(() => _startDate = picked);
              },
            ),
            const SizedBox(height: 10),
            _DatePickerTile(
              label: 'End Date (optional)',
              value: _endDate != null
                  ? formatReadable(_endDate!)
                  : 'Still ongoing or skip',
              icon: Icons.event_available_rounded,
              onClear: _endDate != null
                  ? () => setState(() => _endDate = null)
                  : null,
              onTap: () async {
                final picked = await _pickDate(_endDate ?? _startDate);
                if (picked != null) setState(() => _endDate = picked);
              },
            ),
            if (_periodError != null) ...[
              const SizedBox(height: 8),
              Text(
                _periodError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final err = store.addPeriod(_startDate, _endDate);
                setState(() {
                  _periodError = err;
                  if (err == null) _endDate = null;
                });
                if (err == null && mounted) {
                  _showCalmConfirmation('Cycle days saved');
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: PhasisColors.berry,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: const Text('Save Period Record'),
            ),
            const SizedBox(height: 18),
            const Text(
              'Past Days',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (history.isEmpty)
              const Text('No period records yet.')
            else
              ...history.map(
                (p) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${formatReadable(p.start)}${p.end != null ? ' → ${formatReadable(p.end!)}' : ''}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => store.deletePeriod(p.id),
                  ),
                ),
              ),
          ],
        ),
    );
  }

  Widget _buildDailyLogCard(PhasisStore store, DateTime date) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
            Text(
              'Daily Log · ${formatReadable(date)}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'All fields are optional — skip anything you like.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 14),
            const Text('Flow', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                ('light', 'Light', Icons.water_drop_outlined),
                ('medium', 'Medium', Icons.opacity_rounded),
                ('heavy', 'Heavy', Icons.water_drop_rounded),
              ].map((item) {
                final (id, label, icon) = item;
                final active = _flow == id;
                return ChoiceChip(
                  showCheckmark: false,
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  selectedColor: PhasisColors.berry,
                  avatar: Icon(
                    icon,
                    size: 16,
                    color: active ? Colors.white : PhasisColors.berry,
                  ),
                  label: Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : PhasisColors.lightInk,
                    ),
                  ),
                  selected: active,
                  onSelected: (sel) => setState(() => _flow = sel ? id : null),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text('Mood', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: kMoodOptions.map((m) {
                return ChoiceChip(
                  avatar: Icon(
                    m.icon,
                    size: 16,
                    color: _mood == m.id ? Colors.white : PhasisColors.berry,
                  ),
                  label: Text(m.label),
                  selected: _mood == m.id,
                  onSelected: (sel) =>
                      setState(() => _mood = sel ? m.id : null),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text('Symptoms', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kSymptomOptionsList.map((s) {
                final selected = _symptoms.contains(s.id);
                return FilterChip(
                  showCheckmark: false,
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  selectedColor: PhasisColors.berry,
                  avatar: Icon(
                    s.icon,
                    size: 16,
                    color: selected ? Colors.white : PhasisColors.berry,
                  ),
                  label: Text(
                    s.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : PhasisColors.lightInk,
                    ),
                  ),
                  selected: selected,
                  onSelected: (sel) => setState(() {
                    if (sel) {
                      _symptoms.add(s.id);
                    } else {
                      _symptoms.remove(s.id);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Private note (optional)',
                hintText: 'Anything you want to remember...',
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                store.saveLog(
                  date,
                  DailyLog(
                    flow: _flow,
                    mood: _mood,
                    symptoms: _symptoms.toList(),
                    note: _noteCtrl.text.trim(),
                  ),
                );
                _showCalmConfirmation('Daily log saved');
              },
              style: FilledButton.styleFrom(
                backgroundColor: PhasisColors.berry,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: const Text('Save Daily Log'),
            ),
          ],
        ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withValues(alpha: 0.62),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.85),
            width: 1.1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PhasisColors.berry.withValues(alpha: 0.12),
              ),
              child: Icon(icon, size: 18, color: PhasisColors.berry),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: PhasisColors.lightMuted,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: PhasisColors.lightInk,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 18),
                color: PhasisColors.lightMuted,
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                color: PhasisColors.berry,
              ),
          ],
        ),
      ),
    );
  }
}
