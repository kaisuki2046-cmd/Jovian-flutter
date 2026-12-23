import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jovian_destiny/jovian_destiny.dart' show BirthPlace;
import 'package:material_ui/material_ui.dart';

import '../../../bootstrap/destiny.dart' show loadBirthPlaces;
import '../../../ui/interface_language.dart';
import '../../destiny/view/birth_place_picker.dart';
import '../requests/guide_forecast.dart';
import 'guide_weather_painter.dart';
import 'reading_reference.dart'
    if (dart.library.js_interop) 'reading_reference_web.dart';

typedef GuideWeather = ({GuideSky sky, GuideForecast? live, bool preview});

// Only a local phone simulator with an explicit sky gets a weather picker.
// Keep normal web sessions and native builds on the live forecast.
final GuideSky? guidePreviewSky = _localSky(Uri.base);

GuideSky? _localSky(Uri uri) {
  if (!kIsWeb ||
      !const {'localhost', '127.0.0.1', '::1'}.contains(uri.host) ||
      !uri.queryParameters.containsKey('preview')) {
    return null;
  }
  return GuideSky.values.asNameMap()[uri.queryParameters['sky']];
}

class GuideWeatherStage extends StatefulWidget {
  const GuideWeatherStage({
    super.key,
    required this.active,
    required this.ambientMotion,
    required this.builder,
    this.fetch = fetchGuideForecast,
  });

  final bool active, ambientMotion;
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
  GuideSky? _preview = guidePreviewSky;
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
        ModalRoute.isCurrentOf(context) != false &&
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
    if (!visible || !_restored || _fetching) return;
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
    final choice = await showModalBottomSheet<({bool city, GuideSky? sky})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 480),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => _WeatherSheet(
        city: _city.city,
        status: _status(context),
        preview: _preview,
      ),
    );
    if (!mounted || choice == null) return;
    if (choice.city) return _changeCity();
    _previewTimer?.cancel();
    if (choice.sky != null) {
      _previewTimer = Timer(const Duration(minutes: 5), () {
        setState(() => _preview = null);
      });
    }
    setState(() {
      _preview = choice.sky;
      if (_preview == null && _offline) {
        _offline = false;
        _due = null;
      }
    });
    _sync();
  }

  String _status(BuildContext context) {
    final live = _forecast;
    return live == null
        ? context.uiLabel(_offline ? '天气暂不可用' : '天气更新中')
        : '${context.uiLabel(live.label)}  ${live.temperature}°';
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
    final sky = _preview ?? _forecast?.sky ?? GuideSky.clouds;
    final label = _preview == null
        ? '${_city.city}  ${_status(context)}'
        : '${context.uiLabel(sky.nameLabel)} · ${context.uiLabel("预览")}';
    final button = TextButton(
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
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.expand_more_rounded, size: 18),
        ],
      ),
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
              child: CustomPaint(
                key: ValueKey(sky),
                painter: GuideWeatherPainter(
                  sky,
                  dark: dark,
                  clock: _clock,
                  lightningEnabled: _clock.isAnimating,
                  windy: _preview == null && (_forecast?.windy ?? false),
                ),
                willChange: _clock.isAnimating,
              ),
            ),
          ),
        ),
        widget.builder(context, (
          sky: sky,
          live: _preview == null ? _forecast : null,
          preview: _preview != null,
        ), button),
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
    GuideSky.moon => '晴夜',
  };
}

class _WeatherSheet extends StatelessWidget {
  const _WeatherSheet({
    required this.city,
    required this.status,
    required this.preview,
  });
  final String city, status;
  final GuideSky? preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    void select({bool city = false, GuideSky? sky}) =>
        Navigator.pop(context, (city: city, sky: sky));
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: UiText('天气背景', style: theme.textTheme.titleLarge),
                ),
                TextButton.icon(
                  onPressed: () => select(city: true),
                  icon: const Icon(Icons.place_outlined, size: 18),
                  label: const UiText('切换城市'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              tileColor: ink.withValues(alpha: .05),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const UiText('跟随实时天气'),
              subtitle: Text(
                '$city · $status',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: preview == null
                  ? const Icon(Icons.radio_button_checked_rounded)
                  : const Icon(Icons.radio_button_unchecked_rounded),
              onTap: select,
            ),
            const SizedBox(height: 22),
            UiText('预览动效', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final sky in const [
                  GuideSky.sun,
                  GuideSky.clouds,
                  GuideSky.overcast,
                  GuideSky.rain,
                  GuideSky.storm,
                  GuideSky.snow,
                  GuideSky.moon,
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Semantics(
                        button: true,
                        selected: sky == preview,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => select(sky: sky),
                          child: DecoratedBox(
                            position: DecorationPosition.foreground,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: sky == preview
                                  ? Border.all(
                                      color: theme.colorScheme.primary,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: CustomPaint(
                                painter: GuideWeatherPainter(sky, dark: false),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 18,
                                  ),
                                  child: Column(
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Icon(
                                          sky.icon,
                                          color: sky.deepSky
                                              ? Colors.white
                                              : const Color(0xff324c64),
                                          size: 25,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: UiText(
                                          sky.nameLabel,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xff22354d),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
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
                style: TextButton.styleFrom(
                  backgroundColor: Colors.transparent,
                ),
                child: UiText(
                  '天气数据由 Open-Meteo 提供',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ink.withValues(alpha: .62),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
