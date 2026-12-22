import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/phasis_theme.dart';
import '../../data/services/phasis_store.dart';

class OnboardingFlow extends StatefulWidget {
  final PhasisStore store;
  const OnboardingFlow({super.key, required this.store});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0; // 0: Welcome, 1: Privacy, 2: Consent, 3: Declined
  bool _chkPrivacy = false;
  bool _chkTerms = false;

  @override
  Widget build(BuildContext context) {
    final isWelcome = _step == 0;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: PhasisAmbientBackground()),
          SafeArea(
            child: isWelcome
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: _buildWelcome(),
                      ),
                    ),
                  )
                : Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: GlassCard(
                          padding: const EdgeInsets.all(28),
                          borderRadius: 32,
                          blur: 24,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_step < 3) _ProgressDots(step: _step),
                              const SizedBox(height: 20),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 240),
                                child: _buildStep(),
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

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildWelcome();
      case 1:
        return _buildPrivacy();
      case 2:
        return _buildConsent();
      default:
        return _buildDeclined();
    }
  }

  Widget _buildWelcome() {
    return _AnimatedWelcomeSequence(
      key: const ValueKey('welcome'),
      onComplete: () => setState(() => _step = 1),
    );
  }

  Widget _buildPrivacy() {
    return _FeaturesShowcase(
      key: const ValueKey('features'),
      onContinue: () => setState(() => _step = 2),
      onBack: () => setState(() => _step = 0),
    );
  }

  Widget _buildConsent() {
    final canContinue = _chkPrivacy && _chkTerms;
    const muted = PhasisColors.lightMuted;
    return Column(
      key: const ValueKey('consent'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'STEP 3 OF 3',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your choice matters.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: PhasisTheme.displayFont,
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Phasis stores your period dates, flow, mood, symptoms, and optional notes locally on this device so you can view your calendar and estimates. You can delete everything anytime.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 13.5, height: 1.5),
        ),
        const SizedBox(height: 18),
        Divider(height: 1, color: PhasisColors.berry.withValues(alpha: 0.12)),
        const SizedBox(height: 16),
        _ConsentOptionRow(
          checked: _chkPrivacy,
          onTap: () => setState(() => _chkPrivacy = !_chkPrivacy),
          child: const Text(
            'I understand and consent to Phasis storing my period, mood, and symptom information locally on my device in encrypted form.',
            style: TextStyle(fontSize: 13.5, height: 1.45),
          ),
        ),
        const SizedBox(height: 10),
        _ConsentOptionRow(
          checked: _chkTerms,
          onTap: () => setState(() => _chkTerms = !_chkTerms),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'I have read and agree to the ',
                style: TextStyle(fontSize: 13.5, height: 1.45),
              ),
              GestureDetector(
                onTap: () => showPolicyDialog(context, isPrivacy: true),
                child: Text(
                  'Privacy Policy',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const Text(' and ', style: TextStyle(fontSize: 13.5)),
              GestureDetector(
                onTap: () => showPolicyDialog(context, isPrivacy: false),
                child: Text(
                  'Terms of Use',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const Text('.', style: TextStyle(fontSize: 13.5)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: canContinue ? 1.0 : 0.45,
          child: SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: canContinue ? widget.store.acceptConsent : null,
              style: FilledButton.styleFrom(
                backgroundColor: PhasisColors.berry.withValues(alpha: 0.82),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.72),
                    width: 1.2,
                  ),
                ),
              ),
              child: const Text(
                'I Agree & Continue',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: TextButton(
            onPressed: () => setState(() => _step = 3),
            style: TextButton.styleFrom(
              foregroundColor: PhasisColors.lightMuted,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Decline',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeclined() {
    return Column(
      key: const ValueKey('declined'),
      children: [
        const Icon(Icons.spa_outlined, size: 52, color: PhasisColors.berry),
        const SizedBox(height: 12),
        const Text(
          'No problem at all.',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(
          'Phasis will not store any records without your consent. You can review the consent step whenever you are ready.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => setState(() => _step = 2),
          style: FilledButton.styleFrom(
            backgroundColor: PhasisColors.berry,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
          ),
          child: const Text('Review Consent'),
        ),
      ],
    );
  }
}

class _ConsentOptionRow extends StatelessWidget {
  final bool checked;
  final VoidCallback onTap;
  final Widget child;

  const _ConsentOptionRow({
    required this.checked,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: checked
              ? PhasisColors.berry.withValues(alpha: 0.09)
              : Colors.white.withValues(alpha: 0.45),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: checked ? PhasisColors.berry : Colors.transparent,
                border: Border.all(
                  color: checked
                      ? PhasisColors.berry
                      : PhasisColors.berry.withValues(alpha: 0.4),
                  width: 1.8,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _AnimatedWelcomeSequence extends StatefulWidget {
  final VoidCallback onComplete;
  const _AnimatedWelcomeSequence({super.key, required this.onComplete});

  @override
  State<_AnimatedWelcomeSequence> createState() =>
      _AnimatedWelcomeSequenceState();
}

class _AnimatedWelcomeSequenceState extends State<_AnimatedWelcomeSequence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFlyY;
  late final Animation<double> _contentFade;
  late final Animation<double> _contentSlideY;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    _logoFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 1.55, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.32, 0.78, curve: Curves.easeInOutCubic),
      ),
    );
    _logoFlyY = Tween<double>(begin: 120.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.32, 0.78, curve: Curves.easeInOutCubic),
      ),
    );
    _contentFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.58, 1.0, curve: Curves.easeOutCubic),
    );
    _contentSlideY = Tween<double>(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.58, 1.0, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Column(
          children: [
            const SizedBox(height: 6),
            // Logo enters big in the center, then smoothly flies up
            Transform.translate(
              offset: Offset(0, _logoFlyY.value),
              child: Transform.scale(
                scale: _logoScale.value,
                child: Opacity(
                  opacity: _logoFade.value,
                  child: Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.94),
                      border: Border.all(
                        color: PhasisColors.blush.withValues(alpha: 0.65),
                        width: 2.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: PhasisColors.orange.withValues(alpha: 0.34),
                          blurRadius: 34,
                          spreadRadius: 4,
                          offset: const Offset(0, 12),
                        ),
                        BoxShadow(
                          color: PhasisColors.blushDeep.withValues(alpha: 0.24),
                          blurRadius: 24,
                          spreadRadius: 2,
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
                ),
              ),
            ),
            // Title, tagline & press-and-hold orb glide in after logo flies up
            Transform.translate(
              offset: Offset(0, _contentSlideY.value),
              child: Opacity(
                opacity: _contentFade.value,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      'Phasis',
                      style: TextStyle(
                        fontFamily: PhasisTheme.displayFont,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Your cycle. Your space.',
                      style: TextStyle(
                        fontFamily: PhasisTheme.bodyFont,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: PhasisColors.lightMuted,
                      ),
                    ),
                    const SizedBox(height: 36),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton.icon(
                        onPressed: widget.onComplete,
                        style: FilledButton.styleFrom(
                          backgroundColor: PhasisColors.berry,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                        label: const Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FeaturesShowcase extends StatefulWidget {
  final VoidCallback onContinue;
  final VoidCallback onBack;
  const _FeaturesShowcase({
    super.key,
    required this.onContinue,
    required this.onBack,
  });

  @override
  State<_FeaturesShowcase> createState() => _FeaturesShowcaseState();
}

class _FeaturesShowcaseState extends State<_FeaturesShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  static const _features = [
    (
      Icons.donut_large_rounded,
      'Cycle Ring & Hormone Waves',
      'Watch your flow, fertile window, and hormone rhythm smoothly.',
      Color(0xFFE96B96),
    ),
    (
      Icons.accessibility_new_rounded,
      '3D Body Pain Tracker',
      'Rotate the 3D model and tap exact areas where you feel discomfort.',
      Color(0xFFFF9B73),
    ),
    (
      Icons.water_drop_rounded,
      'Water & Calm Reminders',
      'Gentle status-bar nudges and hydration tracking with medical tips.',
      Color(0xFF4CA8DA),
    ),
    (
      Icons.lock_outline_rounded,
      'Private by Design',
      'No account, no cloud uploads — everything stays safely on your device.',
      Color(0xFFA94D78),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'STEP 2 OF 3',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Designed around you.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: PhasisTheme.displayFont,
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Everything you need to understand your cycle in one calm space.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: PhasisColors.lightMuted,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < _features.length; i++)
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, child) {
              final start = (i * 0.14).clamp(0.0, 0.7);
              final end = (start + 0.48).clamp(0.0, 1.0);
              final t = CurvedAnimation(
                parent: _ctrl,
                curve: Interval(start, end, curve: Curves.easeOutCubic),
              ).value;
              return Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 20),
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.white.withValues(alpha: 0.56),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 1.1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _features[i].$4.withValues(alpha: 0.16),
                      ),
                      child: Icon(
                        _features[i].$1,
                        size: 20,
                        color: _features[i].$4,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _features[i].$2,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: PhasisColors.lightInk,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _features[i].$3,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.38,
                              color: PhasisColors.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: widget.onContinue,
            style: FilledButton.styleFrom(
              backgroundColor: PhasisColors.berry,
              foregroundColor: Colors.white,
            ),
            child: const Text('Continue'),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 42,
          child: TextButton(
            onPressed: widget.onBack,
            child: const Text('Back'),
          ),
        ),
      ],
    );
  }
}

class _PressHoldOrbButton extends StatefulWidget {
  final VoidCallback onComplete;
  const _PressHoldOrbButton({required this.onComplete});

  @override
  State<_PressHoldOrbButton> createState() => _PressHoldOrbButtonState();
}

class _PressHoldOrbButtonState extends State<_PressHoldOrbButton>
    with TickerProviderStateMixin {
  late final AnimationController _holdCtrl;
  late final AnimationController _spinCtrl;
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    _holdCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      });
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _holdCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  void _startHold() {
    setState(() => _holding = true);
    _holdCtrl.forward();
  }

  void _cancelHold() {
    setState(() => _holding = false);
    if (_holdCtrl.status != AnimationStatus.completed) {
      _holdCtrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _startHold(),
      onTapUp: (_) => _cancelHold(),
      onTapCancel: _cancelHold,
      child: AnimatedBuilder(
        animation: _holdCtrl,
        builder: (context, _) {
          final p = _holdCtrl.value;
          final haloScale = 1.0 + (p * 0.42);
          final coreScale = _holding ? 0.94 + (p * 0.14) : 1.0;

          return SizedBox(
            width: 94,
            height: 94,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Continuously rotating outer radial dashes
                RotationTransition(
                  turns: _spinCtrl,
                  child: SizedBox(
                    width: 90,
                    height: 90,
                    child: CustomPaint(
                      painter: _RadialTicksPainter(
                        color: PhasisColors.berry.withValues(alpha: 0.28),
                      ),
                    ),
                  ),
                ),
                // Expanding soft glass ripple
                Transform.scale(
                  scale: haloScale,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PhasisColors.berry
                          .withValues(alpha: 0.06 + (p * 0.12)),
                    ),
                  ),
                ),
                // Progress ring
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    value: p,
                    strokeWidth: 2.6,
                    backgroundColor: Colors.white.withValues(alpha: 0.65),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      PhasisColors.berry,
                    ),
                  ),
                ),
                // Main clean liquid-glass circular button
                Transform.scale(
                  scale: coreScale,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.68),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.92),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: PhasisColors.berry
                              .withValues(alpha: 0.14 + (p * 0.16)),
                          blurRadius: 16 + (p * 8),
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.nightlight_round,
                        color: PhasisColors.berry,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  final int step;
  const _ProgressDots({required this.step});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final active = i <= step;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == step ? 26 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            color: active
                ? PhasisColors.berry
                : PhasisColors.berry.withValues(alpha: 0.2),
          ),
        );
      }),
    );
  }
}

class _WelcomeOrb extends StatefulWidget {
  const _WelcomeOrb();

  @override
  State<_WelcomeOrb> createState() => _WelcomeOrbState();
}

class _WelcomeOrbState extends State<_WelcomeOrb>
    with TickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      height: 156,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Slowly rotating radial tick ring
          RotationTransition(
            turns: _spinCtrl,
            child: SizedBox(
              width: 156,
              height: 156,
              child: CustomPaint(
                painter: _RadialTicksPainter(
                  color: PhasisColors.berry.withValues(alpha: 0.32),
                ),
              ),
            ),
          ),
          // Breathing frosted glow + Phasis logo
          ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.9),
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: PhasisColors.orange.withValues(alpha: 0.28),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: PhasisColors.blush.withValues(alpha: 0.32),
                    blurRadius: 20,
                    spreadRadius: -2,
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
          ),
        ],
      ),
    );
  }
}

class _RadialTicksPainter extends CustomPainter {
  final Color color;
  _RadialTicksPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final center = Offset(size.width / 2, size.height / 2);
    final inner = size.width * 0.40;
    final outer = size.width * 0.49;
    const count = 36;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi;
      final p1 = Offset(
        center.dx + math.cos(angle) * inner,
        center.dy + math.sin(angle) * inner,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * outer,
        center.dy + math.sin(angle) * outer,
      );
      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadialTicksPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PillLabel extends StatelessWidget {
  final String text;
  const _PillLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: PhasisColors.berry.withValues(alpha: 0.12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _PrivacyTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _PrivacyTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    const muted = PhasisColors.lightMuted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: PhasisColors.blush.withValues(alpha: 0.35),
            ),
            child: Icon(icon, size: 20, color: PhasisColors.berry),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(body, style: TextStyle(fontSize: 12.5, color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void showPolicyDialog(BuildContext context, {required bool isPrivacy}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 28,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: PhasisColors.berry.withValues(alpha: 0.12),
                      ),
                      child: Icon(
                        isPrivacy
                            ? Icons.privacy_tip_outlined
                            : Icons.description_outlined,
                        color: PhasisColors.berry,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isPrivacy ? 'Privacy Policy' : 'Terms of Use',
                        style: const TextStyle(
                          fontFamily: PhasisTheme.displayFont,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: PhasisColors.berry.withValues(alpha: 0.12),
                ),
                const SizedBox(height: 16),
                if (isPrivacy) ...[
                  const _PolicySection(
                    title: 'No account, no Phasis server',
                    body:
                        'Phasis works without sign-up, login, email, phone number, or cloud health-data storage.',
                  ),
                  const _PolicySection(
                    title: 'Stored on your device',
                    body:
                        'Period dates, flow, mood, symptoms, water intake, and notes are kept locally on this device.',
                  ),
                  const _PolicySection(
                    title: 'Full user control',
                    body:
                        'You can export your records as JSON or permanently delete everything from Settings at any time.',
                  ),
                  const _PolicySection(
                    title: 'Important note',
                    body:
                        'Enable App Lock if others can access your unlocked device. Exported files leave Phasis control once shared.',
                  ),
                ] else ...[
                  const _PolicySection(
                    title: 'Personal tracking utility',
                    body:
                        'Phasis is a simple personal cycle tracker for general adult use. It is not a medical device.',
                  ),
                  const _PolicySection(
                    title: 'Estimates, not guarantees',
                    body:
                        'Upcoming period dates are conservative estimates based on your recorded history and are not medical, fertility, or contraception advice.',
                  ),
                  const _PolicySection(
                    title: 'Your responsibility',
                    body:
                        'Please safeguard any data files you choose to export outside the app.',
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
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
    ),
  );
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;
  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: PhasisColors.lightInk,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: PhasisColors.lightMuted,
            ),
          ),
        ],
      ),
    );
  }
}
