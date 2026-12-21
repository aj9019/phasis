import 'package:flutter/material.dart';
import '../../core/theme/phasis_theme.dart';
import '../../data/services/phasis_store.dart';
import '../calendar/calendar_screen.dart';
import '../home/home_screen.dart';
import '../settings/settings_screen.dart';
import '../track/track_screen.dart';

class AppShell extends StatefulWidget {
  final PhasisStore store;
  const AppShell({super.key, required this.store});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _tabs = [
    (label: 'Home', icon: Icons.home_rounded),
    (label: 'Calendar', icon: Icons.calendar_month_rounded),
    (label: 'Track', icon: Icons.add_circle_outline_rounded),
    (label: 'Settings', icon: Icons.settings_outlined),
  ];

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 1000;

    final pages = [
      HomeScreen(store: widget.store, onQuickLog: () => _goTo(2)),
      CalendarScreen(store: widget.store, onEditDate: () => _goTo(2)),
      TrackScreen(store: widget.store),
      SettingsScreen(store: widget.store),
    ];

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) {
          _goTo(0);
        }
      },
      child: Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: PhasisAmbientBackground()),
          Row(
            children: [
              if (isWide)
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _goTo,
                  extended: true,
                  minExtendedWidth: 224,
                  backgroundColor: Colors.white.withValues(alpha: 0.48),
                  leading: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Phasis',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Your cycle. Your space.',
                          style: TextStyle(
                            fontSize: 12,
                            color: PhasisColors.lightMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  destinations: _tabs
                      .map(
                        (t) => NavigationRailDestination(
                          icon: Icon(t.icon),
                          label: Text(t.label),
                        ),
                      )
                      .toList(),
                ),
              Expanded(
                child: Stack(
                  children: [
                    SafeArea(
                      bottom: isWide,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) {
                          return FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.025),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey(_index),
                          child: pages[_index],
                        ),
                      ),
                    ),
                    if (!isWide)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 14,
                        child: SafeArea(
                          top: false,
                          child: Center(
                            child: _FloatingPillNav(
                              currentIndex: _index,
                              onTap: _goTo,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

/// Floating dark pill bottom navigation bar inspired by Reference 5.
class _FloatingPillNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _FloatingPillNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const bg = PhasisColors.navPillLight;
    const activeBg = Colors.white;
    const activeFg = PhasisColors.navPillLight;
    const inactiveFg = Color(0xFFBDB0D0);

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_AppShellState._tabs.length, (i) {
          final tab = _AppShellState._tabs[i];
          final active = i == currentIndex;
          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: EdgeInsets.symmetric(
                horizontal: active ? 18 : 14,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: active ? activeBg : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  Icon(
                    tab.icon,
                    size: 20,
                    color: active ? activeFg : inactiveFg,
                  ),
                  if (active) ...[
                    const SizedBox(width: 8),
                    Text(
                      tab.label,
                      style: TextStyle(
                        color: activeFg,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
