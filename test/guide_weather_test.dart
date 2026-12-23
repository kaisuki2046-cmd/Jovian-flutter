import 'dart:ui' as ui;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/requests/guide_forecast.dart';
import '../src/features/divination/view/guide_assistant_speech.dart';
import '../src/features/divination/view/guide_composer_glass.dart';
import '../src/features/divination/view/guide_glass_lab.dart';
import '../src/features/divination/view/guide_landing.dart';
import '../src/features/divination/view/guide_weather.dart';
import '../src/features/divination/view/guide_weather_painter.dart';
import '../src/features/divination/view/jelly_assistant.dart';
import '../src/features/divination/view/reading_journal.dart' show JournalPaper;
import '../src/features/divination/view/ritual/local_tarot.dart';

GuideForecast _sample(int code, {double wind = 3, int day = 1}) =>
    GuideForecast.fromJson({
      'utc_offset_seconds': 28800,
      'current': {
        'weather_code': code,
        'wind_speed_10m': wind,
        'temperature_2m': 8.2,
        'is_day': day,
      },
    });

void main() {
  test('automatic frost is limited to the six bright sky combinations', () {
    for (final period in GuidePeriod.values) {
      for (final sky in GuideSky.values.where((s) => s != GuideSky.moon)) {
        final painter = GuideWeatherPainter(sky, period: period, dark: false);
        expect(
          painter.frostComposer,
          const {
            (GuideSky.sun, GuidePeriod.sunrise),
            (GuideSky.sun, GuidePeriod.day),
            (GuideSky.sun, GuidePeriod.dusk),
            (GuideSky.clouds, GuidePeriod.sunrise),
            (GuideSky.clouds, GuidePeriod.day),
            (GuideSky.clouds, GuidePeriod.dusk),
          }.contains((sky, period)),
          reason: '$sky at $period',
        );
      }
    }
    expect(GlassDial.values.map((d) => compactGuideGlass[d]), [
      6,
      25,
      2.72,
      .04,
      4.3,
      1.18,
      .40,
      1.73,
      -140,
      1.50,
      100,
    ]);
  });

  test('clear sky follows local sunrise, sunset and afterglow', () {
    for (final (time, period) in const [
      ('05:29', GuidePeriod.night),
      ('05:30', GuidePeriod.sunrise),
      ('06:45', GuidePeriod.day),
      ('17:05', GuidePeriod.dusk),
      ('18:00', GuidePeriod.afterglow),
      ('18:45', GuidePeriod.night),
    ]) {
      final forecast = GuideForecast.fromJson({
        'utc_offset_seconds': 28800,
        'current': {
          'time': '2026-12-23T$time',
          'weather_code': 0,
          'temperature_2m': 18,
          'wind_speed_10m': 4,
        },
        'daily': {
          'sunrise': ['2026-12-23T06:00'],
          'sunset': ['2026-12-23T18:00'],
        },
      });
      expect(forecast.period, period);
      expect(
        forecast.sky,
        period == GuidePeriod.night ? GuideSky.moon : GuideSky.sun,
      );
    }
  });

  test('wind moves the clouds without changing the forecast', () {
    expect(_sample(0).sky, GuideSky.sun);
    expect(_sample(1, day: 0).sky, GuideSky.moon);
    expect(_sample(3).sky, GuideSky.overcast);
    expect(_sample(2, wind: 26).sky, GuideSky.clouds);
    expect(_sample(2, wind: 26).windy, isTrue);
    expect(_sample(0, wind: 26).sky, GuideSky.sun);
    expect(_sample(3, wind: 30).sky, GuideSky.overcast);
    for (final code in [51, 57, 61, 65, 67, 80, 82]) {
      expect(_sample(code, wind: 31).sky, GuideSky.rain);
    }
    for (final code in [95, 96, 97, 99]) {
      final forecast = _sample(code, wind: 31, day: 0);
      expect(forecast.sky, GuideSky.storm);
      expect(forecast.label, '雷暴');
    }
    for (final code in [71, 73, 75, 77, 85, 86]) {
      expect(_sample(code, wind: 28).sky, GuideSky.snow);
    }
  });

  test('refresh at midnight in the city even across a year boundary', () {
    final forecast = _sample(51);
    expect(
      forecast.nextRefresh(DateTime.utc(2026, 12, 31, 15, 55)),
      DateTime.utc(2026, 12, 31, 16),
    );
    expect(
      forecast.nextRefresh(DateTime.utc(2026, 12, 31, 16)),
      DateTime.utc(2026, 12, 31, 16, 15),
    );
  });

  final button = find.byKey(const ValueKey('guide-weather-button'));
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> followLive(WidgetTester tester, Finder switchButton) async {
    await tester.tap(switchButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('跟随实时天气'));
    await tester.pumpAndSettle();
  }

  testWidgets('sunny daytime is the default until live weather is selected', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    var requests = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GuideWeatherStage(
            active: true,
            compactButton: true,
            ambientMotion: false,
            builder: (_, weather, button) => Center(child: button),
            fetch: (_) async {
              requests++;
              return _sample(0, day: 0);
            },
          ),
        ),
      ),
    );
    GuideWeatherPainter sky() =>
        tester.widget<GuideSkySource>(find.byType(GuideSkySource)).sky;
    final toggle = find.byKey(const ValueKey('guide-sky-switch'));
    await tester.pumpAndSettle();
    expect(sky().sky, GuideSky.sun);
    expect(sky().period, GuidePeriod.day);
    expect(sky().frostComposer, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);
    await tester.tap(find.text('夜晚'));
    await tester.pumpAndSettle();
    expect(find.text('收起后 5 分钟恢复晴天白天'), findsOneWidget);
    await tester.tap(find.byTooltip('完成'));
    await tester.pumpAndSettle();
    expect(sky().sky, GuideSky.moon);
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(sky().sky, GuideSky.sun);
    expect(sky().period, GuidePeriod.day);
    expect(requests, 0);
    await followLive(tester, toggle);
    expect(requests, 1);
    expect(sky().sky, GuideSky.moon);
    expect(sky().period, GuidePeriod.night);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  if (glassLabEnabled) {
    testWidgets(
      'glass controls live inside the weather sheet on a small phone',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        addTearDown(tester.view.reset);
        final controller = TextEditingController(text: '保留草稿');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: GuideLanding(
                controller: controller,
                ambientMotion: false,
                historyButton: const Icon(Icons.menu),
                backButton: const BackButton(),
                details: const [Text('每日六爻')],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final weather = find.byKey(const ValueKey('guide-sky-switch'));
        expect(weather.hitTestable(), findsOneWidget);
        expect(find.text('每日六爻'), findsOneWidget);
        expect(find.text('调玻璃'), findsNothing);
        await tester.tap(weather);
        await tester.pumpAndSettle();
        await tester.tap(find.text('黄昏'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('调玻璃'));
        await tester.pumpAndSettle();
        expect(find.text('液态玻璃'), findsOneWidget);
        expect(find.byType(Slider), findsNWidgets(11));
        expect(find.text('6 px'), findsOneWidget);
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();
        expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
        expect(
          tester
              .widget<GuideSkySource>(find.byType(GuideSkySource))
              .sky
              .showGrid,
          isTrue,
        );
        await tester.tap(find.text('天气与时段'));
        await tester.pumpAndSettle();
        expect(find.text('天气与时段'), findsOneWidget);
        expect(find.text('液态玻璃'), findsNothing);
        await tester.tap(find.byTooltip('完成'));
        await tester.pumpAndSettle();
        expect(find.text('每日六爻'), findsOneWidget);
        expect(find.text('调玻璃'), findsNothing);
        expect(
          tester
              .widget<GuideSkySource>(find.byType(GuideSkySource))
              .sky
              .showGrid,
          isFalse,
        );
        expect(
          tester.widget<GuideSkySource>(find.byType(GuideSkySource)).sky.period,
          GuidePeriod.dusk,
        );
        expect(controller.text, '保留草稿');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'daily tarot keeps static paper through shuffle and cut during a storm',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      var requests = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GuideWeatherStage(
              active: true,
              ambientMotion: true,
              fetch: (_) async {
                requests++;
                return _sample(95, wind: 29);
              },
              builder: (_, sky, button) => Stack(
                children: [
                  Align(alignment: Alignment.topCenter, child: button),
                  const Align(
                    alignment: Alignment(-.35, -.3),
                    child: LocalTarotEntry(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('跟随实时天气'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      GuideWeatherPainter sky(Key key) =>
          tester.widget<CustomPaint>(find.byKey(key)).painter!
              as GuideWeatherPainter;
      final phase = sky(const ValueKey(GuideSky.storm)).clock!.value;
      expect(phase, greaterThan(0));
      await tester.tap(find.byKey(const ValueKey('try-tarot')));
      await tester.pump();
      final table = find.byKey(const ValueKey('guide-ritual-dialog'));
      final route = ModalRoute.of(tester.element(table))!;
      expect(route.barrierDismissible, isFalse);
      expect(route.barrierColor?.a, greaterThan(0));
      final panel = find.byKey(const ValueKey('guide-ritual-surface'));
      final frame = tester.getRect(panel);
      expect(frame, const Rect.fromLTWH(12, 8, 296, 552));
      final paper = find.byKey(const ValueKey('tarot-parchment'));
      final paperElement = tester.element(paper);
      BoxDecoration texture() =>
          tester.widget<DecoratedBox>(paper).decoration as BoxDecoration;
      final initial = texture();
      expect(initial.image?.image, JournalPaper.tarotPaper);
      expect(initial.image?.colorFilter, isNotNull);
      expect(
        find.descendant(
          of: table,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint && widget.painter is GuideWeatherPainter,
          ),
        ),
        findsNothing,
      );
      await tester.pump(const Duration(milliseconds: 210));
      final heading = find
          .ancestor(of: find.text('洗牌'), matching: find.byType(FadeTransition))
          .first;
      expect(tester.widget<FadeTransition>(heading).opacity.value, 0);
      await tester.pump(const Duration(milliseconds: 480));
      expect(tester.widget<FadeTransition>(heading).opacity.value, 1);
      expect(find.text('塔罗问事 · 三张牌阵'), findsNothing);
      expect(find.byKey(const ValueKey('tarot-next')), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(texture(), initial);
      expect(find.text('知道了'), findsOneWidget);
      await tester.tap(find.text('知道了'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('tarot-next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
      expect(find.text('切牌'), findsOneWidget);
      expect(tester.getRect(panel), frame);
      expect(tester.element(paper), same(paperElement));
      expect(texture(), initial);
      expect(requests, 1);
      await tester.tap(find.byTooltip('暂停仪式'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('继续抽牌'), findsOneWidget);
      expect(paper, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  const width = 195, height = 422;
  Future<List<int>> render(
    GuideSky sky,
    double seconds, {
    bool lightning = true,
  }) async {
    final recorder = ui.PictureRecorder();
    final painter = GuideWeatherPainter(
      sky,
      dark: false,
      clock: AlwaysStoppedAnimation(seconds / 3600),
      lightningEnabled: lightning,
    );
    painter.paint(Canvas(recorder), const Size(195, 422));
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    try {
      final bytes = (await image.toByteData())!;
      return [
        for (int i = 0; i < bytes.lengthInBytes; i += 4)
          (bytes.getUint8(i) + bytes.getUint8(i + 1) + bytes.getUint8(i + 2)) ~/
              3,
      ];
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  testWidgets('diffuse daylight, moving clouds and breeze, misty snow', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final sunny = await render(GuideSky.sun, 0);
      final drifting = await render(GuideSky.sun, 1.5);
      final clouds = await render(GuideSky.clouds, 0);
      final moved = await render(GuideSky.clouds, 3);
      final gray = await render(GuideSky.overcast, 0);
      final breeze = await render(GuideSky.overcast, 3);
      final snow = await render(GuideSky.snow, 0);
      // Translucent clouds change many pixels a little. The finer wind
      // strokes move fewer pixels but have higher local contrast.
      int movingPixels(List<int> a, List<int> b, int threshold) {
        var changed = 0;
        for (var i = width * 105; i < width * 290; i++) {
          if ((a[i] - b[i]).abs() > threshold) changed++;
        }
        return changed;
      }

      expect(movingPixels(sunny, drifting, 8), greaterThan(1400));
      expect(movingPixels(clouds, moved, 4), greaterThan(600));
      expect(movingPixels(gray, breeze, 24), greaterThan(60));
      // The upper sky has no bright solar disc or large dark firs.
      expect(sunny.take(width * 95).where((v) => v > 247).length, lessThan(50));
      expect(
        snow.sublist(width * 185, width * 270).where((v) => v < 200).length,
        lessThan(50),
      );
      double mean(List<int> pixels) =>
          pixels.reduce((a, b) => a + b) / pixels.length;
      expect(mean(gray), lessThan(mean(sunny) - 25));
      expect(mean(snow.sublist(width * 333)), greaterThan(235));
    });
  });

  testWidgets(
    'lightning is brief and lights the whole sky just once per strike',
    (tester) async {
      await tester.runAsync(() async {
        // Sample one complete window. Comparing the same instant with lightning
        // disabled cancels out the movement of both rain and clouds.
        final lit = <int>[];
        var brightest = 0;
        var belowClouds = 0;
        var boltContrast = 0;
        for (var tick = 0; tick < 50; tick++) {
          final t = tick / 10;
          final frame = await render(GuideSky.storm, t);
          final base = await render(GuideSky.storm, t, lightning: false);
          int change(int from, int to) {
            var total = 0;
            for (var i = width * from; i < width * to; i++) {
              total += frame[i] - base[i];
            }
            return total ~/ (width * (to - from));
          }

          final sky = change(10, 106);
          if (sky > 0) lit.add(tick);
          if (sky > brightest) {
            brightest = sky;
            belowClouds = change(240, 315);
            for (var i = 0; i < width * 150; i++) {
              final difference = frame[i] - base[i];
              if (difference > boltContrast) boltContrast = difference;
            }
          }
        }
        expect(lit.length, inInclusiveRange(2, 4));
        expect(lit.last - lit.first, lit.length - 1);
        expect(brightest, greaterThan(35));
        expect(belowClouds, greaterThan(8));
        expect(boltContrast, greaterThan(105));
      });
    },
  );

  testWidgets('heavy rainfall continues between lightning strikes', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final storm = await render(GuideSky.storm, 0);
      final rain = await render(GuideSky.rain, 0);
      // Count bright drop edges away from the lightning and the ground.
      int edges(List<int> frame) {
        var count = 0;
        for (var i = width * 202; i < width * 304; i++) {
          if (i % width != 0 && (frame[i] - frame[i - 1]).abs() > 14) count++;
        }
        return count;
      }

      expect(edges(storm), greaterThan(edges(rain) * 1.5));
    });
  });

  testWidgets(
    'updates automatically, stops on a hidden tab, retries after failure',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      var requests = 0;
      Widget page(bool active) => MaterialApp(
        home: Scaffold(
          body: GuideWeatherStage(
            active: active,
            ambientMotion: false,
            builder: (context, sky, button) => Center(child: button),
            fetch: (place) async {
              expect(place.id, defaultWeatherCity.id);
              requests++;
              if (requests == 2) throw const FormatException('unavailable');
              return _sample(requests == 1 ? 51 : 73);
            },
          ),
        ),
      );
      await tester.pumpWidget(page(true));
      await tester.pumpAndSettle();
      await followLive(tester, button);
      expect(find.text('上海  小雨  8°'), findsOneWidget);
      await tester.pump(const Duration(minutes: 15));
      await tester.pumpAndSettle();
      expect(find.textContaining('天气暂不可用'), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text('跟随实时天气'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(GuideSky.snow)), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text('阳光'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(GuideSky.sun)), findsOneWidget);
      await tester.pump(const Duration(minutes: 5));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(GuideSky.snow)), findsOneWidget);
      await tester.pumpWidget(page(false));
      await tester.pump(const Duration(hours: 2));
      expect(requests, 3);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'weather updates keep the compact switch, glass field and assistant on a small phone',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final controller = TextEditingController(text: '已经写好的问题');
      addTearDown(controller.dispose);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      var code = 2;
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: GuideLanding(
                  controller: controller,
                  ambientMotion: false,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await followLive(
            tester,
            find.byKey(const ValueKey('guide-sky-switch')),
          );
        },
        () => MockClient(
          (_) async => http.Response(
            '{"utc_offset_seconds":28800,"current":{"weather_code":$code,'
            '"wind_speed_10m":3,"temperature_2m":20,"is_day":1}}',
            200,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (nextCode, sky, precipitation) in const [
        (51, GuideSky.rain, JellyPrecipitation.rain),
        (95, GuideSky.storm, JellyPrecipitation.storm),
        (73, GuideSky.snow, JellyPrecipitation.snow),
        (3, GuideSky.overcast, null),
        (0, GuideSky.sun, null),
      ]) {
        code = nextCode;
        // Let the assistant's four-second idle bubble finish at the minute mark.
        await tester.pump(const Duration(minutes: 15, seconds: 5));
        await tester.pumpAndSettle();
        expect(button, findsNothing);
        expect(
          find.byKey(const ValueKey('guide-sky-switch')).hitTestable(),
          findsOneWidget,
        );
        expect(find.byType(GuideComposerGlass), findsOneWidget);
        expect(
          find.byKey(const ValueKey('guide-wardrobe')).hitTestable(),
          findsOneWidget,
        );
        expect(find.byKey(ValueKey(sky)), findsOneWidget);
        expect(controller.text, '已经写好的问题');
        final jelly = find.byType(JellyAssistant);
        expect(
          tester.widget<JellyAssistant>(jelly).sunlit,
          sky == GuideSky.sun,
        );
        expect(
          tester.widget<JellyAssistant>(jelly).precipitation,
          precipitation,
        );
        expect(jelly.hitTestable(), findsOneWidget);
        if (sky == GuideSky.rain) {
          expect(find.text('滴答滴答，出门记得带伞呀！'), findsOneWidget);
          expect(find.byKey(const ValueKey('jelly-face-love')), findsOneWidget);
          await tester.tap(jelly);
          await tester.pumpAndSettle();
          expect(find.text('快看！我的眼睛会发光！'), findsOneWidget);
          expect(find.textContaining('带伞'), findsNothing);
        } else {
          expect(
            find.textContaining(switch (sky) {
              GuideSky.storm => '打雷啦',
              GuideSky.snow => '下雪啦',
              GuideSky.overcast => '天阴了',
              GuideSky.sun => '阳光正好',
              _ => throw StateError('Unexpected weather'),
            }),
            findsOneWidget,
          );
        }
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byKey(const ValueKey('guide-sky-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('夜晚'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(GuideSky.moon)), findsOneWidget);
      await tester.tap(find.text('雪天'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('完成'));
      await tester.pumpAndSettle();
      final sky = tester
          .widget<GuideSkySource>(find.byType(GuideSkySource))
          .sky;
      expect(sky.period, GuidePeriod.night);
      expect(sky.sky, GuideSky.snow);
      expect(controller.text, '已经写好的问题');
      await tester.enterText(find.byType(EditableText), '夜间也能继续编辑');
      await tester.pumpAndSettle();
      expect(controller.text, '夜间也能继续编辑');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('live weather speaks once and never interrupts a tap', (
    tester,
  ) async {
    Future<void> weather(GuideForecast? forecast) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: GuideAssistantSpeech(
                  ambientMotion: false,
                  enabled: true,
                  insets: EdgeInsets.zero,
                  weather: (
                    sky: forecast?.sky ?? GuideSky.clouds,
                    live: forecast,
                    preview: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final bubble = find.byKey(const ValueKey('guide-assistant-speech-bubble'));
    await weather(null);
    expect(bubble, findsNothing);
    await weather(_sample(3));
    expect(find.text('天冷啦，记得多加件衣服！'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await weather(_sample(3));
    expect(bubble, findsNothing);
    await weather(_sample(63));
    expect(find.text('天冷又下雨，穿暖点，记得带伞！'), findsOneWidget);
    await weather(const GuideForecast(GuideSky.sun, '晴', 32, Duration.zero));
    expect(find.textContaining('记得多喝水'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(JellyAssistant));
      await tester.pump(const Duration(milliseconds: 130));
    }
    final idleReply = tester.binding.clock.fromNowBy(
      const Duration(minutes: 1),
    );
    await weather(_sample(95));
    expect(find.text('别戳我啦！'), findsOneWidget);
    expect(find.byKey(const ValueKey('jelly-face-angry')), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.textContaining('打雷啦'), findsOneWidget);
    expect(find.byKey(const ValueKey('jelly-face-surprise')), findsOneWidget);
    // Weather arrived during this minute. The countdown still starts at the tap.
    await tester.pump(idleReply.difference(tester.binding.clock.now()));
    await tester.pumpAndSettle();
    expect(find.text('嘿嘿，又见到你啦！'), findsOneWidget);
    expect(find.byKey(const ValueKey('jelly-face-laugh')), findsOneWidget);
  });

  testWidgets('reduced motion and an open keyboard pause the sky', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    Widget page({bool reduce = false, double bottom = 0}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          disableAnimations: reduce,
          viewInsets: EdgeInsets.only(bottom: bottom),
        ),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: GuideWeatherStage(
            active: true,
            ambientMotion: true,
            fetch: (_) async => _sample(95),
            builder: (_, sky, button) => Center(child: button),
          ),
        ),
      ),
    );
    await tester.pumpWidget(page(reduce: true));
    await tester.pumpAndSettle();
    await followLive(tester, button);
    await tester.pumpWidget(page());
    await tester.pump(const Duration(seconds: 1));
    GuideWeatherPainter painter() =>
        tester
                .widget<CustomPaint>(find.byKey(const ValueKey(GuideSky.storm)))
                .painter!
            as GuideWeatherPainter;
    expect(painter().lightningEnabled, isTrue);
    final clock = painter().clock!;
    final initial = clock.value;
    await tester.pump(const Duration(milliseconds: 250));
    expect(clock.value, greaterThan(initial));
    await tester.pumpWidget(page(reduce: true));
    expect(painter().lightningEnabled, isFalse);
    final paused = clock.value;
    await tester.pump(const Duration(seconds: 1));
    expect(clock.value, paused);
    await tester.pumpWidget(page(bottom: 200));
    expect(painter().lightningEnabled, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(clock.value, paused);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
