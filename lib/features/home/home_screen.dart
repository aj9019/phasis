import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/phasis_theme.dart';
import '../../data/models/cycle_models.dart';
import '../../data/services/phasis_store.dart';

class HomeScreen extends StatefulWidget {
  final PhasisStore store;
  final VoidCallback onQuickLog;
  const HomeScreen({super.key, required this.store, required this.onQuickLog});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _hydrationTips = [
    'Staying hydrated helps reduce menstrual bloating and may ease cramp discomfort (Mayo Clinic & ACOG).',
    'Warm water or caffeine-free herbal tea can help relax uterine muscles (Cleveland Clinic).',
    'Small, steady sips throughout the day support healthy circulation and energy levels (Harvard Health).',
    'Limiting excess salt while drinking water helps prevent uncomfortable fluid retention (ACOG).',
  ];

  int _tipIndex = 0;
  bool _showHormoneGraph = false;
  late final PageController _heroPageCtrl;
  Timer? _tipTimer;

  @override
  void initState() {
    super.initState();
    _heroPageCtrl = PageController();
    _tipTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      if (mounted) {
        setState(() => _tipIndex = (_tipIndex + 1) % _hydrationTips.length);
      }
    });
  }

  @override
  void dispose() {
    _heroPageCtrl.dispose();
    _tipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pred = store.computePrediction();
    final today = dateOnly(DateTime.now());
    final todayLog = store.logFor(today);
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return RefreshIndicator(
      color: PhasisColors.berry,
      backgroundColor: PhasisColors.cream,
      onRefresh: () async {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (mounted) setState(() {});
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(20, 16, 20, isWide ? 32 : 104),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(onQuickLog: widget.onQuickLog),
              const SizedBox(height: 18),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildCycleCircleCard(pred, today, todayLog.flow),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildStatsCard(pred),
                          const SizedBox(height: 14),
                          _buildSummaryCard(todayLog),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                _buildCycleCircleCard(pred, today, todayLog.flow),
                const SizedBox(height: 14),
                _buildStatsCard(pred),
                const SizedBox(height: 14),
                _buildSummaryCard(todayLog),
              ],
              const SizedBox(height: 14),
              _buildMoodCard(today, todayLog),
              const SizedBox(height: 14),
              _buildWaterCard(today),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// Big smooth circular monthly cycle ring that adapts dynamically to flow.
  Widget _buildCycleCircleCard(
    CyclePrediction pred,
    DateTime today,
    String? flow,
  ) {
    final int totalDays = pred.medianLength ?? 28;
    final int cycleDay = pred.cycleDay ?? 0;
    final double progress = pred.hasPeriod && cycleDay > 0
        ? ((cycleDay - 1) / totalDays).clamp(0.0, 1.0)
        : 0.0;
    final int periodDays = (pred.lastPeriod != null && pred.lastPeriod!.end != null)
        ? (pred.lastPeriod!.end!.difference(pred.lastPeriod!.start).inDays + 1)
            .clamp(1, 10)
        : 5;
    final double periodFraction = (periodDays / totalDays).clamp(0.04, 0.45);
    final double estFraction = (5 / totalDays).clamp(0.06, 0.25);
    final bool showOvulation = widget.store.showOvulation && pred.hasEstimate;
    final int ovDay = (totalDays - 14).clamp(8, totalDays - 8);
    final DateTime? fertileStart = pred.lastPeriod?.start.add(
      Duration(days: (ovDay - 4).clamp(1, totalDays)),
    );
    final DateTime? fertileEnd = pred.lastPeriod?.start.add(
      Duration(days: (ovDay + 1).clamp(1, totalDays)),
    );

    String chip = 'READY';
    String bigText = '—';
    String subTitle = 'Not enough data yet';
    String caption =
        'Log two or more period start dates to see your smooth monthly estimate.';

    if (pred.hasPeriod && !pred.hasEstimate) {
      chip = 'YOUR RHYTHM';
      bigText = cycleDay > 0 ? 'Day $cycleDay' : 'Day 1';
      subTitle = 'Listening to your rhythm';
      caption = 'Add one more cycle start to tune your monthly estimate.';
    } else if (pred.hasEstimate) {
      final daysUntil = pred.estimatedStart!.difference(today).inDays;
      chip = 'ESTIMATE';
      bigText = cycleDay > 0 ? 'Day $cycleDay' : 'Active';
      subTitle = daysUntil >= 0
          ? 'Next estimate in $daysUntil day${daysUntil == 1 ? '' : 's'}'
          : 'Estimated window passed';
      caption =
          'Estimated start: ${formatReadable(pred.estimatedStart!)} (±${pred.uncertaintyDays}d)';
    }

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Flexible(
                      child: Text(
                        'Cycle',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'How to read this circle',
                      icon: Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: PhasisColors.berry.withValues(alpha: 0.78),
                      ),
                      onPressed: () => _showCircleGuideDialog(
                        context,
                        progress: progress,
                        periodFraction: periodFraction,
                        estFraction: estFraction,
                        hasEstimate: pred.hasEstimate,
                        flow: flow,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: Colors.white.withValues(alpha: 0.58),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in const [
                      (false, 'Ring'),
                      (true, 'Graph'),
                    ])
                      GestureDetector(
                        onTap: () {
                          if (_showHormoneGraph == item.$1) return;
                          setState(() => _showHormoneGraph = item.$1);
                          _heroPageCtrl.animateToPage(
                            item.$1 ? 1 : 0,
                            duration: const Duration(milliseconds: 340),
                            curve: Curves.easeOutCubic,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: _showHormoneGraph == item.$1
                                ? PhasisColors.berry
                                : Colors.transparent,
                          ),
                          child: Text(
                            item.$2,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _showHormoneGraph == item.$1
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
          const SizedBox(height: 16),
          // Swipeable PageView between Monthly Cycle Circle and Hormone Graph
          SizedBox(
            height: 368,
            child: PageView(
              controller: _heroPageCtrl,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) {
                setState(() => _showHormoneGraph = index == 1);
              },
              children: [
                Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
              final ringSize =
                  math.min(268.0, math.max(196.0, constraints.maxWidth - 16));
              final innerSize = ringSize * 0.686;
              return SizedBox(
                width: ringSize,
                height: ringSize,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1400),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) {
                    return Opacity(
                      opacity: t,
                      child: Transform.scale(
                        scale: 0.92 + (0.08 * t),
                        child: CustomPaint(
                          painter: _MonthlyCycleCirclePainter(
                            progress: progress * t,
                            periodFraction: periodFraction,
                            estFraction: estFraction,
                            hasEstimate: pred.hasEstimate,
                            showOvulation: showOvulation,
                            ovulationFraction:
                                ((ovDay - 1) / totalDays).clamp(0.2, 0.8),
                            flow: flow,
                          ),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: Center(
                    child: Container(
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.72),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: PhasisColors.blush.withValues(alpha: 0.35),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              bigText,
                              style: const TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1,
                                color: PhasisColors.berry,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              subTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: PhasisColors.lightInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _HormoneGraphCard(
                    totalDays: totalDays,
                    cycleDay: cycleDay > 0 ? cycleDay : 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(2, (i) {
              final active = (_showHormoneGraph ? 1 : 0) == i;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: active
                      ? PhasisColors.berry
                      : PhasisColors.berry.withValues(alpha: 0.22),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: PhasisColors.lightMuted,
              height: 1.45,
            ),
          ),
          if (showOvulation && fertileStart != null && fertileEnd != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: PhasisColors.orange.withValues(alpha: 0.14),
                border: Border.all(
                  color: PhasisColors.orange.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                'Fertile window estimate: ${formatReadable(fertileStart)} – ${formatReadable(fertileEnd)} (peak ~Day $ovDay). Estimate only, not contraception guidance.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.38,
                  color: PhasisColors.lightInk,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showCircleGuideDialog(
    BuildContext context, {
    required double progress,
    required double periodFraction,
    required double estFraction,
    required bool hasEstimate,
    required String? flow,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: GlassCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 28,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'How to read your cycle circle',
                  style: TextStyle(
                    fontFamily: PhasisTheme.displayFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                // Live mini circle preview inside info popup
                Center(
                  child: SizedBox(
                    width: 112,
                    height: 112,
                    child: CustomPaint(
                      painter: _MonthlyCycleCirclePainter(
                        progress: progress == 0 ? 0.35 : progress,
                        periodFraction: periodFraction,
                        estFraction: estFraction,
                        hasEstimate: true,
                        flow: flow,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  color: PhasisColors.berry.withValues(alpha: 0.12),
                ),
                const SizedBox(height: 12),
                const _GuideRow(
                  color: PhasisColors.berry,
                  title: 'Berry arc',
                  body: 'Your recorded period days (measured from start to end date).',
                ),
                const _GuideRow(
                  color: PhasisColors.blushDeep,
                  title: 'Gradient & glowing dot',
                  body: 'Your exact current day progressing clockwise around the cycle.',
                ),
                const _GuideRow(
                  color: PhasisColors.lavender,
                  title: 'Lavender arc',
                  body: 'Estimated upcoming cycle window based on your cycle length.',
                ),
                const _GuideRow(
                  color: PhasisColors.orange,
                  title: 'Ring thickness & glow',
                  body: 'Adapts dynamically to your logged flow (Light, Medium, or Heavy).',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: PhasisColors.berry,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCard(CyclePrediction pred) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cycle Overview',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  'Last Recorded',
                  pred.lastPeriod != null
                      ? formatReadable(pred.lastPeriod!.start)
                      : 'None yet',
                ),
              ),
              Expanded(
                child: _MiniStat(
                  'Median Cycle',
                  pred.medianLength != null ? '~${pred.medianLength} days' : '—',
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Adjust cycle length',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Modify anytime if your date shifts',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: PhasisColors.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => widget.store
                    .setCustomCycleLength((pred.medianLength ?? 28) - 1),
                icon: const Icon(Icons.remove_rounded, size: 16),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '${pred.medianLength ?? 28}d',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PhasisColors.berry,
                  ),
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => widget.store
                    .setCustomCycleLength((pred.medianLength ?? 28) + 1),
                icon: const Icon(Icons.add_rounded, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Estimates are adjustable guides — not guarantees, medical advice, or contraception guidance.',
            style: TextStyle(
              fontSize: 12,
              color: PhasisColors.lightMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterCard(DateTime today) {
    final store = widget.store;
    final glasses = store.waterFor(today);
    final goal = store.waterGoal;
    final progress = (glasses / goal).clamp(0.0, 1.0);

    const waterMessages = [
      'Sip check — a cool glass goes a long way.',
      'Gentle nudge: hydrate your glow.',
      'Pause for a calm sip of water.',
      'Refill time — your body will thank you.',
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF7BC8F6).withValues(alpha: 0.22),
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Color(0xFF2B8EC4),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Water Intake',
                      style: TextStyle(
                        fontFamily: PhasisTheme.displayFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$glasses of $goal glasses today',
                      style: const TextStyle(
                        fontSize: 13,
                        color: PhasisColors.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed:
                    glasses > 0 ? () => store.addWaterGlass(today, -1) : null,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF2B8EC4),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  store.addWaterGlass(today, 1);
                  if (glasses + 1 == goal) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Hydration goal reached. Well done!'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.add_rounded, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 11,
                  backgroundColor: Colors.white.withValues(alpha: 0.6),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF4CA8DA),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: const Color(0xFF7BC8F6).withValues(alpha: 0.12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.health_and_safety_outlined,
                  size: 16,
                  color: Color(0xFF2B8EC4),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: Text(
                      _hydrationTips[_tipIndex],
                      key: ValueKey(_tipIndex),
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: PhasisColors.lightMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: PhasisColors.berry.withValues(alpha: 0.1)),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text(
              'Water reminder notifications',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              store.waterReminder
                  ? 'Active every 2h · “${waterMessages[glasses % waterMessages.length]}”'
                  : 'Tap to turn on gentle hydration nudges',
              style: const TextStyle(fontSize: 12),
            ),
            value: store.waterReminder,
            onChanged: (v) {
              store.setWaterReminder(v);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text(
                    v
                        ? waterMessages[DateTime.now().second % waterMessages.length]
                        : 'Water reminders paused.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMoodCard(DateTime today, DailyLog log) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Check-in',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'How are you feeling today? Tap to save instantly.',
            style: TextStyle(fontSize: 13, color: PhasisColors.lightMuted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kMoodOptions.map((m) {
              final active = log.mood == m.id;
              return ChoiceChip(
                selected: active,
                showCheckmark: false,
                backgroundColor: Colors.white.withValues(alpha: 0.85),
                selectedColor: PhasisColors.berry,
                avatar: Icon(
                  m.icon,
                  size: 16,
                  color: active ? Colors.white : PhasisColors.berry,
                ),
                label: Text(
                  m.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : PhasisColors.lightInk,
                  ),
                ),
                onSelected: (_) => widget.store.toggleQuickMood(today, m.id),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(DailyLog log) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's Summary",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (log.isEmpty)
            const Text(
              'No daily log for today yet. Tap Quick Log to add flow, mood, or symptoms.',
              style: TextStyle(
                fontSize: 13.5,
                color: PhasisColors.lightMuted,
                height: 1.45,
              ),
            )
          else ...[
            if (log.flow != null) Text('Flow: ${log.flow}'),
            if (log.mood != null) Text('Mood: ${log.mood}'),
            if (log.symptoms.isNotEmpty)
              Text(
                'Symptoms: ${log.symptoms.map((s) => kSymptomOptions[s] ?? s).join(', ')}',
              ),
            if (log.note.isNotEmpty) Text('Note: ${log.note}'),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: widget.onQuickLog,
              child: const Text("Edit Today's Log"),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onQuickLog;
  const _Header({required this.onQuickLog});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello · ${_greeting()}',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: PhasisColors.lightMuted,
              ),
            ),
            Text(
              formatReadable(DateTime.now()),
              style: const TextStyle(
                fontFamily: PhasisTheme.displayFont,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              TimeOfDay.now().format(context),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: PhasisColors.lightMuted,
              ),
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: onQuickLog,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Quick Log'),
          style: FilledButton.styleFrom(
            backgroundColor: PhasisColors.berry,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: PhasisColors.lightMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot(this.color, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: PhasisColors.lightMuted),
        ),
      ],
    );
  }
}

class _HormoneGraphCard extends StatefulWidget {
  final int totalDays;
  final int cycleDay;
  const _HormoneGraphCard({
    required this.totalDays,
    required this.cycleDay,
  });

  @override
  State<_HormoneGraphCard> createState() => _HormoneGraphCardState();
}

class _HormoneGraphCardState extends State<_HormoneGraphCard>
    with SingleTickerProviderStateMixin {
  String _selected = 'estrogen';
  double? _scrubFrac;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  static const _info = <String, (String label, Color color, String desc)>{
    'estrogen': (
      'Estrogen',
      PhasisColors.blushDeep,
      'Rises in the first half of the cycle to support energy and mood, peaking just before mid-cycle with a gentler second wave later.',
    ),
    'progesterone': (
      'Progesterone',
      Color(0xFF9C7CE3),
      'Rises smoothly in the second half of the cycle, creating a calmer, warmer phase before gently dipping as the next cycle approaches.',
    ),
    'lh': (
      'LH Surge',
      PhasisColors.orange,
      'Stays low most of the month, then makes a brief, sharp peak near mid-cycle to signal the transition into the second half.',
    ),
  };

  double _levelFor(String key, double t) {
    if (key == 'estrogen') {
      final p1 = math.exp(-math.pow((t - 0.44) / 0.14, 2));
      final p2 = 0.55 * math.exp(-math.pow((t - 0.74) / 0.16, 2));
      return (0.12 + 0.76 * p1 + 0.45 * p2).clamp(0.08, 0.96);
    }
    if (key == 'progesterone') {
      final p = math.exp(-math.pow((t - 0.74) / 0.16, 2));
      return (0.08 + 0.80 * p).clamp(0.06, 0.94);
    }
    final p = math.exp(-math.pow((t - 0.48) / 0.055, 2));
    return (0.10 + 0.82 * p).clamp(0.08, 0.96);
  }

  String _phaseTag(double level) {
    if (level >= 0.72) return 'Peak';
    if (level >= 0.42) return 'Rising';
    return 'Low';
  }

  @override
  Widget build(BuildContext context) {
    final todayFrac =
        ((widget.cycleDay - 1) / widget.totalDays).clamp(0.0, 1.0);
    final dayFrac = _scrubFrac ?? todayFrac;
    final inspectedDay =
        (dayFrac * widget.totalDays).round().clamp(1, widget.totalDays);
    final active = _info[_selected]!;
    final activeLevel = _levelFor(_selected, dayFrac);

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          // Live readout header bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: active.$2.withValues(alpha: 0.16),
                    border: Border.all(
                      color: active.$2.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: active.$2,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Day $inspectedDay · ${active.$1} ${_phaseTag(activeLevel)} (${(activeLevel * 100).round()}%)',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: PhasisColors.lightInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_scrubFrac != null)
                GestureDetector(
                  onTap: () => setState(() => _scrubFrac = null),
                  child: const Text(
                    'Reset to Today',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: PhasisColors.berry,
                    ),
                  ),
                )
              else
                const Text(
                  'Drag to inspect',
                  style: TextStyle(
                    fontSize: 11,
                    color: PhasisColors.lightMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withValues(alpha: 0.42),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.72),
                width: 1,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                void updateScrub(Offset localPos) {
                  setState(() {
                    _scrubFrac = (localPos.dx / w).clamp(0.0, 1.0);
                  });
                }

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => updateScrub(d.localPosition),
                  onHorizontalDragUpdate: (d) => updateScrub(d.localPosition),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, reveal, _) {
                      return AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (context, _) {
                          return SizedBox(
                            height: 126,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _HormoneCurvesPainter(
                                dayFraction: dayFrac,
                                selectedHormone: _selected,
                                reveal: reveal,
                                pulse: _pulseCtrl.value,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: _info.entries.map((entry) {
              final isActive = entry.key == _selected;
              final (label, color, _) = entry.value;
              return GestureDetector(
                onTap: () => setState(() => _selected = entry.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: isActive
                        ? color.withValues(alpha: 0.20)
                        : Colors.white.withValues(alpha: 0.62),
                    border: Border.all(
                      color: isActive ? color : Colors.white,
                      width: 1.1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w600,
                          color: PhasisColors.lightInk,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: Container(
              key: ValueKey(_selected),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white.withValues(alpha: 0.64),
                border: Border.all(
                  color: active.$2.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 38,
                    margin: const EdgeInsets.only(top: 2, right: 10),
                    decoration: BoxDecoration(
                      color: active.$2,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${active.$1} · ${_phaseTag(activeLevel)} (${(activeLevel * 100).round()}%)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: active.$2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          active.$3,
                          style: const TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: PhasisColors.lightInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(
                Icons.info_outline_rounded,
                size: 12.5,
                color: PhasisColors.lightMuted,
              ),
              SizedBox(width: 4),
              Flexible(
                child: Text(
                  'Illustrative science-backed curve — not a lab test. Every cycle is unique.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontStyle: FontStyle.italic,
                    color: PhasisColors.lightMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HormoneCurvesPainter extends CustomPainter {
  final double dayFraction;
  final String selectedHormone;
  final double reveal;
  final double pulse;

  _HormoneCurvesPainter({
    required this.dayFraction,
    required this.selectedHormone,
    required this.reveal,
    required this.pulse,
  });

  double _estrogen(double t) {
    final p1 = math.exp(-math.pow((t - 0.44) / 0.14, 2));
    final p2 = 0.55 * math.exp(-math.pow((t - 0.74) / 0.16, 2));
    return (0.12 + 0.76 * p1 + 0.45 * p2).clamp(0.08, 0.96);
  }

  double _progesterone(double t) {
    final p = math.exp(-math.pow((t - 0.74) / 0.16, 2));
    return (0.08 + 0.80 * p).clamp(0.06, 0.94);
  }

  double _lh(double t) {
    final p = math.exp(-math.pow((t - 0.48) / 0.055, 2));
    return (0.10 + 0.82 * p).clamp(0.08, 0.96);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height - 8;

    // Subtle phase background tint bands
    final phaseBands = [
      (0.0, 0.18, PhasisColors.berry.withValues(alpha: 0.06)),
      (0.18, 0.45, PhasisColors.blush.withValues(alpha: 0.06)),
      (0.45, 0.54, PhasisColors.orange.withValues(alpha: 0.09)),
      (0.54, 1.0, const Color(0xFF9C7CE3).withValues(alpha: 0.06)),
    ];
    for (final band in phaseBands) {
      canvas.drawRect(
        Rect.fromLTRB(w * band.$1, 0, w * band.$2, h),
        Paint()..color = band.$3,
      );
    }

    final gridPaint = Paint()
      ..color = PhasisColors.berry.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = h * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    void drawCurve(String key, double Function(double) fn, Color color) {
      final isFocus = selectedHormone == key;
      final path = Path();
      final fill = Path();
      const steps = 80;
      final maxStep = (steps * reveal).round().clamp(1, steps);
      for (var i = 0; i <= maxStep; i++) {
        final t = i / steps;
        final x = t * w;
        final y = h * (1 - fn(t));
        if (i == 0) {
          path.moveTo(x, y);
          fill.moveTo(x, h);
          fill.lineTo(x, y);
        } else {
          path.lineTo(x, y);
          fill.lineTo(x, y);
        }
      }
      final endX = (maxStep / steps) * w;
      fill.lineTo(endX, h);
      fill.close();

      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: isFocus ? 0.30 : 0.06),
              color.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: isFocus ? 1.0 : 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isFocus ? 3.2 : 1.7
          ..strokeCap = StrokeCap.round,
      );
    }

    drawCurve('estrogen', _estrogen, PhasisColors.blushDeep);
    drawCurve('progesterone', _progesterone, const Color(0xFF9C7CE3));
    drawCurve('lh', _lh, PhasisColors.orange);

    final todayX = dayFraction * w;
    canvas.drawLine(
      Offset(todayX, 0),
      Offset(todayX, h),
      Paint()
        ..color = PhasisColors.berry.withValues(alpha: 0.65)
        ..strokeWidth = 1.8,
    );

    if (dayFraction <= reveal + 0.02) {
      for (final entry in [
        ('estrogen', _estrogen(dayFraction), PhasisColors.blushDeep),
        ('progesterone', _progesterone(dayFraction), const Color(0xFF9C7CE3)),
        ('lh', _lh(dayFraction), PhasisColors.orange),
      ]) {
        final isFocus = selectedHormone == entry.$1;
        final y = h * (1 - entry.$2);
        if (isFocus) {
          // Soft breathing halo around active dot
          canvas.drawCircle(
            Offset(todayX, y),
            9.5 + (pulse * 4.5),
            Paint()..color = entry.$3.withValues(alpha: 0.24 - (pulse * 0.12)),
          );
        }
        canvas.drawCircle(
          Offset(todayX, y),
          isFocus ? 6.5 : 4.0,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(todayX, y),
          isFocus ? 4.2 : 2.5,
          Paint()..color = entry.$3,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HormoneCurvesPainter old) =>
      old.dayFraction != dayFraction ||
      old.selectedHormone != selectedHormone ||
      old.reveal != reveal ||
      old.pulse != pulse;
}

class _GuideRow extends StatelessWidget {
  final Color color;
  final String title;
  final String body;
  const _GuideRow({
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 11,
            height: 11,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: PhasisColors.lightMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Smooth glowing circular monthly period cycle painter that adapts to flow.
class _MonthlyCycleCirclePainter extends CustomPainter {
  final double progress;
  final double periodFraction;
  final double estFraction;
  final bool hasEstimate;
  final bool showOvulation;
  final double ovulationFraction;
  final String? flow;

  _MonthlyCycleCirclePainter({
    required this.progress,
    required this.periodFraction,
    required this.estFraction,
    required this.hasEstimate,
    this.showOvulation = false,
    this.ovulationFraction = 0.5,
    this.flow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;
    final double strokeWidth = switch (flow) {
      'heavy' => 27.0,
      'medium' => 23.0,
      'light' => 18.0,
      _ => 21.0,
    };
    final List<Color> flowColors = switch (flow) {
      'heavy' => const [
          Color(0xFF9E2F57),
          PhasisColors.berry,
          PhasisColors.blushDeep,
          Color(0xFF9E2F57),
        ],
      'medium' => const [
          PhasisColors.berry,
          PhasisColors.blushDeep,
          PhasisColors.orange,
          PhasisColors.berry,
        ],
      'light' => const [
          PhasisColors.blush,
          PhasisColors.peach,
          PhasisColors.lavender,
          PhasisColors.blush,
        ],
      _ => const [
          PhasisColors.berry,
          PhasisColors.blushDeep,
          PhasisColors.peach,
          PhasisColors.lavender,
          PhasisColors.berry,
        ],
    };
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle outer radial ticks
    final tickPaint = Paint()
      ..color = PhasisColors.berry.withValues(alpha: flow == 'heavy' ? 0.28 : 0.16)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const ticks = 48;
    for (var i = 0; i < ticks; i++) {
      final a = (i / ticks) * 2 * math.pi - math.pi / 2;
      final r1 = size.width * 0.485;
      final r2 = size.width * 0.50;
      canvas.drawLine(
        Offset(center.dx + math.cos(a) * r1, center.dy + math.sin(a) * r1),
        Offset(center.dx + math.cos(a) * r2, center.dy + math.sin(a) * r2),
        tickPaint,
      );
    }

    // Soft glass base track
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.65);
    canvas.drawCircle(center, radius, trackPaint);

    // Recorded period arc (accurately proportional to logged period days)
    final periodPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = PhasisColors.berry.withValues(alpha: flow == 'heavy' ? 0.92 : 0.78);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * periodFraction,
      false,
      periodPaint,
    );

    // Optional glowing fertile window & peak ovulation arc
    if (showOvulation) {
      final fStart = -math.pi / 2 + 2 * math.pi * (ovulationFraction - 0.14);
      const fSweep = 2 * math.pi * 0.20;
      canvas.drawArc(
        rect,
        fStart,
        fSweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth + 4
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
          ..color = PhasisColors.orange.withValues(alpha: 0.42),
      );
      canvas.drawArc(
        rect,
        fStart,
        fSweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 0.72
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFB56B),
      );
      final ovAngle = -math.pi / 2 + 2 * math.pi * ovulationFraction;
      final ovPt = Offset(
        center.dx + math.cos(ovAngle) * radius,
        center.dy + math.sin(ovAngle) * radius,
      );
      canvas.drawCircle(ovPt, 8.5, Paint()..color = Colors.white);
      canvas.drawCircle(ovPt, 5, Paint()..color = PhasisColors.orange);
    }

    // Estimated next window arc positioned accurately right before cycle wraps
    if (hasEstimate) {
      final estPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = PhasisColors.lavender.withValues(alpha: 0.85);
      canvas.drawArc(
        rect,
        -math.pi / 2 + 2 * math.pi * (1.0 - estFraction),
        2 * math.pi * estFraction,
        false,
        estPaint,
      );
    }

    // Smooth gradient progress arc adapted to flow
    if (progress > 0.01) {
      final sweep = 2 * math.pi * progress;
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + (flow == 'heavy' ? 10 : 6)
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9)
        ..color = (flow == 'heavy'
                ? PhasisColors.berry
                : PhasisColors.blushDeep)
            .withValues(alpha: flow == 'heavy' ? 0.5 : 0.38);
      canvas.drawArc(rect, -math.pi / 2, sweep, false, glowPaint);

      final progPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 1.5 * math.pi,
          colors: flowColors,
        ).createShader(rect);
      canvas.drawArc(rect, -math.pi / 2, sweep, false, progPaint);

      // Glowing indicator knob
      final knobAngle = -math.pi / 2 + sweep;
      final knob = Offset(
        center.dx + math.cos(knobAngle) * radius,
        center.dy + math.sin(knobAngle) * radius,
      );
      canvas.drawCircle(knob, 10, Paint()..color = Colors.white);
      canvas.drawCircle(knob, 6, Paint()..color = PhasisColors.berry);
    }
  }

  @override
  bool shouldRepaint(covariant _MonthlyCycleCirclePainter old) =>
      old.progress != progress ||
      old.hasEstimate != hasEstimate ||
      old.flow != flow;
}
