import 'dart:convert';
import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../../src/app/main.dart';
import '../../src/ui/theme.dart';

void main() => runApp(const _EditorPreview());

class _EditorPreview extends StatefulWidget {
  const _EditorPreview();

  @override
  State<_EditorPreview> createState() => _EditorPreviewState();
}

class _EditorPreviewState extends State<_EditorPreview> {
  late final JSFunction _messageListener;
  Map<String, dynamic> _styles = const {};

  @override
  void initState() {
    super.initState();
    _messageListener = _updateStyles.toJS;
    web.window.addEventListener('message', _messageListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        web.window.parent?.postMessage(
          'jovian-editor-ready'.toJS,
          web.window.location.origin.toJS,
        );
      }
    });
  }

  void _updateStyles(web.MessageEvent event) {
    if (event.origin != web.window.location.origin ||
        event.source != web.window.parent ||
        !(event.data?.isA<JSString>() ?? false)) {
      return;
    }
    try {
      final message = jsonDecode((event.data as JSString).toDart);
      if (message is Map<String, dynamic> &&
          message['type'] == 'jovian-editor-styles' &&
          message['styles'] is Map<String, dynamic>) {
        setState(() => _styles = message['styles'] as Map<String, dynamic>);
      }
    } on FormatException {
      // Ignore messages sent by other preview tools.
    }
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _messageListener);
    super.dispose();
  }

  Color? _color(String name) {
    final value = _styles[name];
    if (value is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
      return null;
    }
    return Color(0xff000000 | int.parse(value.substring(1), radix: 16));
  }

  double? _number(String name, double minimum, double maximum) {
    final value = _styles[name];
    return value is num ? value.clamp(minimum, maximum).toDouble() : null;
  }

  ThemeData _theme(Brightness brightness) {
    final base = jovianTheme(brightness);
    final accent = _color('accent');
    final background = _color('background');
    final radius = _number('radius', 0, 36);
    final onAccent = accent == null
        ? null
        : accent.computeLuminance() > .179
        ? Colors.black
        : Colors.white;
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: accent,
        secondary: accent,
        onPrimary: onAccent,
        onSecondary: onAccent,
        surface: background,
        surfaceContainerLowest: background,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: base.appBarTheme.copyWith(backgroundColor: background),
      cardTheme: base.cardTheme.copyWith(
        shape: radius == null
            ? null
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius),
                side: BorderSide(color: base.dividerColor),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => JovianApp(
    themeBuilder: _theme,
    previewThemeMode: switch (_styles['mode']) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    },
    previewTextScaler: TextScaler.linear(_number('textScale', .85, 1.4) ?? 1),
  );
}
