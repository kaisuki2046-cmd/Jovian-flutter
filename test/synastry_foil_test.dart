import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/synastry/model/synastry_relationship.dart';
import '../src/features/synastry/view/synastry_circuit.dart';
import '../src/features/synastry/view/synastry_connection_paint.dart';
import '../src/features/synastry/view/synastry_dial_shape.dart';
import '../src/features/synastry/view/synastry_light.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('one reflected band crosses the foil without doubling back', () async {
    const width = 180, height = 320;
    final (ink, glow) = synastryConnectionColors(
      ThemeData.light(),
      SynastryRelationship.collaboration,
    );
    Future<Uint8List> frame(double phase) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
      paintSynastryLight(
        canvas,
        const Rect.fromLTWH(0, 0, 180, 320),
        ink,
        glow,
        time: phase,
        selected: true,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(width, height);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      picture.dispose();
      return Uint8List.sublistView(bytes!);
    }

    // Measure the brightest part of the reflection relative to the fixed
    // grain. A reverse sweep or another moving light shifts this centroid.
    final base = await frame(0);
    var last = -20.0;
    for (final phase in [.33, .41, .50, .58, .66]) {
      final pixels = await frame(phase);
      var moment = 0, total = 0;
      for (var x = 0; x < width; x++) {
        final i = (width * (height ~/ 2) + x) * 4;
        final gain = pixels[i] - base[i];
        if (gain <= 20) continue;
        total += gain;
        moment += gain * x;
      }
      expect(total, greaterThan(0));
      final center = moment / total;
      expect(center, greaterThan(last + 12));
      last = center;
    }
    expect(await frame(1), orderedEquals(base));
  });

  test('background fades to the rim without a white band', () async {
    for (final dark in [false, true]) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawColor(dark ? Colors.black : Colors.white, BlendMode.src);
      SynastryRadiance(
        const AlwaysStoppedAnimation(0.0),
        const Color(0xffb86b31),
        synastryFamilyGlow,
        dark,
      ).paint(canvas, const Size.square(240));
      final picture = recorder.endRecording();
      final image = await picture.toImage(240, 240);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      // Sample the outer half on a horizontal radius, away from the star rays.
      final pixels = Uint8List.sublistView(data!);
      int blue(int x) => pixels[(120 * 240 + x) * 4 + 2];
      expect(blue(213), closeTo((blue(188) + blue(238)) / 2, 1.5));
      for (var x = 188; x < 239; x++) {
        final change = blue(x + 1) - blue(x);
        expect(dark ? -change : change, greaterThanOrEqualTo(-1));
      }
      image.dispose();
      picture.dispose();
    }
  });

  test('the two contours carry each star beat outwards and stay in bounds', () {
    for (final relationship in SynastryRelationship.values) {
      final shape = SynastryDialShape.forRelationship(relationship);
      SynastryRimWave at(double seconds) => SynastryRimWave(
        shape,
        synastryFamilyGlow,
        AlwaysStoppedAnimation(seconds / 18),
      );
      final base = at(0);
      final star = at(.12);
      final inner = at(.3075);
      final outer = at(.405);
      expect(star.innerScale, greaterThan(base.innerScale));
      expect(inner.innerScale, greaterThan(outer.innerScale));
      expect(outer.outerScale, greaterThan(inner.outerScale));
      expect(outer.outerScale - base.outerScale, greaterThan(.05));
      expect(at(1.905).outerScale, lessThan(outer.outerScale));
      expect(at(18).outerScale, closeTo(base.outerScale, .00001));
      for (var i = 0; i <= 300; i++) {
        final rim = at(i / 100);
        expect(rim.outerScale - rim.innerScale, greaterThan(.02));
      }

      for (final size in [const Size.square(152), const Size.square(276)]) {
        final canvas = TestRecordingCanvas();
        outer.paint(canvas, size);
        final paths = canvas.invocations
            .where((entry) => entry.invocation.memberName == #drawPath)
            .map((entry) => entry.invocation.positionalArguments.first as Path)
            .toList();
        expect(paths, hasLength(2));
        final bounds = paths.first.getBounds();
        final clip = SynastryGlassClip(shape, outer).getClip(size);
        expect(clip.getBounds(), bounds);
        expect(bounds.width, greaterThan(paths.last.getBounds().width));
        expect(
          (Offset.zero & size).contains(bounds.inflate(.525).topLeft),
          isTrue,
        );
        expect(
          (Offset.zero & size).contains(bounds.inflate(.525).bottomRight),
          isTrue,
        );
      }
    }
  });

  test('the light layer only draws rays over a still tint', () {
    for (final phase in [0.0, .08, .22, .65]) {
      final canvas = TestRecordingCanvas();
      SynastryRadiance(
        AlwaysStoppedAnimation(phase),
        const Color(0xff2e805a),
        synastryFriendshipGlow,
        false,
      ).paint(canvas, const Size.square(240));
      final calls = canvas.invocations.map((c) => c.invocation);
      expect(calls.where((c) => c.memberName == #drawPaint), hasLength(1));
      expect(calls.where((c) => c.memberName == #drawCircle), isEmpty);
      // All streaks and flecks are small closed facets. No expanding contours.
      final contours = calls
          .where((c) => c.memberName == #drawPath)
          .expand(
            (c) => (c.positionalArguments.first as Path).computeMetrics(),
          );
      expect(contours, isNotEmpty);
      expect(contours.map((c) => c.length), everyElement(lessThan(300)));
    }
  });

  test(
    'a single border follows the exact strong and weak beats of the star',
    () {
      const ink = Color(0xffbe225f);
      double starWidth(double seconds) {
        final canvas = TestRecordingCanvas();
        SynastryCompassNeedle(
          false,
          ink,
          synastryRomanceGlow,
          AlwaysStoppedAnimation(seconds / 18),
          true,
        ).paint(canvas, const Size.square(144));
        final star =
            canvas.invocations
                    .lastWhere((c) => c.invocation.memberName == #drawPath)
                    .invocation
                    .positionalArguments
                    .first
                as Path;
        return star.getBounds().width;
      }

      double borderRadius(double seconds, {bool selected = true}) {
        final canvas = TestRecordingCanvas();
        const size = Size.square(72 + SynastryCompassBorder.margin * 2);
        SynastryCompassBorder(
          ink,
          synastryRomanceGlow,
          AlwaysStoppedAnimation(seconds / 18),
          selected,
        ).paint(canvas, size);
        final circles = canvas.invocations
            .where((c) => c.invocation.memberName == #drawCircle)
            .map((c) => c.invocation.positionalArguments)
            .toList();
        expect(circles, hasLength(selected ? 2 : 1));
        final args = circles.last;
        if (selected) {
          final inner = circles.first;
          final reflection = inner.last as Paint;
          expect(inner.first, args.first);
          expect(
            (args[1] as double) - (inner[1] as double),
            closeTo(2.3, .001),
          );
          expect(reflection.color.withValues(alpha: 1), Colors.white);
          expect(reflection.color.a, lessThan(1));
          expect(reflection.maskFilter, isNotNull);
        }
        expect(args.first, size.center(Offset.zero));
        final stroke = args.last as Paint;
        expect(stroke.style, PaintingStyle.stroke);
        expect(stroke.strokeWidth, closeTo(selected ? 2.5 : 1.9, .001));
        expect(
          (args[1] as double) + stroke.strokeWidth / 2,
          lessThan(size.width / 2),
        );
        return args[1] as double;
      }

      expect(starWidth(0), greaterThan(40));
      expect(starWidth(.12), greaterThan(starWidth(0) * 1.2));
      expect(starWidth(.12), greaterThan(starWidth(.82)));
      expect(starWidth(18), closeTo(starWidth(0), .001));
      final low = borderRadius(0), high = borderRadius(.12);
      expect(high, greaterThan(low + 9));
      // Keep the peak inside the gap between the centre and the selected option.
      final orbitRadius = 72 / SynastryCompass.diameterRatio;
      expect(
        high + 1.25,
        lessThan(orbitRadius * (synastryOrbit - synastrySatellite)),
      );
      expect(
        borderRadius(.12, selected: false),
        borderRadius(0, selected: false),
      );
      for (final t in [.06, .36, .82, 1.62, 2.48, 3.12, 18.0]) {
        final growth =
            (starWidth(t) - starWidth(0)) / (starWidth(.12) - starWidth(0));
        expect(borderRadius(t), closeTo(low + (high - low) * growth, .001));
      }
    },
  );

  for (final relationship in SynastryRelationship.values) {
    test(
      'foil follows the mask through all stages of ${relationship.name}',
      () {
        final (ink, glow) = synastryConnectionColors(
          ThemeData.light(),
          relationship,
        );
        for (final stage in [0.0, .18, .58, 1.0]) {
          final canvas = TestRecordingCanvas();
          paintSynastryLight(
            canvas,
            const Rect.fromLTWH(0, 0, 340, 570),
            ink,
            glow,
            selected: true,
            time: .22 + stage,
            merge: stage,
          );
          final layers = canvas.invocations
              .expand(
                (call) =>
                    call.invocation.positionalArguments.whereType<Paint>(),
              )
              .toList();
          expect(layers.first.blendMode, BlendMode.srcIn);
          expect(
            layers.skip(1).map((p) => p.blendMode),
            everyElement(BlendMode.srcATop),
          );
          expect(
            layers.where((p) => p.shader != null).length,
            greaterThanOrEqualTo(stage == 0 ? 4 : 5),
          );
        }
      },
    );
  }
}
