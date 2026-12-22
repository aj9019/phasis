import 'package:flutter/material.dart';

/// Fallback placeholder on native platforms; returns null so the caller shows 2D.
class Body3DView extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final ValueChanged<bool>? onFacingChanged;
  final Widget fallback;

  const Body3DView({
    super.key,
    required this.selected,
    required this.onToggle,
    this.onFacingChanged,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) => fallback;
}
