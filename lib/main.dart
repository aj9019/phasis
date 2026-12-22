import 'dart:ui';
import 'package:flutter/material.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/phasis_theme.dart';
import 'data/services/phasis_store.dart';
import 'features/onboarding/onboarding_flow.dart';
import 'features/privacy/app_lock_screen.dart';
import 'features/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  final store = PhasisStore();
  await store.init();
  runApp(PhasisApp(store: store));
}

class PhasisApp extends StatelessWidget {
  final PhasisStore store;
  const PhasisApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Phasis',
          debugShowCheckedModeBanner: false,
          theme: PhasisTheme.light(),
          themeMode: ThemeMode.light,
          scrollBehavior: const _SmoothScrollBehavior(),
          home: !store.hasValidConsent
              ? OnboardingFlow(store: store)
              : store.isLocked
                  ? AppLockScreen(store: store)
                  : AppShell(store: store),
        );
      },
    );
  }
}

/// Silky-smooth iOS-style elastic scrolling across touch, trackpad, and mouse.
class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
