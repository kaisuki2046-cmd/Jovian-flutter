import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import '../src/features/account/history/view/shensha_letter_native.dart';

void main() {
  testWidgets('the native letter view forwards touch from pointer down', (
    tester,
  ) async {
    final platform = _LetterPlatform();
    WebViewPlatform.instance = platform;
    const asset =
        'src/features/account/history/assets/assistant-letter/index.html';
    await tester.pumpWidget(
      MaterialApp(
        home: ShenShaLetterViewport(asset: asset, onBack: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(platform.controller.loadedAsset, asset);
    expect(
      platform.widgetParams.gestureRecognizers.map((factory) => factory.type),
      [EagerGestureRecognizer],
    );
  });
}

class _LetterPlatform extends WebViewPlatform {
  late _LetterController controller;
  late PlatformWebViewWidgetCreationParams widgetParams;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => controller = _LetterController(params);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => _LetterNavigation(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    widgetParams = params;
    return _LetterWidget(params);
  }
}

class _LetterController extends PlatformWebViewController {
  _LetterController(super.params) : super.implementation();

  String? loadedAsset;

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate delegate,
  ) async {}

  @override
  Future<void> loadFlutterAsset(String key) async => loadedAsset = key;
}

class _LetterNavigation extends PlatformNavigationDelegate {
  _LetterNavigation(super.params) : super.implementation();

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback callback,
  ) async {}

  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback callback) async {}

  @override
  Future<void> setOnPageFinished(PageEventCallback callback) async {}
}

class _LetterWidget extends PlatformWebViewWidget {
  _LetterWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
