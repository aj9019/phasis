import 'package:flutter/material.dart';
import '../../core/theme/phasis_theme.dart';
import '../../data/models/cycle_models.dart';
import '../../data/services/phasis_store.dart';

class CalendarScreen extends StatefulWidget {
  final PhasisStore store;
  final VoidCallback onEditDate;
  const CalendarScreen({
    super.key,
    required this.store,
    required this.onEditDate,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);

  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pred = store.computePrediction();
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final calCard = _buildMonthCard(store, pred);
    final inspectorCard = _buildInspector(store, pred);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, isWide ? 32 : 104),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Calendar',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: calCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: inspectorCard),
                  ],
                )
              else ...[
                calCard,
                const SizedBox(height: 14),
                inspectorCard,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthCard(PhasisStore store, CyclePrediction pred) {
    final first = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = first.weekday % 7;
    final today = dateOnly(DateTime.now());

    return GlassCard(
      child: Column(
        children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => setState(() {
                    _visibleMonth = DateTime(
                      _visibleMonth.year,
                      _visibleMonth.month - 1,
                    );
                  }),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Text(
                  '${_monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _visibleMonth = DateTime(
                      _visibleMonth.year,
                      _visibleMonth.month + 1,
                    );
                  }),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Wrap(
              spacing: 14,
              children: [
                _LegendDot(PhasisColors.berry, 'Recorded Period'),
                _LegendDot(PhasisColors.lavender, 'Upcoming Cycle'),
                _LegendDot(PhasisColors.peach, 'Daily Log'),
              ],
            ),
            if (pred.hasEstimate && pred.estimatedStart != null) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: () => setState(() {
                  _visibleMonth = DateTime(
                    pred.estimatedStart!.year,
                    pred.estimatedStart!.month,
                  );
                  store.setSelectedDate(pred.estimatedStart!);
                }),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: PhasisColors.lavender.withValues(alpha: 0.35),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.event_repeat_rounded,
                        size: 16,
                        color: PhasisColors.berry,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Upcoming cycle: ${formatReadable(pred.estimatedStart!)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: PhasisColors.lightInk,
                          ),
                        ),
                      ),
                      const Text(
                        'View',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PhasisColors.berry,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('S'), Text('M'), Text('T'), Text('W'),
                Text('T'), Text('F'), Text('S'),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: leadingBlanks + daysInMonth,
              itemBuilder: (_, idx) {
                if (idx < leadingBlanks) return const SizedBox.shrink();
                final day = idx - leadingBlanks + 1;
                final d = DateTime(_visibleMonth.year, _visibleMonth.month, day);
                final recorded = store.isRecordedPeriod(d);
                final estimated = !recorded && pred.isEstimatedDate(d);
                final hasLog = !store.logFor(d).isEmpty;
                final isToday = d == today;
                final selected = d == store.selectedDate;

                return GestureDetector(
                  onTap: () => store.setSelectedDate(d),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: recorded
                          ? PhasisColors.berry
                          : estimated
                              ? PhasisColors.lavender.withValues(alpha: 0.4)
                              : Colors.transparent,
                      border: selected
                          ? Border.all(
                              color: Theme.of(context).colorScheme.onSurface,
                              width: 2,
                            )
                          : isToday
                              ? Border.all(color: PhasisColors.berry, width: 1.8)
                              : null,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '$day',
                          style: TextStyle(
                            fontWeight: (recorded || isToday)
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: recorded ? Colors.white : null,
                          ),
                        ),
                        if (hasLog)
                          Positioned(
                            bottom: 5,
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: recorded
                                    ? Colors.white
                                    : PhasisColors.peach,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
    );
  }

  Widget _buildInspector(PhasisStore store, CyclePrediction pred) {
    final d = store.selectedDate;
    final recorded = store.isRecordedPeriod(d);
    final estimated = !recorded && pred.isEstimatedDate(d);
    final log = store.logFor(d);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
            Text(
              formatReadable(d),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              recorded
                  ? 'Recorded period day'
                  : estimated
                      ? 'Estimated future period day'
                      : 'No period recorded for this day',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 12),
            if (log.isEmpty)
              const Text('No daily log saved for this date.')
            else ...[
              if (log.flow != null) Text('Flow: ${log.flow}'),
              if (log.mood != null) Text('Mood: ${log.mood}'),
              if (log.symptoms.isNotEmpty)
                Text(
                  'Symptoms: ${log.symptoms.map((s) => kSymptomOptions[s] ?? s).join(', ')}',
                ),
              if (log.note.isNotEmpty) Text('Note: ${log.note}'),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: widget.onEditDate,
              style: FilledButton.styleFrom(
                backgroundColor: PhasisColors.berry,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: const Text('Log / Edit This Date'),
            ),
          ],
        ),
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
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
