import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

class ShenShaLetterViewport extends StatelessWidget {
  const ShenShaLetterViewport({super.key, required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    final appearance = Theme.of(context).brightness.name;
    final assetUrl = Uri.parse(ui_web.assetManager.getAssetUrl(asset));
    return HtmlElementView.fromTagName(
      key: ValueKey(appearance),
      tagName: 'iframe',
      onElementCreated: (element) {
        final frame = element as web.HTMLIFrameElement;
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
