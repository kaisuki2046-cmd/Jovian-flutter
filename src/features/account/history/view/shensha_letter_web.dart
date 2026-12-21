import 'dart:convert';
import 'dart:js_interop';
import 'package:flutter/services.dart' show rootBundle;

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

  // A sandboxed iframe has an opaque origin. Inline the bundled PNGs so
  // COEP cannot block the card faces when Flutter Web runs in isolation.
  Future<void> _loadCards(
    web.HTMLIFrameElement frame,
    String appearance,
  ) async {
    final html = await rootBundle.loadString(widget.asset);
    final directory = widget.asset.substring(
      0,
      widget.asset.lastIndexOf('/') + 1,
    );
    final pattern = RegExp(r'assets/card-[a-z]+-framed\.png');
    final paths = pattern.allMatches(html).map((match) => match[0]!).toSet();
    final images = await Future.wait(
      paths.map((path) async {
        final data = await rootBundle.load(directory + path);
        return MapEntry(
          path,
          'data:image/png;base64,' +
              base64Encode(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              ),
        );
      }),
    );
    if (!mounted || _frame != frame) return;
    final sources = Map.fromEntries(images);
    final content = html.replaceAllMapped(pattern, (m) => sources[m[0]]!);
    frame.setAttribute(
      'srcdoc',
      content.replaceFirst(
        '<html ',
        '<html data-appearance="' + appearance + '" ',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appearance = Theme.of(context).brightness.name;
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
        _loadCards(frame, appearance);
      },
    );
  }
}
