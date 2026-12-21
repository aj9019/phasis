import 'package:flutter/material.dart';
import '../../core/theme/phasis_theme.dart';
import '../../data/services/phasis_store.dart';

class AppLockScreen extends StatefulWidget {
  final PhasisStore store;
  const AppLockScreen({super.key, required this.store});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final _pinCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  void _tryUnlock() {
    final ok = widget.store.unlockApp(_pinCtrl.text.trim());
    if (!ok) {
      setState(() => _error = 'Incorrect PIN. Please try again.');
      _pinCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: PhasisAmbientBackground()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: GlassCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.85),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    PhasisColors.orange.withValues(alpha: 0.25),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/phasis_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Phasis is locked',
                          style: TextStyle(
                            fontFamily: PhasisTheme.displayFont,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Enter your 4-digit PIN to continue.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: PhasisColors.lightMuted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _pinCtrl,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          maxLength: 4,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            letterSpacing: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            hintText: '••••',
                            counterText: '',
                            errorText: _error,
                          ),
                          onSubmitted: (_) => _tryUnlock(),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            onPressed: _tryUnlock,
                            style: FilledButton.styleFrom(
                              backgroundColor: PhasisColors.berry,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Unlock'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
