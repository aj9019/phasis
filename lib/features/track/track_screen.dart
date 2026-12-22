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
            const SizedBox(height: 16),
            _BodyPainSelector(
              selected: _symptoms,
              onToggle: (code) {
                setState(() {
                  if (_symptoms.contains(code)) {
                    _symptoms.remove(code);
                  } else {
                    _symptoms.add(code);
                  }
                });
              },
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

/// Interactive minimal body silhouette for selecting painful areas (Front/Back).
class _BodyPainSelector extends StatefulWidget {
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  const _BodyPainSelector({
    required this.selected,
    required this.onToggle,
  });

  @override
  State<_BodyPainSelector> createState() => _BodyPainSelectorState();
}

class _BodyPainSelectorState extends State<_BodyPainSelector>
    with SingleTickerProviderStateMixin {
  bool _isBackView = false;
  late final AnimationController _pulseCtrl;

  static const _frontZones =
      <({String id, String label, IconData icon, double x, double y})>[
    (id: 'pain_head', label: 'Head', icon: Icons.psychology_outlined, x: 0.50, y: 0.10),
    (id: 'pain_left_temple', label: 'Left Temple', icon: Icons.adjust_rounded, x: 0.43, y: 0.10),
    (id: 'pain_right_temple', label: 'Right Temple', icon: Icons.adjust_rounded, x: 0.57, y: 0.10),
    (id: 'pain_neck_front', label: 'Neck', icon: Icons.face_retouching_natural_outlined, x: 0.50, y: 0.19),
    (id: 'pain_left_chest', label: 'Left Chest', icon: Icons.favorite_border_rounded, x: 0.43, y: 0.29),
    (id: 'pain_right_chest', label: 'Right Chest', icon: Icons.favorite_border_rounded, x: 0.57, y: 0.29),
    (id: 'pain_upper_belly', label: 'Upper Belly', icon: Icons.spa_outlined, x: 0.50, y: 0.39),
    (id: 'pain_lower_belly', label: 'Lower Belly', icon: Icons.healing_outlined, x: 0.50, y: 0.47),
    (id: 'pain_left_side', label: 'Left Side', icon: Icons.circle_outlined, x: 0.40, y: 0.48),
    (id: 'pain_right_side', label: 'Right Side', icon: Icons.circle_outlined, x: 0.60, y: 0.48),
    (id: 'pain_pelvis', label: 'Pelvis', icon: Icons.adjust_rounded, x: 0.50, y: 0.56),
    (id: 'pain_left_thigh', label: 'Left Thigh', icon: Icons.directions_walk_rounded, x: 0.43, y: 0.70),
    (id: 'pain_right_thigh', label: 'Right Thigh', icon: Icons.directions_walk_rounded, x: 0.57, y: 0.70),
    (id: 'pain_knees', label: 'Knees', icon: Icons.airline_seat_legroom_normal_rounded, x: 0.50, y: 0.80),
    (id: 'pain_legs', label: 'Legs', icon: Icons.directions_run_rounded, x: 0.50, y: 0.90),
  ];

  static const _backZones =
      <({String id, String label, IconData icon, double x, double y})>[
    (id: 'pain_back_head', label: 'Head', icon: Icons.psychology_outlined, x: 0.50, y: 0.10),
    (id: 'pain_neck', label: 'Neck', icon: Icons.face_retouching_natural_outlined, x: 0.50, y: 0.19),
    (id: 'pain_left_shoulder', label: 'L. Shoulder', icon: Icons.accessibility_new_rounded, x: 0.37, y: 0.25),
    (id: 'pain_right_shoulder', label: 'R. Shoulder', icon: Icons.accessibility_new_rounded, x: 0.63, y: 0.25),
    (id: 'pain_upper_back', label: 'Upper Back', icon: Icons.accessibility_new_rounded, x: 0.50, y: 0.30),
    (id: 'pain_mid_back', label: 'Mid Back', icon: Icons.spa_outlined, x: 0.50, y: 0.39),
    (id: 'pain_lower_back', label: 'Lower Back', icon: Icons.airline_seat_recline_normal_rounded, x: 0.50, y: 0.47),
    (id: 'pain_left_hip', label: 'Left Hip', icon: Icons.circle_outlined, x: 0.40, y: 0.56),
    (id: 'pain_right_hip', label: 'Right Hip', icon: Icons.circle_outlined, x: 0.60, y: 0.56),
    (id: 'pain_tailbone', label: 'Tailbone', icon: Icons.adjust_rounded, x: 0.50, y: 0.59),
    (id: 'pain_calves', label: 'Calves', icon: Icons.directions_run_rounded, x: 0.50, y: 0.84),
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final zones = _isBackView ? _backZones : _frontZones;
    final allZones = [..._frontZones, ..._backZones];
    final activeLabels = allZones
        .where((z) => widget.selected.contains(z.id))
        .map((z) => z.label)
        .toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.46),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.82),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.accessibility_new_rounded,
                size: 18,
                color: PhasisColors.berry,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Areas Paining',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: Colors.white.withValues(alpha: 0.72),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in const [(false, 'Front'), (true, 'Back')])
                      GestureDetector(
                        onTap: () => setState(() => _isBackView = item.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: _isBackView == item.$1
                                ? PhasisColors.berry
                                : Colors.transparent,
                          ),
                          child: Text(
                            item.$2,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _isBackView == item.$1
                                  ? Colors.white
                                  : PhasisColors.lightMuted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap dots or labels to mark discomfort areas.',
            style: TextStyle(fontSize: 12, color: PhasisColors.lightMuted),
          ),
          const SizedBox(height: 12),
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: SizedBox(
                key: ValueKey(_isBackView),
                width: 170,
                height: 310,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    return AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (context, _) {
                        final pulse = _pulseCtrl.value;
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: ColorFiltered(
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFFF6C6D5),
                                  BlendMode.modulate,
                                ),
                                child: Opacity(
                                  opacity: 0.94,
                                  child: Image.asset(
                                    _isBackView
                                        ? 'assets/images/body_back.png'
                                        : 'assets/images/body_front.png',
                                    fit: BoxFit.contain,
                                    color: PhasisColors.berry
                                        .withValues(alpha: 0.16),
                                    colorBlendMode: BlendMode.darken,
                                  ),
                                ),
                              ),
                            ),
                            for (final zone in zones)
                              if (widget.selected.contains(zone.id))
                                Positioned(
                                  left: (zone.x * w) - 24 - (pulse * 6),
                                  top: (zone.y * h) - 24 - (pulse * 6),
                                  child: IgnorePointer(
                                    child: Container(
                                      width: 48 + (pulse * 12),
                                      height: 48 + (pulse * 12),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            PhasisColors.blushDeep.withValues(
                                                alpha: 0.40 - (pulse * 0.16)),
                                            PhasisColors.blushDeep
                                                .withValues(alpha: 0.0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            for (final zone in zones)
                              Positioned(
                                left: (zone.x * w) - 14,
                                top: (zone.y * h) - 14,
                                child: GestureDetector(
                                  onTap: () => widget.onToggle(zone.id),
                                  child: Tooltip(
                                    message: zone.label,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        width: widget.selected.contains(zone.id)
                                            ? 18
                                            : 13,
                                        height:
                                            widget.selected.contains(zone.id)
                                                ? 18
                                                : 13,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: widget.selected
                                                  .contains(zone.id)
                                              ? PhasisColors.berry
                                              : Colors.white
                                                  .withValues(alpha: 0.92),
                                          border: Border.all(
                                            color: widget.selected
                                                    .contains(zone.id)
                                                ? Colors.white
                                                : PhasisColors.berry
                                                    .withValues(alpha: 0.55),
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: zones.map((z) {
              final isOn = widget.selected.contains(z.id);
              return GestureDetector(
                onTap: () => widget.onToggle(z.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: isOn
                        ? PhasisColors.berry
                        : Colors.white.withValues(alpha: 0.72),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        z.icon,
                        size: 13.5,
                        color: isOn ? Colors.white : PhasisColors.berry,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        z.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isOn ? Colors.white : PhasisColors.lightInk,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (activeLabels.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: PhasisColors.berry.withValues(alpha: 0.08),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.spa_outlined,
                    size: 15,
                    color: PhasisColors.berry,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${activeLabels.length} selected: ${activeLabels.join(', ')}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: PhasisColors.lightInk,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      final toClear = allZones
                          .where((z) => widget.selected.contains(z.id))
                          .map((z) => z.id)
                          .toList();
                      for (final id in toClear) {
                        widget.onToggle(id);
                      }
                    },
                    child: const Text(
                      'Clear',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: PhasisColors.berry,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BodySilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          PhasisColors.blush.withValues(alpha: 0.42),
          PhasisColors.peach.withValues(alpha: 0.34),
          PhasisColors.lavender.withValues(alpha: 0.28),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final strokePaint = Paint()
      ..color = PhasisColors.berry.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Soft glow behind figure
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.48),
        width: w * 0.58,
        height: h * 0.84,
      ),
      Paint()
        ..color = PhasisColors.blush.withValues(alpha: 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // Slender oval head
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.10),
      width: w * 0.165,
      height: h * 0.125,
    );
    canvas.drawOval(headRect, fillPaint);
    canvas.drawOval(headRect, strokePaint);

    // Slender, graceful female figure silhouette
    final body = Path()
      // Left slender neck
      ..moveTo(w * 0.465, h * 0.165)
      ..lineTo(w * 0.46, h * 0.205)
      // Left soft shoulder into slim arm
      ..quadraticBezierTo(w * 0.35, h * 0.215, w * 0.31, h * 0.27)
      ..quadraticBezierTo(w * 0.255, h * 0.38, w * 0.225, h * 0.515)
      ..quadraticBezierTo(w * 0.22, h * 0.545, w * 0.245, h * 0.545)
      ..quadraticBezierTo(w * 0.27, h * 0.54, w * 0.285, h * 0.50)
      ..quadraticBezierTo(w * 0.31, h * 0.39, w * 0.345, h * 0.315)
      // Left bust -> slender waist -> softly rounded hip
      ..quadraticBezierTo(w * 0.375, h * 0.38, w * 0.395, h * 0.425)
      ..quadraticBezierTo(w * 0.335, h * 0.505, w * 0.345, h * 0.605)
      // Left slim leg outer
      ..quadraticBezierTo(w * 0.365, h * 0.77, w * 0.395, h * 0.935)
      ..quadraticBezierTo(w * 0.41, h * 0.962, w * 0.445, h * 0.958)
      ..quadraticBezierTo(w * 0.468, h * 0.952, w * 0.47, h * 0.92)
      // Left leg inner
      ..quadraticBezierTo(w * 0.482, h * 0.76, w * 0.492, h * 0.62)
      ..quadraticBezierTo(w * 0.50, h * 0.608, w * 0.508, h * 0.62)
      // Right leg inner
      ..quadraticBezierTo(w * 0.518, h * 0.76, w * 0.53, h * 0.92)
      ..quadraticBezierTo(w * 0.532, h * 0.952, w * 0.555, h * 0.958)
      ..quadraticBezierTo(w * 0.59, h * 0.962, w * 0.605, h * 0.935)
      // Right slim leg outer
      ..quadraticBezierTo(w * 0.635, h * 0.77, w * 0.655, h * 0.605)
      // Right hip -> slender waist -> bust
      ..quadraticBezierTo(w * 0.665, h * 0.505, w * 0.605, h * 0.425)
      ..quadraticBezierTo(w * 0.625, h * 0.38, w * 0.655, h * 0.315)
      // Right slim arm back up to soft shoulder
      ..quadraticBezierTo(w * 0.69, h * 0.39, w * 0.715, h * 0.50)
      ..quadraticBezierTo(w * 0.73, h * 0.54, w * 0.755, h * 0.545)
      ..quadraticBezierTo(w * 0.78, h * 0.545, w * 0.775, h * 0.515)
      ..quadraticBezierTo(w * 0.745, h * 0.38, w * 0.69, h * 0.27)
      ..quadraticBezierTo(w * 0.65, h * 0.215, w * 0.54, h * 0.205)
      ..lineTo(w * 0.535, h * 0.165)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Subtle waist contour line
    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.405, h * 0.425),
      Offset(w * 0.595, h * 0.425),
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
