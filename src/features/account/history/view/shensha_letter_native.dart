import 'dart:async';

import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../ui/interface_language.dart';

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
  WebViewController? _controller;
  Brightness _brightness = Brightness.light;
  bool _pageLoaded = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance == null) {
      _failed = true;
      return;
    }
    unawaited(_openLetter());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Theme.of(context).brightness;
    if (_brightness == next) return;
    _brightness = next;
    if (_controller case final view? when _pageLoaded) {
      unawaited(_applyAppearance(view));
    }
  }

  Future<void> _openLetter() async {
    try {
      final view = WebViewController();
      await view.setBackgroundColor(Colors.transparent);
      await view.setJavaScriptMode(JavaScriptMode.unrestricted);
      await view.addJavaScriptChannel(
        'ShenShaNavigation',
        onMessageReceived: (message) {
          if (mounted && message.message == 'back') widget.onBack();
        },
      );
      await view.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (!request.isMainFrame) return NavigationDecision.navigate;
            final uri = Uri.tryParse(request.url);
            return uri?.scheme == 'file' &&
                    uri!.path.endsWith('/${widget.asset}')
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) _showError();
          },
          onPageFinished: (_) {
            if (!mounted) return;
            _pageLoaded = true;
            unawaited(_applyAppearance(view));
          },
        ),
      );
      if (!mounted) return;
      setState(() => _controller = view);
      await view.loadFlutterAsset(widget.asset);
    } catch (_) {
      _showError();
    }
  }

  Future<void> _applyAppearance(WebViewController view) async {
    try {
      await view.runJavaScript(
        "document.documentElement.dataset.appearance = '${_brightness.name}';",
      );
    } catch (_) {
      _showError();
    }
  }

  void _showError() {
    if (mounted) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const Center(child: UiText('暂时无法打开神煞卡牌。'));
    final controller = _controller;
    if (controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return WebViewWidget(
      controller: controller,
      gestureRecognizers: {
        // Forward pointer-down immediately so the card can claim the drag
        // before a parent navigator or tab pager recognizes it.
        Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
      },
    );
  }
}
