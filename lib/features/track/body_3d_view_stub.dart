import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Renders the interactive 3D Three.js body model natively on iOS & Android
/// using WebViewWidget loading the bundled assets/body_3d.html.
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
  late final WebViewController _ctrl;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'PhasisBridge',
        onMessageReceived: (msg) {
          try {
            final data = jsonDecode(msg.message) as Map<String, dynamic>;
            if (data['type'] == 'phasis_toggle_pain' && data['id'] is String) {
              widget.onToggle(data['id'] as String);
            } else if (data['type'] == 'phasis_facing' &&
                data['side'] is String) {
              widget.onFacingChanged?.call(data['side'] == 'back');
            }
          } catch (_) {}
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            _ready = true;
            _injectBridge();
            _pushSelection();
          },
        ),
      )
      ..loadFlutterAsset('assets/body_3d.html');
  }

  void _injectBridge() {
    _ctrl.runJavaScript('''
      window.addEventListener('message', function(e) {
        if (window.PhasisBridge && e.data) {
          try { window.PhasisBridge.postMessage(JSON.stringify(e.data)); } catch (_) {}
        }
      });
      var _origPost = window.parent ? window.parent.postMessage.bind(window.parent) : null;
      window.parent = {
        postMessage: function(msg) {
          if (window.PhasisBridge) {
            try { window.PhasisBridge.postMessage(JSON.stringify(msg)); } catch (_) {}
          } else if (_origPost) {
            _origPost(msg, '*');
          }
        }
      };
    ''');
  }

  @override
  void didUpdateWidget(covariant Body3DView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready) _pushSelection();
  }

  void _pushSelection() {
    final ids = widget.selected.where((id) => id.startsWith('pain_')).toList();
    final jsonIds = jsonEncode(ids);
    _ctrl.runJavaScript(
      "window.postMessage({type:'phasis_set_selected',ids:$jsonIds},'*');",
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 360,
      child: WebViewWidget(controller: _ctrl),
    );
  }
}
