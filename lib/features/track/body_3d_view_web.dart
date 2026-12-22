import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

/// Interactive 3D Three.js body model embedded via iframe on Flutter Web.
class Body3DView extends StatefulWidget {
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
  State<Body3DView> createState() => _Body3DViewState();
}

class _Body3DViewState extends State<Body3DView> {
  static int _counter = 0;
  late final String _viewType;
  late final web.HTMLIFrameElement _iframe;
  late final JSFunction _msgHandler;

  @override
  void initState() {
    super.initState();
    _counter++;
    _viewType = 'phasis-body-3d-$_counter';
    _iframe = web.HTMLIFrameElement()
      ..src = 'body_3d.html'
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.background = 'transparent';

    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _iframe,
    );

    _msgHandler = ((web.Event e) {
      final me = e as web.MessageEvent;
      final data = me.data;
      if (data != null && data.isA<JSObject>()) {
        final dartMap = data.dartify();
        if (dartMap is Map &&
            dartMap['type'] == 'phasis_toggle_pain' &&
            dartMap['id'] is String) {
          widget.onToggle(dartMap['id'] as String);
        } else if (dartMap is Map &&
            dartMap['type'] == 'phasis_facing' &&
            dartMap['side'] is String) {
          widget.onFacingChanged?.call(dartMap['side'] == 'back');
        }
      }
    }).toJS;
    web.window.addEventListener('message', _msgHandler);

    _iframe.addEventListener(
      'load',
      ((web.Event _) => _pushSelection()).toJS,
    );
  }

  @override
  void didUpdateWidget(covariant Body3DView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pushSelection();
  }

  void _pushSelection() {
    final ids = widget.selected.where((id) => id.startsWith('pain_')).toList();
    final msg = {
      'type': 'phasis_set_selected',
      'ids': ids,
    }.jsify();
    _iframe.contentWindow?.postMessage(msg, '*'.toJS);
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _msgHandler);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 360,
      child: HtmlElementView(viewType: _viewType),
    );
  }
}
