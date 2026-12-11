import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

class ShenShaLetterViewport extends StatefulWidget {
  const ShenShaLetterViewport({
    super.key,
    required this.asset,
    required this.onBack,
  });

  final String asset;
  final VoidCallback onBack;

  @override
  State<ShenShaLetterViewport> createState() => _ShenShaLetterViewportState();
}

class _ShenShaLetterViewportState extends State<ShenShaLetterViewport> {
  web.HTMLIFrameElement? _frame;
  late final JSFunction _receiveBack = ((web.MessageEvent event) {
    final sender = _frame?.contentWindow;
    if (sender != null &&
        event.source == sender &&
        event.data == 'jovian-shensha-back'.toJS) {
      widget.onBack();
    }
  }).toJS;

  @override
  void initState() {
    super.initState();
    web.window.addEventListener('message', _receiveBack);
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _receiveBack);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appearance = Theme.of(context).brightness.name;
    final assetUrl = Uri.parse(ui_web.assetManager.getAssetUrl(widget.asset));
    return HtmlElementView.fromTagName(
      key: ValueKey(appearance),
      tagName: 'iframe',
      onElementCreated: (element) {
        final frame = element as web.HTMLIFrameElement;
        _frame = frame;
        frame
          ..title = '神煞卡牌'
          ..referrerPolicy = 'no-referrer'
          ..setAttribute('sandbox', 'allow-scripts');
        frame.style
          ..width = '100%'
          ..height = '100%'
          ..border = '0'
          ..display = 'block'
          ..backgroundColor = 'transparent'
          ..setProperty('color-scheme', appearance);
        frame.src = assetUrl
            .replace(
              queryParameters: {
                ...assetUrl.queryParameters,
                'appearance': appearance,
              },
            )
            .toString();
      },
    );
  }
}
