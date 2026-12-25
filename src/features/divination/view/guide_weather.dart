import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jovian_destiny/jovian_destiny.dart' show BirthPlace;
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../bootstrap/destiny.dart' show loadBirthPlaces;
import '../../../ui/interface_language.dart';
import '../../destiny/view/birth_place_picker.dart';
import '../requests/guide_forecast.dart';
import 'guide_weather_painter.dart';
import 'guide_glass_lab.dart';
import 'reading_reference.dart'
    if (dart.library.js_interop) 'reading_reference_web.dart';

typedef GuideWeather = ({GuideSky sky, GuideForecast? live, bool preview});

/// The field can sample the sky at its own position without capturing text,
/// buttons or any other foreground content.
class GuideSkySource extends InheritedWidget {
  const GuideSkySource({required this.sky, required super.child, super.key});

  final GuideWeatherPainter sky;

  @override
  bool updateShouldNotify(GuideSkySource oldWidget) =>
      sky.shouldRepaint(oldWidget.sky);
}

// A local phone preview may request a specific sky on first paint.
_Scene? _localScene(Uri uri) {
  if (!kIsWeb ||
      !const {'localhost', '127.0.0.1', '::1'}.contains(uri.host) ||
      !uri.queryParameters.containsKey('preview')) {
    return null;
  }
  final sky = GuideSky.values.asNameMap()[uri.queryParameters['sky']];
  if (sky == null) return null;
  return (
    sky: sky,
    period: sky == GuideSky.moon ? GuidePeriod.night : GuidePeriod.day,
  );
}

class GuideWeatherStage extends StatefulWidget {
  const GuideWeatherStage({
    super.key,
    required this.active,
    required this.ambientMotion,
    required this.builder,
    this.glassLab,
    this.compactButton = false,
    this.fetch = fetchGuideForecast,
  });

  final bool active, ambientMotion, compactButton;
  final LiquidGlassLabState? glassLab;
  final Widget Function(BuildContext, GuideWeather, Widget) builder;
  final Future<GuideForecast> Function(BirthPlace) fetch;

  @override
  State<GuideWeatherStage> createState() => _GuideWeatherStageState();
}

class _GuideWeatherStageState extends State<GuideWeatherStage>
    with SingleTickerProviderStateMixin {
  static const _store = FlutterSecureStorage();
  static const _cityKey = 'jovian.guide.weather.city';
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(hours: 1),
  );
  late final AppLifecycleListener _lifecycle;
  Timer? _timer, _previewTimer;
  DateTime? _due;
  BirthPlace _city = defaultWeatherCity;
  GuideForecast? _forecast;
  _Scene? _preview = _localScene(Uri.base);
  bool _followLive = false;
  bool _choosing = false;
  _Scene get _scene =>
      _preview ??
      (
        sky: _forecast?.sky ?? GuideSky.sun,
        period: _forecast?.period ?? GuidePeriod.day,
      );
  int _request = 0;
  bool _fetching = false, _offline = false, _restored = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _sync());
    _restore();
  }

  Future<void> _restore() async {
    try {
      final id = await _store.read(key: _cityKey);
      if (id != null && id != defaultWeatherCity.id) {
        final places = await loadBirthPlaces();
        if (!mounted || _request != 0) return;
        _city = places.firstWhere((p) => p.id == id);
      }
    } catch (_) {
      // Device storage may be unavailable in a private browsing session.
    }
    if (!mounted) return;
    _restored = true;
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant GuideWeatherStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) {
      _previewTimer?.cancel();
      _preview = null;
    }
    _sync();
  }

  void _sync() {
    final visible =
        widget.active &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) != false || _choosing) &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    final media = MediaQuery.of(context);
    final animate =
        visible &&
        widget.ambientMotion &&
        !media.disableAnimations &&
        !media.accessibleNavigation &&
        media.viewInsets.bottom == 0;
    if (animate && !_clock.isAnimating) _clock.repeat();
    if (!animate) _clock.stop();
    _timer?.cancel();
    if (!_followLive || !visible || !_restored || _fetching) return;
    final wait = _due?.difference(DateTime.now()) ?? Duration.zero;
    if (wait <= Duration.zero) {
      _refresh();
    } else {
      _timer = Timer(wait, _refresh);
    }
  }

  Future<void> _refresh() async {
    final request = ++_request;
    _fetching = true;
    GuideForecast? result;
    try {
      result = await widget.fetch(_city);
    } catch (_) {
      // The question composer remains usable without a network connection.
    }
    if (!mounted || request != _request) return;
    final now = DateTime.now();
    setState(() {
      _forecast = result;
      _offline = result == null;
      _fetching = false;
      _due = result?.nextRefresh(now) ?? now.add(const Duration(minutes: 3));
    });
    _sync();
  }

  Future<void> _changeCity() async {
    try {
      final places = await loadBirthPlaces();
      if (!mounted) return;
      final city = await pickBirthPlace(context, places, _city, title: '选择城市');
      if (!mounted || city == null) return;
      _previewTimer?.cancel();
      setState(() {
        _city = city;
        _followLive = true;
        _preview = null;
        _forecast = null;
        _offline = false;
        _restored = true;
        _request++;
        _fetching = false;
        _due = null;
      });
      _sync();
      try {
        await _store.write(key: _cityKey, value: city.id);
      } catch (_) {
        // The selection still applies for the current session.
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: UiText('城市列表暂不可用')));
      }
    }
  }

  Future<void> _choose() async {
    FocusScope.of(context).unfocus();
    final lab = widget.glassLab;
    _previewTimer?.cancel();
    _choosing = true;
    final action = await showGlassSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 480),

      builder: (context) => StatefulBuilder(
        builder: (context, refreshSheet) {
          void tune(bool value) {
            lab!.setOpen(value);
            refreshSheet(() {});
          }

          if (lab != null && lab.open) {
            return SafeArea(
              top: false,
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * .55,
                child: Column(
                  children: [
                    Row(
                      spacing: popupButtonGap,
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: () => tune(false),
                            icon: const Icon(Icons.chevron_left_rounded),
                            label: const UiText('天气与时段'),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          tooltip: context.uiLabel('完成'),
                          icon: const Icon(Icons.check_rounded),
                        ),
                      ],
                    ),
                    Expanded(child: lab.panel()),
                  ],
                ),
              ),
            );
          }
          return _WeatherSheet(
            onTune: lab == null ? null : () => tune(true),
            status: _status(context),
            scene: _scene,
            followLive: _followLive,
            preview: _preview != null,
            onPreview: (scene) {
              if (!mounted) return;
              setState(() => _preview = scene);
              if (widget.compactButton) {
                refreshSheet(() {});
              } else {
                Navigator.pop(context);
              }
            },
          );
        },
      ),
    );
    if (!mounted) return;
    if (lab != null && lab.mounted && lab.open) lab.setOpen(false);
    _choosing = false;
    if (action == 'live') {
      setState(() {
        _followLive = true;
        _preview = null;
        if (_offline) {
          _offline = false;
          _due = null;
        }
      });
    }
    if (_preview != null) {
      _previewTimer = Timer(const Duration(minutes: 5), () {
        setState(() => _preview = null);
      });
    }
    _sync();
    if (action == 'city') await _changeCity();
  }

  String _status(BuildContext context) {
    if (!_followLive) return context.uiLabel('默认晴天 · 白天');
    final live = _forecast;
    final status = live == null
        ? context.uiLabel(_offline ? '天气暂不可用' : '天气更新中')
        : '${context.uiLabel(live.label)}  ${live.temperature}°';
    return '${_city.city}  $status';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _previewTimer?.cancel();
    _lifecycle.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (:sky, :period) = _scene;
    final label = _preview == null
        ? _status(context)
        : '${context.uiLabel(sky.nameLabel)} · ${context.uiLabel("预览")}';
    final button = widget.compactButton
        ? Tooltip(
            message: context.uiLabel('天气与时段'),
            child: TextButton.icon(
              key: const ValueKey('guide-sky-switch'),
              onPressed: _choose,
              style: TextButton.styleFrom(
                minimumSize: const Size(42, 34),
                padding: const EdgeInsets.symmetric(horizontal: 9),
                foregroundColor: const Color(0xff30283e),
                backgroundColor: const Color(0xbaffffff),
                shape: const StadiumBorder(),
              ),
              icon: Icon(sky.icon, size: 17),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: UiText(
                  _preview == null ? '天气' : period.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          )
        : TextButton(
            key: const ValueKey('guide-weather-button'),
            onPressed: _choose,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              foregroundColor: dark
                  ? const Color(0xffe8f1ff)
                  : const Color(0xff30475d),
              backgroundColor: dark
                  ? const Color(0x35263552)
                  : const Color(0xacffffff),
              side: BorderSide(
                color: Colors.white.withValues(alpha: dark ? .16 : .47),
              ),
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(sky.icon, size: 19),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.expand_more_rounded, size: 18),
              ],
            ),
          );
    final painter = GuideWeatherPainter(
      sky,
      dark: dark,
      period: period,
      showGrid: widget.glassLab?.showGrid ?? false,
      clock: _clock,
      lightningEnabled: _clock.isAnimating,
      windy: _preview == null && (_forecast?.windy ?? false),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: RepaintBoundary(
            child: AnimatedSwitcher(
              duration:
                  MediaQuery.disableAnimationsOf(context) ||
                      !widget.ambientMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              child: KeyedSubtree(
                key: ValueKey((sky, period)),
                child: CustomPaint(
                  key: ValueKey(sky),
                  painter: painter,
                  willChange: _clock.isAnimating,
                ),
              ),
            ),
          ),
        ),
        GuideSkySource(
          sky: painter,
          child: Builder(
            builder: (context) => widget.builder(context, (
              sky: sky,
              live: _preview == null ? _forecast : null,
              preview: _preview != null,
            ), button),
          ),
        ),
      ],
    );
  }
}

extension on GuideSky {
  IconData get icon => switch (this) {
    GuideSky.sun => Icons.wb_sunny_outlined,
    GuideSky.overcast => Icons.cloud_rounded,
    GuideSky.rain => Icons.water_drop_outlined,
    GuideSky.storm => Icons.thunderstorm_outlined,
    GuideSky.snow => Icons.ac_unit_rounded,
    GuideSky.clouds => Icons.cloud_outlined,
    GuideSky.moon => Icons.nightlight_outlined,
  };
  String get nameLabel => switch (this) {
    GuideSky.sun => '阳光',
    GuideSky.overcast => '阴天',
    GuideSky.rain => '雨天',
    GuideSky.storm => '雷暴',
    GuideSky.snow => '雪天',
    GuideSky.clouds => '多云',
    GuideSky.moon => '晴天',
  };
}

typedef _Scene = ({GuideSky sky, GuidePeriod period});

extension on GuidePeriod {
  String get label => switch (this) {
    GuidePeriod.sunrise => '日出',
    GuidePeriod.day => '白天',
    GuidePeriod.dusk => '黄昏',
    GuidePeriod.afterglow => '晚霞',
    GuidePeriod.night => '夜晚',
  };
}

class _WeatherSheet extends StatelessWidget {
  const _WeatherSheet({
    required this.onTune,
    required this.scene,
    required this.followLive,
    required this.preview,
    required this.status,
    required this.onPreview,
  });

  final _Scene scene;
  final bool followLive, preview;
  final String status;
  final ValueChanged<_Scene> onPreview;
  final VoidCallback? onTune;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final accent = theme.colorScheme.primary;
    Widget choice({
      required bool active,
      required VoidCallback onTap,
      required Widget child,
      required String label,
    }) {
      const corners = BorderRadius.all(Radius.circular(14));
      return Semantics(
        selected: active,
        button: true,
        label: context.uiLabel(label),
        child: Material(
          color: active
              ? accent.withValues(alpha: .12)
              : ink.withValues(alpha: .045),
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: BorderSide(
              color: active ? accent : Colors.transparent,
              width: 1.6,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          borderOnForeground: true,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(child: child),
          ),
        ),
      );
    }

    Widget options(List<Widget> choices) => LayoutBuilder(
      builder: (context, box) {
        final minWidth = MediaQuery.textScalerOf(context).scale(28) + 12;
        final count = choices.length;
        final columns =
            count * minWidth + (count - 1) * popupButtonGap <= box.maxWidth
            ? count
            : (count / 2).ceil();
        final width = (box.maxWidth - (columns - 1) * popupButtonGap) / columns;
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: popupButtonGap,
          runSpacing: popupButtonGap,
          children: [
            for (final item in choices) SizedBox(width: width, child: item),
          ],
        );
      },
    );

    Widget weather(GuideSky sky) {
      final current = sky.at(scene.period);
      final painter = GuideWeatherPainter(
        current,
        period: scene.period,
        dark: false,
        lightningEnabled: false,
      );
      final label = sky == GuideSky.sun && scene.period != GuidePeriod.day
          ? '晴天'
          : sky.nameLabel;
      return choice(
        active: current == scene.sky,
        label: label,
        onTap: () => onPreview((sky: current, period: scene.period)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 40,
              width: double.infinity,
              child: CustomPaint(
                painter: painter,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Icon(
                    current.icon,
                    size: 21,
                    color: painter.usesLightInk
                        ? Colors.white
                        : const Color(0xff30314c),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 28,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: UiText(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget time(GuidePeriod period) {
      final active = period == scene.period;
      return choice(
        active: active,
        label: period.label,
        onTap: () => onPreview((sky: scene.sky.at(period), period: period)),
        child: SizedBox(
          height: 44,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: UiText(
              period.label,
              style: TextStyle(
                fontSize: 14,
                color: active ? accent : ink,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: ink.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: popupButtonGap),
            LayoutBuilder(
              builder: (context, bounds) {
                final stack =
                    bounds.maxWidth <
                    145 + MediaQuery.textScalerOf(context).scale(144);
                final city = TextButton.icon(
                  onPressed: () => Navigator.pop(context, 'city'),
                  icon: const Icon(Icons.place_outlined, size: 16),
                  label: const UiText('切换城市'),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: popupButtonGap,
                  children: [
                    Row(
                      spacing: popupButtonGap,
                      children: [
                        Expanded(
                          child: PopupHeading(
                            Icons.wb_sunny_rounded,
                            UiText(
                              '天气与时段',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            tone: PopupTone.gold,
                          ),
                        ),
                        if (!stack) city,
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          tooltip: context.uiLabel('完成'),
                          icon: const Icon(Icons.check_rounded, size: 22),
                        ),
                      ],
                    ),
                    if (stack) city,
                  ],
                );
              },
            ),
            const SizedBox(height: popupButtonGap),
            options([
              for (final sky in const [
                GuideSky.sun,
                GuideSky.clouds,
                GuideSky.overcast,
                GuideSky.rain,
                GuideSky.storm,
                GuideSky.snow,
                GuideSky.moon,
              ])
                weather(sky),
            ]),
            const SizedBox(height: 10),
            options([for (final period in GuidePeriod.values) time(period)]),
            const SizedBox(height: popupButtonGap),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: popupButtonGap,
                runSpacing: popupButtonGap,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, 'live'),
                    icon: Icon(
                      !followLive || preview
                          ? Icons.radio_button_unchecked_rounded
                          : Icons.radio_button_checked_rounded,
                      size: 17,
                    ),
                    label: const UiText('跟随实时天气'),
                  ),
                  if (onTune != null)
                    TextButton(
                      onPressed: onTune,
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.tune_rounded, size: 17),
                            SizedBox(width: 6),
                            UiText('调玻璃'),
                          ],
                        ),
                      ),
                    )
                  else
                    Text(
                      status,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            const SizedBox(height: popupButtonGap),
            Row(
              children: [
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    preview
                        ? context.uiLabel(
                            followLive ? '收起后 5 分钟恢复实时天气' : '收起后 5 分钟恢复晴天白天',
                          )
                        : onTune == null
                        ? ''
                        : status,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ink.withValues(alpha: .65),
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.transparent,
                  ),
                  onPressed: () async {
                    final opened = await openReadingReference(
                      Uri.https('open-meteo.com', '/'),
                    );
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: UiText('暂时无法打开参考链接。')),
                      );
                    }
                  },
                  child: Text(
                    'Open-Meteo',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ink.withValues(alpha: .65),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
