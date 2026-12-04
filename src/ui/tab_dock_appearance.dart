import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

class TabDockAppearance {
  const TabDockAppearance({this.opacity = 7, this.color});

  final int opacity;
  final Color? color;

  Color fillFor(Brightness brightness) {
    final tint =
        color ??
        (brightness == Brightness.dark
            ? const Color(0xff686868)
            : const Color(0xffb0b0b0));
    return tint.withValues(alpha: opacity / 100);
  }
}

class TabDockAppearanceController extends ValueNotifier<TabDockAppearance> {
  TabDockAppearanceController({this.storage})
    : super(const TabDockAppearance());

  static const _key = 'jovian.ui.tab-dock.v1';
  final FlutterSecureStorage? storage;
  Future<void> _writes = Future<void>.value();
  bool _changed = false;
  bool _disposed = false;

  Future<void> restore() async {
    try {
      final saved = await storage?.read(key: _key);
      if (_changed || _disposed || saved == null) return;
      if (jsonDecode(saved)
          case {'opacity': final int opacity, 'rgb': final rgb}
          when opacity >= 0 &&
              opacity <= 100 &&
              (rgb == null || rgb is int && rgb >= 0 && rgb <= 0xffffff)) {
        value = TabDockAppearance(
          opacity: opacity,
          color: rgb is int ? Color(0xff000000 | rgb) : null,
        );
      }
    } catch (_) {
      // A missing or invalid preference keeps the default appearance.
    }
  }

  void preview(TabDockAppearance style) {
    _changed = true;
    value = style;
  }

  void save() {
    final deviceStorage = storage;
    if (deviceStorage == null) return;
    final style = value;
    final encoded = jsonEncode({
      'opacity': style.opacity,
      'rgb': style.color == null ? null : style.color!.toARGB32() & 0xffffff,
    });
    _writes = _writes.then((_) async {
      try {
        await deviceStorage.write(key: _key, value: encoded);
      } catch (_) {
        // The chosen style is still applied for this session.
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class TabDockAppearanceScope
    extends InheritedNotifier<TabDockAppearanceController> {
  const TabDockAppearanceScope({
    super.key,
    required TabDockAppearanceController controller,
    required super.child,
  }) : super(notifier: controller);

  static TabDockAppearanceController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<TabDockAppearanceScope>()
      ?.notifier;
}
