import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey, MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:material_ui/material_ui.dart';

import '../src/bootstrap/destiny.dart' show loadBirthPlaces;
import '../src/bootstrap/synastry.dart';
import '../src/features/account/account.dart';
import '../src/features/account/settings/model/agreements.dart';
import '../src/features/synastry/control/synastry_page_controller.dart';
import '../src/features/synastry/model/synastry_birth_time.dart';
import '../src/features/synastry/model/synastry_relationship.dart';
import '../src/features/synastry/synastry.dart';
import '../src/features/synastry/view/synastry_orb_field.dart';
import '../src/features/synastry/view/synastry_pair_header.dart';
import '../src/features/synastry/view/synastry_relationship_picker.dart';
import '../src/features/synastry/view/synastry_report_page.dart'
    show SynastryCurrentReading, SynastryReadingPaper;
import '../src/features/synastry/view/synastry_report_transition.dart';
import '../src/shared/http/json_client.dart';
import '../src/ui/frosted_glass.dart';
import '../src/ui/interface_language.dart';
import '../src/ui/theme.dart';
import 'support/birth_picker_fixture.dart';

const _place = BirthPlace(
  id: 'sample',
  name: '杭州市',
  countryCode: 'CN',
  country: '中国',
  region: '浙江省',
  city: '杭州市',
  latitude: 30.27,
  longitude: 120.15,
  timeZone: 'Asia/Shanghai',
);

void main() {
  final dispatcher =
      TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
  setUp(() {
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  });
  tearDown(dispatcher.clearAccessibilityFeaturesTestValue);

  testWidgets(
    'avatar effects play one pass for each selected relationship in order',
    (tester) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      Widget scene(Set<SynastryRelationship> relationships) => MaterialApp(
        home: Center(
          child: SynastryPairHeader(
            owner: 'A',
            partner: 'B',
            onOwnerPressed: null,
            onPartnerPressed: null,
            diameter: 84,
            gap: 14,
            relationships: relationships,
          ),
        ),
      );

      void expectMark(SynastryRelationship current) {
        for (final relationship in SynastryRelationship.values) {
          expect(
            find.byKey(ValueKey(('synastry-relationship-mark', relationship))),
            relationship == current ? findsOneWidget : findsNothing,
          );
        }
      }

      const pass = synastryRelationshipPassDuration;
      const lastFrame = Duration(milliseconds: 1);
      await tester.pumpWidget(
        scene(SynastryRelationship.values.reversed.toSet()),
      );
      await tester.pump();
      for (final relationship in SynastryRelationship.values) {
        expectMark(relationship);
        await tester.pump(pass - lastFrame);
        expectMark(relationship);
        await tester.pump(lastFrame * 2);
        await tester.pump();
      }
      expectMark(SynastryRelationship.family);

      await tester.pumpWidget(
        scene({
          SynastryRelationship.collaboration,
          SynastryRelationship.friendship,
        }),
      );
      expectMark(SynastryRelationship.friendship);
      await tester.pump(pass + lastFrame);
      await tester.pump();
      expectMark(SynastryRelationship.collaboration);

      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pump();
      await tester.pump(pass);
      expectMark(SynastryRelationship.collaboration);
    },
  );

  testWidgets('fixed choices support keyboard selection and deselection', (
    tester,
  ) async {
    final selected = <SynastryRelationship>{};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SynastryRelationshipPicker(
              selected: selected,
              onToggle: (relationship) => setState(() {
                if (!selected.remove(relationship)) selected.add(relationship);
              }),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, {SynastryRelationship.family});
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(selected, {
      SynastryRelationship.family,
      SynastryRelationship.friendship,
    });
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(selected, {SynastryRelationship.family});
  });

  testWidgets('a locked reading only shows the selected relationship', (
    tester,
  ) async {
    final readings = {
      for (final relation in SynastryRelationship.values)
        relation: '${relation.label}专属解读。',
    };
    final body = readings.entries
        .map((entry) => '## ${entry.key.label}\n\n${entry.value}')
        .join('\n\n');

    for (final edition in SynastryEdition.choices) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SynastryReadingPaper(
              key: ValueKey(edition),
              body: body,
              edition: SynastryEdition.kinship,
              savedAt: null,
              fromArchive: false,
              lockedRelationships: {edition.relationship},
            ),
          ),
        ),
      );
      expect(find.byType(ChoiceChip), findsNothing);
      for (final entry in readings.entries) {
        final expected = entry.key == edition.relationship
            ? findsOneWidget
            : findsNothing;
        expect(find.text(entry.key.label), expected);
        expect(find.text(entry.value, findRichText: true), expected);
      }
    }

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SynastryReadingPaper(
            body: '## 亲情\n\n只有亲情解读。',
            edition: SynastryEdition.kinship,
            savedAt: null,
            fromArchive: true,
            lockedRelationships: {SynastryRelationship.friendship},
          ),
        ),
      ),
    );
    expect(find.text('本次未生成所选关系的解读。'), findsOneWidget);
    expect(find.text('只有亲情解读。', findRichText: true), findsNothing);
  });

  testWidgets(
    'selected relationship orbs ease in together and return independently',
    (tester) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      Widget scene(Set<SynastryRelationship> relationships) => MaterialApp(
        theme: ThemeData.dark(),
        home: SynastryOrbField(
          merge: const AlwaysStoppedAnimation(0.0),
          merging: false,
          active: false,
          relationships: relationships,
        ),
      );
      await tester.pumpWidget(scene({}));
      final field = find.descendant(
        of: find.byType(SynastryOrbField),
        matching: find.byType(CustomPaint),
      );
      final size = tester.getSize(field);

      Offset rims() {
        final painter = tester.widget<CustomPaint>(field).painter!;
        final (top, topRadius) = _orbCircle(painter, size, 0);
        final (left, leftRadius) = _orbCircle(painter, size, 3);
        return Offset(left.dx + leftRadius, top.dy + topRadius);
      }

      final rest = rims();
      final center = size.center(Offset.zero);
      expect(rest.dy, closeTo(size.height * .16, .001));
      await tester.pumpWidget(
        scene({SynastryRelationship.friendship, SynastryRelationship.family}),
      );
      expect((rims() - rest).distance, lessThan(.001));
      await tester.pump(const Duration(milliseconds: 400));
      expect(rims().dx, inExclusiveRange(rest.dx, center.dx));
      expect(rims().dy, inExclusiveRange(rest.dy, center.dy));
      await tester.pump(const Duration(milliseconds: 450));
      expect((rims() - center).distance, lessThan(.001));

      await tester.pumpWidget(scene({SynastryRelationship.friendship}));
      await tester.pump(const Duration(milliseconds: 550));
      expect(rims().dx, closeTo(rest.dx, .001));
      expect(rims().dy, closeTo(center.dy, .001));
    },
  );

  testWidgets('equal-sized circular rims meet the center on different phones', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Widget scene(Set<SynastryRelationship> relationships) => MaterialApp(
      theme: ThemeData.dark(),
      home: SynastryOrbField(
        merge: const AlwaysStoppedAnimation(0.0),
        merging: false,
        active: false,
        relationships: relationships,
      ),
    );
    final paintFinder = find.descendant(
      of: find.byType(SynastryOrbField),
      matching: find.byType(CustomPaint),
    );
    const directions = [
      Offset(0, -1),
      Offset(1, 0),
      Offset(0, 1),
      Offset(-1, 0),
    ];
    for (final (size, pixelRatio) in const [
      (Size(320, 568), 2.0),
      (Size(360, 800), 2.5),
      (Size(390, 844), 3.0),
      (Size(430, 932), 3.0),
      (Size(844, 390), 3.0),
    ]) {
      tester.view.devicePixelRatio = pixelRatio;
      tester.view.physicalSize = size * pixelRatio;
      await tester.pumpWidget(scene({}));
      final resting = tester.widget<CustomPaint>(paintFinder).painter!;
      expect(tester.getSize(paintFinder), size);
      final (_, primaryRadius) = _orbCircle(resting, size, 0);
      await tester.pumpWidget(scene(SynastryRelationship.values.toSet()));
      final painter = tester.widget<CustomPaint>(paintFinder).painter!;
      final screenCenter = size.center(Offset.zero);
      for (final (index, direction) in directions.indexed) {
        final (end, radius) = _orbCircle(painter, size, index);
        expect(radius, primaryRadius);
        expect(
          (end - direction * radius - screenCenter).distance,
          lessThan(.001),
        );
      }
    }
  });

  test('more unique time clues narrow the estimate', () {
    const range = SynastryTimeRange(12 * 60, 14 * 60);
    const knownMinute = 13 * 60 + 17;
    final answers = <int, BirthTimeAnswer>{};
    expect(estimateBirthTime(range, answers).confidence, 0);

    BirthTimeEstimate round() {
      final questions = birthTimeQuestions(range, answers);
      expect(questions.toSet(), hasLength(10));
      expect(
        questions.every((question) => !answers.containsKey(question)),
        isTrue,
      );
      for (final question in questions) {
        answers[question] = knownMinute < question
            ? BirthTimeAnswer.yes
            : BirthTimeAnswer.no;
      }
      return estimateBirthTime(range, answers);
    }

    final first = round();
    final second = round();
    expect(second.clueCount, 20);
    expect(second.confidence, greaterThan(first.confidence));
    expect(second.minute, closeTo(knownMinute, 1));
  });

  testWidgets('China-only profiles can use the estimate from two rounds', (
    tester,
  ) async {
    const foreign = BirthPlace(
      id: 'new-york',
      name: '纽约',
      countryCode: 'US',
      country: '美国',
      region: '纽约州',
      city: '纽约',
      latitude: 40.7,
      longitude: -74,
      timeZone: 'America/New_York',
    );
    BirthProfile? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          loadPlaces: () async => [_place, foreign],
          calculate: (profile, _) async {
            submitted = profile;
            return _chart('2026-10-20T09:00:00.000Z');
          },
          compare: (_, _, _) async => _comparison,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tapAvatar(tester, SynastrySide.a);
    await _tap(tester, '手动填写 A 方资料');
    await selectBirthDate(tester, '1990-06-01');
    await openBirthPicker(tester, '选择出生地点');
    expect(find.text('浙江省'), findsOneWidget);
    expect(find.text('美国'), findsNothing);
    final search = find.widgetWithText(TextField, '搜索城市');
    await tester.enterText(search, '纽约');
    await tester.pumpAndSettle();
    expect(find.text('目录中没有匹配的地点。'), findsOneWidget);
    await tester.enterText(search, '杭州');
    await tester.pumpAndSettle();
    await _tap(tester, '杭州市');
    await confirmBirthPicker(tester);
    await _tap(tester, '女');

    expect(find.text('知道出生时间段'), findsNothing);
    expect(find.text('推测精确出生时间'), findsNothing);
    await openBirthPicker(tester, '选择出生时间');
    await _tap(tester, '知道精确出生时间');
    final wheels = find.byType(ListWheelScrollView);
    expect(wheels, findsNWidgets(2));
    final hours =
        tester.widget<ListWheelScrollView>(wheels.first).controller!
            as FixedExtentScrollController;
    final minutes =
        tester.widget<ListWheelScrollView>(wheels.last).controller!
            as FixedExtentScrollController;
    await tester.drag(
      wheels.first,
      const Offset(0, -100),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(hours.selectedItem, greaterThan(12));
    await tester.drag(
      wheels.last,
      const Offset(0, -100),
      kind: PointerDeviceKind.touch,
    );
    await tester.pumpAndSettle();
    expect(minutes.selectedItem, greaterThan(0));
    final chosenTime = clockMinuteLabel(
      hours.selectedItem * 60 + minutes.selectedItem,
    );
    await confirmBirthPicker(tester);
    expect(find.text(chosenTime), findsOneWidget);

    await openBirthPicker(tester, '选择出生时间');
    await _tap(tester, '知道出生时间段');
    expect(find.byType(ListWheelScrollView), findsNWidgets(4));
    await _tap(tester, '使用这个时间段');
    expect(find.text('12:00–14:00 · 按 13:00 排盘'), findsOneWidget);
    await openBirthPicker(tester, '选择出生时间');
    await _tap(tester, '推测精确出生时间');

    final question = find.textContaining(RegExp(r'^\d+\. 出生时间在 '));
    expect(question, findsNWidgets(10));
    final firstRound = tester
        .widgetList<Text>(question)
        .map((line) => line.data)
        .toSet();
    for (var index = 0; index < 10; index++) {
      await _tapTarget(
        tester,
        find.widgetWithText(ChoiceChip, '不确定').at(index),
      );
    }
    await _tap(tester, '查看推测结果');
    expect(find.text('参考可信度 0%'), findsOneWidget);
    expect(find.text('累计 10 题 · 0 条明确线索'), findsOneWidget);

    await _tap(tester, '继续测十题');
    final secondRound = tester
        .widgetList<Text>(question)
        .map((line) => line.data)
        .toSet();
    expect(secondRound, hasLength(10));
    expect(secondRound.intersection(firstRound), isEmpty);
    for (var index = 0; index < 10; index++) {
      await _tapTarget(tester, find.widgetWithText(ChoiceChip, '是').at(index));
    }
    await _tap(tester, '查看推测结果');
    expect(find.text('累计 20 题 · 10 条明确线索'), findsOneWidget);
    await _tap(tester, '使用这个时间');
    expect(find.textContaining('· 推测时间'), findsOneWidget);
    await _tap(tester, '确认A 方资料');
    expect(submitted?.place.id, _place.id);
    final time = submitted?.time as SynastryApproximateTime;
    expect(time.estimated, isTrue);
    expect(birthTimeMinute(time), inInclusiveRange(12 * 60, 14 * 60));
  });

  testWidgets('pair controls sit over the orb field on a narrow screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          extendBody: true,
          bottomNavigationBar: const SizedBox(height: 90),
          body: SynastryPage(
            loadPlaces: () async => [_place],
            calculate: (_, _) async => _chart('1990-06-01T00:00:00.000Z'),
            compare: (_, _, _) async => _comparison,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SynastryOrbField), findsOneWidget);
    final bar = find.byType(AppBar);
    final title = find.text('合盘');
    final toolbar = tester.widget<AppBar>(bar);
    final context = tester.element(bar);
    final scale = jovianPageScale(context);
    final metrics = jovianTabToolbarActionMetrics(context);
    final history = find.byTooltip('合盘记录');
    expect(toolbar.toolbarHeight, 64 * scale);
    expect(tester.widget<Text>(title).style?.fontSize, 26 * scale);
    expect(tester.getCenter(title), tester.getRect(bar).center);
    expect(tester.getRect(history).width, closeTo(metrics.width, .01));
    expect(tester.getRect(history).right, closeTo(320 - metrics.edge, .01));
    expect(
      tester.widget<Icon>(find.byIcon(Icons.history_rounded)).size,
      metrics.iconSize,
    );
    final invite = tester.getRect(find.text('邀请好友合盘'));
    final start = tester.getRect(find.text('开始合盘'));
    final leftAvatar = tester.getRect(_avatar(SynastrySide.a));
    final rightAvatar = tester.getRect(_avatar(SynastrySide.b));
    expect(start.bottom, lessThan(590));
    expect(invite.top, greaterThan(leftAvatar.bottom));
    expect(start.top, greaterThan(invite.bottom));
    final pair = tester.getRect(find.byType(SynastryPairHeader));
    expect(pair.center.dx, closeTo(160, .01));
    final inviteButton = find.widgetWithText(TextButton, '邀请好友合盘');
    expect(tester.widget<Text>(find.text('邀请好友合盘')).style?.fontSize, 18);
    final inviteStyle = tester.widget<TextButton>(inviteButton).style!;
    final inviteFill = inviteStyle.backgroundColor!.resolve({})!;
    expect(inviteStyle.shape!.resolve({}), isA<StadiumBorder>());
    expect(inviteFill.a, inExclusiveRange(0, 1));
    expect(inviteFill.g, greaterThan(inviteFill.r));
    expect(inviteFill.g, greaterThan(inviteFill.b));
    final startButton = find.widgetWithText(TextButton, '开始合盘');
    for (final button in [inviteButton, startButton]) {
      final bounds = tester.getRect(button);
      expect(bounds.left, closeTo(leftAvatar.left, .01));
      expect(bounds.right, closeTo(rightAvatar.right, .01));
    }
    final glass = find.byKey(const ValueKey('synastry-relationship-glass'));
    Finder option(SynastryRelationship relationship) =>
        find.byKey(ValueKey(('synastry-relationship-option', relationship)));
    void expectOptionAlignment(SynastryRelationship relationship) {
      final button = option(relationship);
      final label = find.text(relationship.label);
      final icon = find.descendant(
        of: button,
        matching: find.byWidgetPredicate(
          (widget) => widget is Icon && widget.icon != Icons.check_rounded,
        ),
      );
      final labelRect = tester.getRect(label);
      final iconRect = tester.getRect(icon);
      final centered = iconRect.expandToInclude(labelRect);
      expect(centered.center.dx, closeTo(tester.getCenter(button).dx, .01));
      expect(iconRect.center.dy, closeTo(labelRect.center.dy, .01));
      expect(labelRect.left - iconRect.right, closeTo(8, .01));
    }

    void expectControlLayout() {
      expect(glass, findsOneWidget);
      expect(find.byType(ListWheelScrollView), findsNothing);
      for (final relationship in SynastryRelationship.values) {
        expectOptionAlignment(relationship);
      }
      final panel = tester.getRect(glass);
      final hint = tester.getRect(find.text('点击双方头像输入信息'));
      expect(panel.top - hint.bottom, closeTo(14, .01));
      expect(panel.width, closeTo(tester.getSize(startButton).width, .01));
      expect(
        tester.getRect(inviteButton).top - panel.bottom,
        inInclusiveRange(18, 26),
      );
      expect(
        tester.getRect(startButton).top - tester.getRect(inviteButton).bottom,
        closeTo(6, .01),
      );
      expect(
        tester.getRect(startButton).bottom,
        lessThanOrEqualTo(tester.view.physicalSize.height - 90),
      );
    }

    expect(
      find.descendant(
        of: find.byType(SynastryPairHeader),
        matching: find.byType(BackdropFilter),
      ),
      findsNWidgets(2),
    );
    expect(find.byIcon(Icons.add_rounded), findsNWidgets(2));
    expect(tester.getSize(startButton).height, 88);
    Color glassTint(Finder button) {
      final glass = find.ancestor(
        of: button,
        matching: find.byType(FrostedGlass),
      );
      expect(glass, findsOneWidget);
      final blur = tester.widget<BackdropFilter>(
        find.descendant(of: glass, matching: find.byType(BackdropFilter)),
      );
      expect(blur.filter, frostedGlassBlur);
      final decoration =
          (blur.child! as DecoratedBox).decoration as BoxDecoration;
      final tint = decoration.color!;
      expect(tint.a, inExclusiveRange(0, 1));
      final background = tester
          .widget<ButtonStyleButton>(button)
          .style!
          .backgroundColor!;
      expect(background.resolve({}), Colors.transparent);
      expect(background.resolve({WidgetState.disabled}), Colors.transparent);
      return tint;
    }

    final glassColor = glassTint(startButton);
    expect(tester.getCenter(find.text('开始合盘')), tester.getCenter(startButton));
    expect(
      find.descendant(of: startButton, matching: find.byType(Icon)),
      findsNothing,
    );
    final circuit = find.byKey(const ValueKey('synastry-start-circuit'));
    final outlineCanvas = TestRecordingCanvas();
    tester
        .widget<CustomPaint>(circuit)
        .painter!
        .paint(outlineCanvas, tester.getSize(circuit));
    final wire =
        outlineCanvas.invocations
                .where((call) => call.invocation.memberName == #drawPath)
                .single
                .invocation
                .positionalArguments[0]
            as Path;
    expect(wire.computeMetrics().length, greaterThan(20));
    expect(wire.getBounds().height, greaterThan(22));
    expect(
      tester.getCenter(find.byIcon(Icons.ios_share_rounded)).dx,
      greaterThan(invite.center.dx),
    );
    expect(leftAvatar.width, closeTo(296 * .38 * .8, .01));
    expect(rightAvatar.left - leftAvatar.right, closeTo(296 * .048, .01));
    expect(find.text('A 方'), findsNothing);
    expect(find.text('B 方'), findsNothing);
    expect(find.text('唱片盒'), findsNothing);

    expectControlLayout();
    final picker = tester.getRect(glass);
    expect(picker.center.dx, pair.center.dx);
    for (final label in ['亲情', '友情', '爱情', '合作']) {
      final text = find.text(label);
      expect(text.hitTestable(), findsOneWidget);
      expect(tester.widget<Text>(text).style?.fontSize, 18);
    }
    final hint = tester.getRect(find.text('点击双方头像输入信息'));
    expect(hint.center.dx, picker.center.dx);
    expect(hint.top, greaterThan(pair.bottom));
    final blur = tester.widget<BackdropFilter>(
      find.descendant(of: glass, matching: find.byType(BackdropFilter)),
    );
    final decoration =
        (blur.child! as DecoratedBox).decoration as BoxDecoration;
    expect(decoration.color!.a, lessThan(.65));
    expect(decoration.boxShadow, isNull);
    expect(
      find.descendant(of: glass, matching: find.byType(ClipRRect)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: glass,
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.type != MaterialType.button,
        ),
      ),
      findsNothing,
    );
    Finder mark(SynastryRelationship relationship) =>
        find.byKey(ValueKey(('synastry-relationship-mark', relationship)));
    final heart = mark(SynastryRelationship.romance);
    SynastryOrbField field() => tester.widget(find.byType(SynastryOrbField));
    Color fill(SynastryRelationship relationship) => tester
        .widget<TextButton>(option(relationship))
        .style!
        .backgroundColor!
        .resolve({})!;
    final positions = {
      for (final relationship in SynastryRelationship.values)
        relationship: tester.getRect(option(relationship)),
    };
    expect(field().relationships, isEmpty);
    for (final relationship in positions.keys) {
      expect(fill(relationship), Colors.transparent);
    }
    expect(heart, findsNothing);

    const friendship = SynastryRelationship.friendship;
    const family = SynastryRelationship.family;
    await tester.tap(option(friendship));
    await tester.pumpAndSettle();
    expect(field().relationships, {friendship});
    final friendshipSize = tester.getSize(mark(friendship));
    final orange = fill(friendship);
    expect(orange.r, greaterThan(orange.g));
    expect(orange.g, greaterThan(orange.b));
    await tester.tap(option(family));
    await tester.pumpAndSettle();
    expect(field().relationships, {friendship, family});
    expect(fill(friendship), orange);
    final gray = fill(family);
    expect(gray.a, greaterThan(0));
    expect(gray.b - gray.r, lessThan(.2));
    expect(mark(family), findsOneWidget);
    expect(tester.getSize(mark(family)), friendshipSize);
    for (final entry in positions.entries) {
      expect(tester.getRect(option(entry.key)), entry.value);
      expectOptionAlignment(entry.key);
    }
    await _tap(tester, '亲情');
    expect(field().relationships, {friendship});
    expect(fill(family), Colors.transparent);
    expect(fill(friendship), orange);

    await _tap(tester, '友情');
    await _tap(tester, '爱情');
    expect(field().relationships, {SynastryRelationship.romance});
    expect(glassTint(startButton), glassColor);
    final heartBounds = tester.getRect(heart);
    expect(tester.getSize(heart), friendshipSize);
    expect(heartBounds.center.dx, pair.center.dx);
    final gap = rightAvatar.left - leftAvatar.right;
    expect(heartBounds.width, closeTo((gap * .86).clamp(10.0, 16.0) * 2, .01));
    await _tap(tester, '合作');
    await _tap(tester, '友情');
    expect(field().relationships, {
      friendship,
      SynastryRelationship.romance,
      SynastryRelationship.collaboration,
    });
    expect(tester.getSize(mark(friendship)), friendshipSize);
    expect(find.text('事业'), findsNothing);

    await tester.drag(glass, const Offset(0, -24));
    await tester.pumpAndSettle();
    expect(field().relationships, hasLength(3));
    await tester.tapAt(const Offset(12, 60));
    await tester.pumpAndSettle();
    expect(glass, findsOneWidget);
    expect(field().relationships, hasLength(3));
    for (final size in const [Size(360, 740), Size(390, 844), Size(430, 932)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expectControlLayout();
    }
    expect(tester.getSize(glass).height, greaterThan(picker.height));
    tester.view.physicalSize = const Size(320, 500);
    await tester.pumpAndSettle();
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    expect(tester.getRect(startButton).bottom, lessThanOrEqualTo(410));
    expect(tester.takeException(), isNull);
  });

  testWidgets('test profiles compare locally with the selected relationship', (
    tester,
  ) async {
    final places = (await tester.runAsync(loadBirthPlaces))!;
    var comparisons = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          useSampleProfiles: true,
          loadPlaces: () async => places,
          calculate: (profile, _) async =>
              _chart(profile.date.utcMidnight.toIso8601String()),
          compare: (_, _, _) async {
            comparisons++;
            return _comparison;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('本人（点击修改）'), findsNothing);
    final ownerName = find.text('xw211');
    final partnerName = find.text('Ljoslundr');
    expect(tester.getTopLeft(ownerName).dy, tester.getTopLeft(partnerName).dy);
    expect(
      tester.widget<Text>(ownerName).style,
      tester.widget<Text>(partnerName).style,
    );
    final pair = tester.widget<SynastryPairHeader>(
      find.byType(SynastryPairHeader),
    );
    expect(
      pair.ownerAvatar,
      const AssetImage('src/features/synastry/assets/sample-a-sky.jpg'),
    );
    expect(
      pair.partnerAvatar,
      const AssetImage('src/features/synastry/assets/sample-b-dog.jpg'),
    );
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('synastry-relationship-glass')))
          .dy,
      greaterThan(tester.getBottomLeft(find.byType(SynastryPairHeader)).dy),
    );
    final start = find.widgetWithText(TextButton, '开始合盘');
    expect(tester.widget<TextButton>(start).onPressed, isNull);
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(comparisons, 0);
    expect(find.byType(ListWheelScrollView), findsNothing);
    expect(tester.widget<TextButton>(start).onPressed, isNull);
    await tester.tapAt(const Offset(12, 60));
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(start).onPressed, isNull);
    await _chooseRelationship(tester, '合作');
    expect(tester.widget<TextButton>(start).onPressed, isNotNull);
    final circuit = find.byKey(const ValueKey('synastry-start-circuit'));
    List<Rect> wirePaths() {
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(circuit)
          .painter!
          .paint(canvas, tester.getSize(circuit));
      return canvas.invocations
          .map((call) => call.invocation)
          .where((call) => call.memberName == #drawPath)
          .map((call) => (call.positionalArguments[0] as Path).getBounds())
          .toList();
    }

    final resting = wirePaths();
    expect(resting, hasLength(2));
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1010));
    final early = wirePaths();
    expect(early, hasLength(10));
    expect(early.take(2), orderedEquals(resting));
    await tester.pump(const Duration(milliseconds: 500));
    final later = wirePaths();
    expect(later[2].center.dx, greaterThan(early[2].center.dx + 4));
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pump();
    await _tap(tester, '开始合盘');
    expect(comparisons, 1);

    expect(find.text('合盘报告'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SynastryCurrentReading),
        matching: find.text('合作'),
      ),
      findsOneWidget,
    );
    expect(find.text('当前使用测试资料，未生成在线解读。'), findsOneWidget);
    expect(find.text('双人盘面对照'), findsNothing);
    await tester.tap(find.byTooltip('分享合盘报告'));
    await tester.pumpAndSettle();
    expect(find.text('xw211&Ljoslundr').hitTestable(), findsOneWidget);

    await _back(tester);
    await _back(tester);
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    const bookTitle = 'xw211 & Ljoslundr';
    expect(find.text(bookTitle).hitTestable(), findsOneWidget);
    expect(
      find.image(
        const AssetImage('src/features/synastry/assets/sample-a-sky.jpg'),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage('src/features/synastry/assets/sample-b-dog.jpg'),
      ),
      findsOneWidget,
    );
    await _tap(tester, bookTitle);
    expect(find.text('双人盘面对照'), findsOneWidget);
    await _tap(tester, '八字 · 可用');
    expect(find.text('八字真实对照事实').hitTestable(), findsOneWidget);
    await _back(tester);
    await _back(tester);

    await _tap(tester, '开始合盘');
    expect(comparisons, 2);
    await _back(tester);
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    expect(find.text(bookTitle).hitTestable(), findsNWidgets(2));
  });

  testWidgets('invites only a selected mutual friend after confirmation', (
    tester,
  ) async {
    const friendId = 'ba7347d5-bcc9-4675-9120-01c85c27350f';
    const thread = '12a19f51-79be-49ec-8821-d2a3d5a956f2';
    var sends = 0;
    final account = await _fixtureAccount((request) {
      switch (request.url.path) {
        case '/account/reading-history/latest':
          return _json(null);
        case '/social/following':
          return _json({
            'items': [
              {
                'id': friendId,
                'displayName': '小满',
                'follows': true,
                'followedBy': true,
                'following': 1,
                'followers': 1,
              },
              {
                'id': 'fe1cdde4-4831-4149-999c-fac646ade481',
                'displayName': '单向关注',
                'follows': true,
                'followedBy': false,
                'following': 0,
                'followers': 1,
              },
            ],
          });
        case '/social/conversations':
          expect((jsonDecode(request.body) as Map)['id'], friendId);
          return _json({
            'thread': {
              'id': thread,
              'kind': 'direct',
              'updatedAt': 1792490400000,
              'pinned': false,
              'unread': 0,
            },
          });
        case '/social/conversations/$thread/messages':
          sends++;
          final body = (jsonDecode(request.body) as Map)['body'];
          expect(body, contains('邀请你一起合盘。'));
          return _json({
            'message': {
              'id': 1,
              'senderId': friendId,
              'createdAt': 1792490400000,
              'body': body,
            },
          });
        default:
          return fail('Unexpected invitation request: ${request.url.path}');
      }
    }, member: true);
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, '邀请好友合盘');
    expect(find.text('单向关注'), findsNothing);
    await _tap(tester, '小满');
    expect(sends, 0);
    await _tap(tester, '发送邀请');
    expect(sends, 1);
    expect(find.text('合盘邀请已发送'), findsOneWidget);
  });

  testWidgets('both participants switch between locally entered choices', (
    tester,
  ) async {
    final account = await _fixtureAccount((_) => _json(null));
    final scope = account.authorizedSession!.scope;
    const store = ProfileAvatarStore();
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    final root = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('jovian-synastry-avatar-'),
    ))!;
    messenger.setMockMethodCallHandler(paths, (_) async => root.path);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(paths, null);
      await root.delete(recursive: true);
    });
    Future<Uint8List> saveAvatar(String file) async {
      final bytes = await tester.runAsync(() async {
        final photo = await File(
          'src/features/synastry/assets/$file',
        ).readAsBytes();
        expect(await store.save(scope, photo, () => true), isTrue);
        return photo;
      });
      return bytes!;
    }

    SynastryPairHeader pair() => tester.widget(find.byType(SynastryPairHeader));
    Future<void> expectOwnerPhoto(Uint8List expected) async {
      for (var retry = 0; retry < 20; retry++) {
        if (pair().ownerAvatar case MemoryImage(
          :final bytes,
        ) when bytes.length == expected.length) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      expect(
        pair().ownerAvatar,
        isA<MemoryImage>().having(
          (photo) => photo.bytes.length,
          'size',
          expected.length,
        ),
      );
    }

    final initialPhoto = await saveAvatar('sample-a-sky.jpg');
    var calculations = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          loadPlaces: () async => [_place],
          account: account,
          calculate: (profile, _) async {
            calculations++;
            return _chart(profile.date.utcMidnight.toIso8601String());
          },
          compare: (_, _, _) async => _comparison,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectOwnerPhoto(initialPhoto);
    final changedPhoto = await saveAvatar('sample-b-dog.jpg');
    await expectOwnerPhoto(changedPhoto);

    Future<void> openPartner() async {
      final button = _avatar(SynastrySide.b);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    Finder inSheet(String label) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text(label),
    );

    Future<void> tapSheet(String label) async {
      final target = inSheet(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    const consent = '我已获准使用 B 方资料进行本次合盘';
    const first = '1992-07-02 09:20 · 杭州市';
    const second = '1994-03-06 09:20 · 杭州市';
    await openPartner();
    final add = find.ancestor(
      of: inSheet('添加对象'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(tester.widget<FilledButton>(add).onPressed, isNull);
    await tapSheet(consent);
    await tapSheet('添加对象');
    await _fillProfile(tester, '1992-07-02');
    await _tap(tester, '确认B 方资料');
    expect(find.text('未命名用户1'), findsOneWidget);
    expect(find.text('杭州市'), findsNothing);

    await openPartner();
    await tapSheet('添加对象');
    await _fillProfile(tester, '1994-03-06');
    await _tap(tester, '确认B 方资料');
    expect(find.text('未命名用户2'), findsOneWidget);

    await openPartner();
    expect(inSheet(first), findsOneWidget);
    expect(inSheet(second), findsOneWidget);
    await tapSheet(first);
    expect(find.text('未命名用户1'), findsOneWidget);
    await openPartner();
    final firstTile = find.ancestor(
      of: inSheet(first),
      matching: find.byType(ListTile),
    );
    expect(tester.widget<ListTile>(firstTile).selected, isTrue);
    expect(inSheet(second), findsOneWidget);
    expect(calculations, 2);

    await tapSheet(consent);
    expect(inSheet(first), findsNothing);
    expect(inSheet(second), findsNothing);
    await _back(tester);

    await _tapAvatar(tester, SynastrySide.a);
    await _tap(tester, '手动填写 A 方资料');
    await _fillProfile(tester, '1990-06-01');
    await _tap(tester, '确认A 方资料');
    await _tapAvatar(tester, SynastrySide.a);
    await _tap(tester, '添加其他人');
    await tester.enterText(find.byType(TextField).first, '小林');
    await _fillProfile(tester, '1993-04-04');
    await _tap(tester, '确认A 方资料');
    expect(find.text('小林'), findsOneWidget);
    expect(pair().ownerAvatar, isNull);
    await _tapAvatar(tester, SynastrySide.a);
    await tapSheet('本人');
    expect(find.text('未命名用户3'), findsOneWidget);
    await expectOwnerPhoto(changedPhoto);
    await _tapAvatar(tester, SynastrySide.a);
    await tapSheet('小林');
    expect(find.text('小林'), findsOneWidget);
    expect(pair().ownerAvatar, isNull);
    expect(calculations, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a slow archive read does not block a fresh local comparison', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    var latestReads = 0;
    var comparisons = 0;
    final account = await _fixtureAccount((request) {
      expect(request.url.path, '/account/reading-history/latest');
      latestReads++;
      return pending.future;
    });
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          loadPlaces: () async => [_place],
          account: account,
          calculate: (profile, _) async =>
              _chart(profile.date.utcMidnight.toIso8601String()),
          compare: (_, _, _) async {
            comparisons++;
            return _comparison;
          },
        ),
      ),
    );
    await tester.pump();
    expect(latestReads, 1);
    await _tapAvatar(tester, SynastrySide.a);
    final start = find.widgetWithText(OutlinedButton, '手动填写 A 方资料');
    expect(tester.widget<OutlinedButton>(start).onPressed, isNotNull);
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _fillProfile(tester, '1990-06-01');
    await _tap(tester, '确认A 方资料');

    pending.complete(_json(_archived('a' * 64, '过期返回')));
    await tester.pumpAndSettle();
    expect(find.text('查看最近报告'), findsNothing);
    await _tapAvatar(tester, SynastrySide.a);
    expect(find.text('1990-06-01 09:20 · 杭州市'), findsOneWidget);
    await _back(tester);

    await _tapAvatar(tester, SynastrySide.b);
    await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
    await _tap(tester, '添加对象');
    await _fillProfile(tester, '1992-07-02');
    await _tap(tester, '确认B 方资料');
    await _chooseRelationship(tester, '亲情');
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    await tester.tap(find.text('开始合盘'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));
    final field = tester.widget<SynastryOrbField>(
      find.byType(SynastryOrbField),
    );
    expect(field.merge.value, inExclusiveRange(0, 1));
    final orbPaint = find.descendant(
      of: find.byType(SynastryOrbField),
      matching: find.byType(CustomPaint),
    );
    final canvas = TestRecordingCanvas();
    tester
        .widget<CustomPaint>(orbPaint)
        .painter!
        .paint(canvas, tester.getSize(orbPaint));
    expect(
      canvas.invocations.any(
        (call) => call.invocation.memberName == #drawCircle,
      ),
      isTrue,
    );
    expect(find.text('合盘报告'), findsNothing);
    await tester.pump(
      synastryMergeDuration - const Duration(milliseconds: 1601),
    );
    expect(find.text('合盘报告'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(field.merge.value, 1);
    expect(find.text('合盘报告'), findsOneWidget);
    expect(find.text('双人盘面对照'), findsNothing);
    expect(comparisons, 1);
    expect(
      ModalRoute.of(tester.element(find.text('合盘报告'))),
      isA<RawDialogRoute<void>>(),
    );
    final panel = find.byKey(const ValueKey('synastry-report-panel'));
    final originalWidth = tester.getSize(panel).width;
    final orb = find.byKey(const ValueKey('synastry-report-dismiss-orb'));
    final history = tester.getCenter(find.byTooltip('合盘记录'));
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    await tester.tap(find.byTooltip('关闭合盘报告'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    expect(tester.getRect(panel).width, lessThan(originalWidth));
    expect(orb, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 105));
    expect(panel, findsNothing);
    expect(orb, findsOneWidget);
    (Offset, double) orbGeometry() {
      final canvas = TestRecordingCanvas();
      final painter = tester.widget<CustomPaint>(orb).painter!;
      painter.paint(canvas, tester.getSize(orb));
      final args = canvas.invocations.last.invocation.positionalArguments;
      return (tester.getTopLeft(orb) + (args[0] as Offset), args[1] as double);
    }

    final light = find.byKey(const ValueKey('synastry-history-absorb-light'));
    expect(light, findsNothing);
    final (earlyCenter, earlyRadius) = orbGeometry();
    await tester.pump(const Duration(milliseconds: 720));
    final (arrived, intakeRadius) = orbGeometry();
    expect(
      (arrived - history).distance,
      lessThan((earlyCenter - history).distance * .1),
    );
    expect(intakeRadius, lessThan(earlyRadius * .6));
    expect(tester.getCenter(light), history);
    final bright = tester.widget<Icon>(light).color!.a;
    await tester.pump(const Duration(milliseconds: 165));
    expect(tester.widget<Icon>(light).color!.a, lessThan(bright));
    await tester.pump(
      synastryReportDismissDuration - const Duration(milliseconds: 1115),
    );
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(orb, findsNothing);
    expect(light, findsNothing);
    expect(find.text('合盘报告'), findsNothing);
    expect(find.text('开始合盘').hitTestable(), findsOneWidget);
  });

  testWidgets('history opens immediately with motion enabled', (tester) async {
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(home: SynastryPage(loadPlaces: () async => [_place])),
    );
    final button = find.byTooltip('合盘记录');
    final heading = find.text('合盘记录');
    await tester.tap(button);
    await tester.pump();
    expect(heading.hitTestable(), findsOneWidget);
    final route = ModalRoute.of(tester.element(heading))!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.animation!.status, AnimationStatus.completed);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(button.hitTestable(), findsOneWidget);
  });

  testWidgets('can retry the latest report without entering birth details', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var latestReads = 0;
    final id = 'a' * 64;
    final title = SynastryEdition.romance.archiveTitleForPair(
      'xw211',
      'Ljoslundr',
    );
    final archive = {..._archived(id, '恢复后'), 'title': title};
    final account = await _fixtureAccount((request) {
      return switch (request.url.path) {
        '/account/reading-history/latest' =>
          ++latestReads == 1
              ? _json({'error': 'unavailable'}, 503)
              : _json(archive),
        '/account/reading-history' => _json({
          'entries': [_entry(id, title)],
          'nextCursor': null,
        }),
        final path when path == '/account/reading-history/$id' => _json(
          archive,
        ),
        final path => throw StateError('Unexpected path $path'),
      };
    }, member: true);
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('暂时无法读取已存合盘。'), findsOneWidget);
    await _tap(tester, '重试读取');
    expect(find.text('查看最近报告'), findsNothing);
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    await _tap(tester, 'xw211 & Ljoslundr');
    expect(find.text('恢复后爱情正文'), findsOneWidget);
    await tester.tap(find.byTooltip('分享合盘报告'));
    await tester.pumpAndSettle();
    for (final platform in ['微信好友', '朋友圈', 'QQ好友', 'QQ空间', '微博']) {
      expect(find.text(platform).hitTestable(), findsOneWidget);
    }
    expect(find.text('xw211&Ljoslundr').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('表情包：是人与人之间的关系'), findsOneWidget);
    expect(find.text('爱一个人的眼神是藏不住的').hitTestable(), findsOneWidget);
    final joke = find.textContaining('面包糠呢？');
    await tester.ensureVisible(joke);
    expect(joke.hitTestable(), findsOneWidget);
    final card = find.byKey(const ValueKey('synastry-share-preview'));
    expect(
      tester.getTopLeft(find.text('分享至')).dy - tester.getBottomLeft(card).dy,
      inInclusiveRange(8.0, 38.0),
    );
    expect(find.text('系统分享'), findsNothing);
    expect(find.text('复制预览'), findsNothing);
    expect(find.text('暂时无法读取已存合盘。'), findsNothing);
    expect(latestReads, 2);
  });

  testWidgets(
    'a long report only shows the selected relationships on a narrow page',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final result = Completer<Map<String, String>>();
      final account = await _fixtureAccount(
        (request) {
          if (request.method == 'POST' &&
              request.url.path == '/account/reading-history') {
            final report = (jsonDecode(request.body) as Map)['report'] as Map;
            expect((report['sections'] as List).first['title'], '亲情');
            expect(report['title'], '合盘 · 友情 · Avery & Riley');
            return _json(_entry('a' * 64, '合盘 · 友情 · Avery & Riley'));
          }
          if (request.url.path == '/account/reading-history') {
            return _json({'entries': [], 'nextCursor': null});
          }
          return _json(null);
        },
        share: true,
        member: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [interfaceStringsDelegate],
          home: SynastryPage(
            loadPlaces: () async => [_place],
            account: account,
            calculate: (profile, _) async =>
                _chart(profile.date.utcMidnight.toIso8601String()),
            compare: (_, __, ___) async => _comparison,
            summarize: (_, __, ___) => result.future,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_avatar(SynastrySide.a), findsOneWidget);
      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, 'Enter person A manually');
      expect(find.text('Person A’s birth details'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Avery');
      await _fillProfile(tester, '1990-06-01');
      await _tap(tester, 'Confirm person A’s details');
      await _tapAvatar(tester, SynastrySide.b);
      await _tap(
        tester,
        'I have permission to use person B’s details for this comparison',
      );
      await _tap(tester, 'Add a person');
      expect(find.text('Person B’s birth details'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Riley');
      await _fillProfile(tester, '1992-07-02');
      await _tap(tester, 'Confirm person B’s details');
      await _tap(tester, 'Family');
      await _tap(tester, 'Friendship');
      final start = find.text('Start comparison');
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Compatibility report'), findsOneWidget);
      final panel = tester.getRect(
        find.byKey(const ValueKey('synastry-report-panel')),
      );
      expect(panel, const Rect.fromLTWH(8, 8, 304, 684));
      result.complete({
        'family': 'Family interpretation.',
        'friendship': [
          'Friendship interpretation.',
          ...List.filled(30, '保存在同一份合盘报告中的段落。'),
        ].join('\n\n'),
        'romance': 'Romance interpretation.',
        'collaboration': 'Collaboration interpretation.',
      });
      await tester.pumpAndSettle();

      expect(find.text('Compatibility reading').hitTestable(), findsOneWidget);
      final reading = find.byType(SynastryCurrentReading);
      final friendship = find.descendant(
        of: reading,
        matching: find.text('Friendship'),
      );
      expect(friendship, findsOneWidget);
      expect(
        find.text('Friendship interpretation.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('Family interpretation.', findRichText: true),
        findsOneWidget,
      );
      for (final text in [
        'Romance interpretation.',
        'Collaboration interpretation.',
        'Chart comparison',
        'BaZi · Available',
      ]) {
        expect(find.text(text, findRichText: true), findsNothing);
      }
      expect(
        find.descendant(of: reading, matching: find.byType(ChoiceChip)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await _back(tester);
      await tester.tap(find.byTooltip('Compatibility history'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Avery & Riley');
      expect(
        find.text('Loaded from saved compatibility readings'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'guest edits both profiles, retries the draft and compares locally',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final calculations = <BirthProfile>[];
      final inputs = <Map<String, Object?>>[];
      final cancelledResult = Completer<Map<String, Object?>>();
      var cancelSeen = false;
      var onlineCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: SynastryPage(
            loadPlaces: () async => [_place],
            calculate: (profile, cancel) async {
              calculations.add(profile);
              if (profile.date.day == 3)
                throw const FormatException('bad chart');
              if (profile.date.day == 5) {
                unawaited(cancel.then((_) => cancelSeen = true));
                return cancelledResult.future;
              }
              return _chart(profile.date.utcMidnight.toIso8601String());
            },
            compare: (a, b, _) async {
              inputs.addAll([a, b]);
              return _comparison;
            },
            summarize: (request, _, _) async {
              onlineCalls++;
              return {};
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tapAvatar(tester, SynastrySide.b);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '添加对象'))
            .onPressed,
        isNull,
      );
      await _back(tester);

      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, '手动填写 A 方资料');
      await _fillProfile(tester, '1990-06-01');
      await _tap(tester, '确认A 方资料');
      await _tapAvatar(tester, SynastrySide.a);
      expect(find.text('1990-06-01 09:20 · 杭州市'), findsOneWidget);
      await _back(tester);

      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      await _tap(tester, '添加对象');
      await _fillProfile(tester, '1992-07-02');
      await _tap(tester, '确认B 方资料');
      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '修改 B 方资料');
      expect(
        find.widgetWithText(OutlinedButton, '1992 年 7 月 2 日'),
        findsOneWidget,
      );
      expect(find.widgetWithText(OutlinedButton, '09:20'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, '杭州市'), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '女'))
            .selected,
        isTrue,
      );
      await selectBirthDate(tester, '1992-07-03');
      await _tap(tester, '确认B 方资料');
      expect(find.text('排盘失败，请核对出生资料后重试。'), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, '1992 年 7 月 3 日'),
        findsOneWidget,
      );
      await selectBirthDate(tester, '1992-07-04');
      await _tap(tester, '确认B 方资料');
      await _tapAvatar(tester, SynastrySide.b);
      expect(find.text('1992-07-04 09:20 · 杭州市'), findsOneWidget);
      await _back(tester);

      await _chooseRelationship(tester, '亲情');
      await _tap(tester, '开始合盘');
      expect(inputs.map((input) => input['mode']), [
        'manual_subject',
        'manual_subject',
      ]);
      expect(
        (inputs.last['chart'] as Map)['calculatedAt'],
        '1992-07-04T00:00:00.000Z',
      );
      expect(find.text('双人盘面对照'), findsNothing);
      expect(find.text('八字 · 可用'), findsNothing);
      expect(find.text('登录或进入游客体验后生成解读'), findsOneWidget);
      expect(calculations.map((profile) => profile.date.day), [1, 2, 3, 4]);
      expect(onlineCalls, 0);

      await _back(tester);
      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, '修改 A 方资料');
      await selectBirthDate(tester, '1990-06-05');
      final confirm = find.text('确认A 方资料');
      await tester.ensureVisible(confirm);
      await tester.pump();
      await tester.tap(confirm);
      await tester.pump();
      expect(find.bySemanticsLabel('正在计算盘面'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(cancelSeen, isTrue);
      cancelledResult.complete(_chart('1990-06-05T00:00:00.000Z'));
      await tester.pumpAndSettle();
      await _tapAvatar(tester, SynastrySide.a);
      expect(find.text('1990-06-01 09:20 · 杭州市'), findsOneWidget);
      expect(find.text('1990-06-05 09:20 · 杭州市'), findsNothing);
      await _back(tester);

      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      expect(find.text('1992-07-04 09:20 · 杭州市'), findsNothing);
      expect(find.text('双人盘面对照'), findsNothing);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      await _tap(tester, '添加对象');
      expect(find.widgetWithText(OutlinedButton, '选择出生年月日'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'opens the active guest account archive and keeps interpretation private',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final latest = 'a' * 64;
      final older = 'b' * 64;
      final romance = 'c' * 64;
      final requests = <String>[];
      final contexts = <String?>[];
      final destinations = <AccountDestination>[];
      final account = await _fixtureAccount((request) {
        final path = request.url.path;
        expect(request.method, 'GET');
        expect(request.url.queryParameters['expectedOwnerId'], 'guest-fixture');
        expect(request.url.queryParameters['kind'], 'synastry');
        requests.add(path);
        return switch (path) {
          '/account/reading-history' => _json({
            'entries': [
              _entry(
                latest,
                SynastryEdition.friend.archiveTitleForPair('小满', '林舟'),
              ),
              _entry(
                older,
                SynastryEdition.friend.archiveTitleForPair('若宁', '许川'),
              ),
              _entry(
                romance,
                SynastryEdition.lover.archiveTitleForPair('青禾', '小远'),
              ),
            ],
            'nextCursor': null,
          }),
          '/account/reading-history/latest' => () {
            final context = request.url.queryParameters['contextKey'];
            contexts.add(context);
            return context == null
                ? _json(_archived(latest, '最近'))
                : _json(_archived(older, '匹配'));
          }(),
          _ when path.endsWith(latest) => _json(_archived(latest, '最近')),
          _ when path.endsWith(older) => _json(_archived(older, '早期')),
          _ => throw StateError('Unexpected path $path'),
        };
      });
      expect(account.authorizedSession?.id, 'guest-fixture');
      await tester.pumpWidget(
        MaterialApp(
          builder: _reducedMotion,
          home: AccountSectionLinks(
            open: (destination) async => destinations.add(destination),
            child: SynastryPage(
              loadPlaces: () async => [_place],
              account: account,
              calculate: (profile, _) async =>
                  _chart(profile.date.utcMidnight.toIso8601String()),
              compare: (a, b, _) async => _comparison,
              summarize: (request, isCurrent, cancel) async =>
                  throw StateError('Reading an archive must not send evidence'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('查看最近报告'), findsNothing);
      await tester.tap(find.byTooltip('合盘记录'));
      await tester.pumpAndSettle();
      expect(find.text('合盘记录'), findsOneWidget);
      expect(find.textContaining('小满 & 林舟'), findsOneWidget);
      expect(find.textContaining('青禾 & 小远'), findsOneWidget);
      final first = tester.getTopLeft(find.text('小满 & 林舟'));
      final next = tester.getTopLeft(find.text('若宁 & 许川'));
      expect(first.dy, next.dy);
      expect(first.dx, lessThan(next.dx));

      await _tap(tester, '小满 & 林舟');
      expect(find.text('从合盘存档读取'), findsOneWidget);
      expect(find.text('最近友情正文'), findsOneWidget);
      expect(find.text('读取本人盘面'), findsNothing);
      await _back(tester);

      final categories = find.byKey(
        const PageStorageKey('synastry-history-categories'),
      );
      expect(find.widgetWithText(ChoiceChip, '收藏'), findsNothing);
      await tester.drag(categories, const Offset(-330, 0));
      await tester.pumpAndSettle();
      final romanceFilter = find.widgetWithText(ChoiceChip, '爱情');
      expect(tester.widget<ChoiceChip>(romanceFilter).selected, isTrue);
      expect(find.text('小满 & 林舟').hitTestable(), findsNothing);
      expect(find.text('青禾 & 小远').hitTestable(), findsOneWidget);

      await tester.drag(
        romanceFilter,
        const Offset(-330, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '友情'))
            .selected,
        isTrue,
      );
      expect(find.text('青禾 & 小远').hitTestable(), findsNothing);
      expect(find.text('若宁 & 许川').hitTestable(), findsOneWidget);

      await tester.drag(categories, const Offset(330, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(romanceFilter).selected, isTrue);
      await tester.tap(find.widgetWithText(ChoiceChip, '友情'));
      await tester.pumpAndSettle();
      expect(find.text('青禾 & 小远'), findsNothing);
      await _tap(tester, '若宁 & 许川');
      final collaboration = find.descendant(
        of: find.byKey(const ValueKey('synastry-report-panel')),
        matching: find.widgetWithText(ChoiceChip, '合作'),
      );
      expect(collaboration, findsOneWidget);
      await tester.ensureVisible(collaboration);
      await tester.tap(collaboration);
      await tester.pumpAndSettle();
      expect(find.text('早期合作正文'), findsOneWidget);
      expect(find.text('最近合作正文'), findsNothing);
      expect(
        requests,
        containsAll([
          '/account/reading-history/latest',
          '/account/reading-history',
          '/account/reading-history/$older',
        ]),
      );
      await _back(tester);
      await _back(tester);
      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, '手动填写 A 方资料');
      await _fillProfile(tester, '1990-06-01');
      await _tap(tester, '确认A 方资料');
      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      await _tap(tester, '添加对象');
      await _fillProfile(tester, '1992-07-02');
      await _tap(tester, '确认B 方资料');
      await _chooseRelationship(tester, '亲情');
      await _tap(tester, '开始合盘');
      await _tap(tester, '前往 AI 授权');
      expect(destinations, [accountDestination(AccountSection.aiPermissions)]);
      await _tap(tester, '查看此组合已存解读');
      expect(find.text('从合盘存档读取'), findsOneWidget);
      expect(find.text('匹配亲情正文'), findsOneWidget);
      expect(contexts, [
        null,
        '["1990-06-01T00:00:00.000Z","1992-07-02T00:00:00.000Z"]',
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('confirmed deletion removes a book from search and the shelf', (
    tester,
  ) async {
    final id = 'd' * 64;
    var deleted = false;
    final account = await _fixtureAccount((request) {
      if (request.method == 'DELETE') {
        expect(request.url.path, '/account/reading-history/$id');
        expect(request.url.queryParameters, {
          'expectedOwnerId': 'guest-fixture',
          'kind': 'synastry',
        });
        deleted = true;
        return _json({'deleted': true});
      }
      return _json({
        'entries': [
          if (!deleted)
            _entry(id, SynastryEdition.lover.archiveTitleForPair('青禾', '小远')),
        ],
        'nextCursor': null,
      });
    });
    Future<void> openHistory() async {
      await tester.pumpWidget(
        MaterialApp(
          builder: _reducedMotion,
          home: SynastryPage(
            loadPlaces: () async => [_place],
            account: account,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('合盘记录'));
      await tester.pumpAndSettle();
    }

    final card = find.byKey(ValueKey(id));
    Future<void> menu(String action) async {
      await tester.tap(
        find.descendant(
          of: card.hitTestable(),
          matching: find.byTooltip('合盘记录选项'),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, action);
    }

    await openHistory();
    expect(find.byIcon(Icons.star_border_rounded), findsNothing);
    expect(find.byTooltip('刷新报告'), findsNothing);
    await _tapTarget(tester, find.byTooltip('搜索合盘记录'));
    await tester.enterText(find.byType(TextField), '青禾 小远');
    await tester.pumpAndSettle();
    expect(card.hitTestable(), findsOneWidget);
    await menu('删除合盘记录');
    await _tap(tester, '取消');
    expect(deleted, isFalse);
    expect(card.hitTestable(), findsOneWidget);
    await menu('删除合盘记录');
    await _tap(tester, '删除');
    expect(deleted, isTrue);
    expect(find.text('没有找到匹配的合盘记录。'), findsOneWidget);
    await _back(tester);
    expect(card.hitTestable(), findsNothing);
  });

  testWidgets('a scrolled archive book opens and returns to its own bounds', (
    tester,
  ) async {
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ids = [for (var i = 0; i < 14; i++) i.toRadixString(16) * 64];
    final target = ids[7];
    final account = await _fixtureAccount((request) {
      if (request.url.path.endsWith(target)) {
        return _json(_archived(target, '便签'));
      }
      return _json({
        'entries': [
          for (var i = 0; i < ids.length; i++) _entry(ids[i], '合盘记录 ${i + 1}'),
        ],
        'nextCursor': null,
      });
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.windows),
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    final card = find.byKey(ValueKey(target));
    await tester.drag(
      find.byType(CustomScrollView).hitTestable().first,
      const Offset(0, -270),
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Scrollbar), findsNothing);
    final origin = tester.getRect(card);
    expect(origin.height, greaterThan(origin.width));

    final coverMenu = find.descendant(
      of: card,
      matching: find.byTooltip('合盘记录选项'),
    );
    await tester.tap(coverMenu);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('选择封面照片'), findsOneWidget);
    expect(find.text('设置 A 方头像'), findsNothing);
    expect(find.text('设置 B 方头像'), findsNothing);
    expect(find.text('收藏合盘记录'), findsNothing);
    expect(find.text('删除合盘记录'), findsOneWidget);
    await tester.tapAt(const Offset(5, 6));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final flight = find.byKey(const ValueKey('synastry-archive-card-flight'));
    await tester.tap(card);
    await tester.pump();
    expect(tester.getRect(flight), origin);

    await tester.pump(const Duration(milliseconds: 360));
    final mid = tester.getRect(flight);
    expect(mid.width, inExclusiveRange(origin.width, 374));
    expect(mid.center, isNot(origin.center));
    await tester.pump(synastryArchiveOpenDuration);
    expect(find.text('便签亲情正文').hitTestable(), findsOneWidget);
    final panel = tester.getRect(flight);

    await tester.tap(find.byTooltip('关闭合盘报告'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 290));
    expect(
      tester.getRect(flight).width,
      inExclusiveRange(origin.width, panel.width),
    );
    await tester.pump(const Duration(milliseconds: 285));
    expect(
      tester.getRect(flight).center,
      within(distance: 1, from: origin.center),
    );
    await tester.pump(synastryArchiveCloseDuration);
    await tester.pump();
    expect(flight, findsNothing);
    expect(tester.getRect(card), origin);
    expect(card.hitTestable(), findsOneWidget);
  });

  testWidgets('searches all saved reports and retries an older cursor', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final cursor = 'd' * 64;
    final older = 'e' * 64;
    final cursors = <String?>[];
    var olderReads = 0;
    final account = await _fixtureAccount((request) {
      expect(request.url.queryParameters['expectedOwnerId'], 'guest-fixture');
      expect(request.url.queryParameters['kind'], 'synastry');
      final path = request.url.path;
      if (path == '/account/reading-history/latest') return _json({}, 404);
      if (path.endsWith(older)) {
        olderReads++;
        return _json(_archived(older, '第二页'));
      }
      expect(path, '/account/reading-history');
      final before = request.url.queryParameters['before'];
      cursors.add(before);
      if (before == null) {
        return _json({
          'entries': [
            _entry('a' * 64, '第一页第一篇'),
            _entry('b' * 64, '第一页第二篇'),
            _entry('c' * 64, '第一页第三篇'),
            _entry(cursor, '第一页第四篇'),
          ],
          'nextCursor': cursor,
        });
      }
      expect(before, cursor);
      if (cursors.length == 2) return _json({}, 503);
      return _json({
        'entries': [_entry(older, '第二页合盘')],
        'nextCursor': null,
      });
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: _reducedMotion,
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    expect(find.text('第一页第一篇'), findsOneWidget);
    final first = tester.getTopLeft(find.text('第一页第一篇'));
    final next = tester.getTopLeft(find.text('第一页第二篇'));
    expect(first.dy, next.dy);
    expect(first.dx, lessThan(next.dx));
    expect(cursors, [null]);

    await _tapTarget(tester, find.byTooltip('搜索合盘记录'));
    expect(cursors, [null]);
    await tester.enterText(find.byType(TextField), '第二页');
    await tester.pumpAndSettle();
    expect(cursors, [null, cursor]);
    expect(find.text('暂时无法读取报告列表。'), findsOneWidget);
    expect(find.text('第一页第一篇'), findsNothing);
    await _tap(tester, '加载更多');
    expect(cursors, [null, cursor, cursor]);

    await _tap(tester, '第二页合盘');
    expect(find.text('第二页亲情正文'), findsOneWidget);
    expect(olderReads, 1);
    expect(cursors, [null, cursor, cursor]);

    await _back(tester);
    expect(find.text('第二页合盘'), findsOneWidget);
    expect(cursors, [null, cursor, cursor]);
    await tester.enterText(find.byType(TextField), '不存在的姓名');
    await tester.pumpAndSettle();
    expect(find.text('没有找到匹配的合盘记录。'), findsOneWidget);
    expect(find.text('第二页合盘'), findsNothing);
    await _tapTarget(tester, find.byTooltip('清空搜索'));
    expect(find.text('第一页第一篇'), findsOneWidget);
    await _back(tester);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('第一页第一篇'), findsOneWidget);
    expect(cursors, [null, cursor, cursor]);
    expect(tester.takeException(), isNull);
  });

  for (final kind in [
    'B-side consent',
    'AI authorization',
    'archived A account session',
  ]) {
    final revokeAi = kind == 'AI authorization';
    final archiveA = kind == 'archived A account session';
    test('withdrawing $kind aborts the actual model request', () async {
      final requestArrived = Completer<void>();
      final disconnected = Completer<void>();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      Socket? connection;
      addTearDown(() async {
        connection?.destroy();
        await server.close(force: true);
      });
      server.listen((request) async {
        expect(request.method, 'POST');
        expect(request.uri.path, '/synastry/summary');
        expect(
          jsonDecode(await utf8.decoder.bind(request).join()),
          _comparison['summaryRequest'],
        );
        final socket = await request.response.detachSocket(writeHeaders: false);
        connection = socket;
        socket.listen(
          (_) {},
          onDone: () => disconnected.complete(),
          onError: (Object _) {
            if (!disconnected.isCompleted) disconnected.complete();
          },
          cancelOnError: true,
        );
        requestArrived.complete();
      });
      final account = await _fixtureAccount(
        (request) {
          expect(request.method, 'GET');
          return switch (request.url.path) {
            '/account/synastry-chart-snapshots/latest' when archiveA => _json(
              _snapshot(_ownedChart()),
            ),
            '/account/reading-history/latest' => _json(null),
            _ => fail('Unexpected archive request: $request'),
          };
        },
        share: true,
        member: archiveA,
      );
      final controller = SynastryPageController(
        account: account,
        calculate: (profile, _) async =>
            _chart(profile.date.utcMidnight.toIso8601String()),
        compare: (a, b, _) async => _comparison,
        summarize: configureSynastrySummary(
          value: Uri.http('127.0.0.1:' + server.port.toString()).toString(),
        ),
      );
      addTearDown(controller.dispose);
      await _prepareComparison(controller, archiveA: archiveA);
      final response = HttpOverrides.runWithHttpOverrides(
        controller.generateSummary,
        _LoopbackHttpOverrides(),
      );
      await requestArrived.future.timeout(const Duration(seconds: 5));
      if (revokeAi) {
        await account.choose(account.catalog!.ai, _permission, false);
      } else if (archiveA) {
        await account.signOut();
      } else {
        controller.confirmConsent(false);
      }
      await disconnected.future.timeout(const Duration(seconds: 5));
      await response;
      expect(controller.report, isNull);
      expect(controller.needsSave, isFalse);
      expect(controller.busy, isFalse);
      if (revokeAi) {
        expect(controller.result, _comparison);
        expect(controller.needsPermission, isTrue);
      } else if (archiveA) {
        expect(account.authorizedSession, isNull);
      } else {
        expect(controller.b, isNull);
        expect(controller.result, isNull);
      }
    });
  }

  test(
    'reloading archived A discards stale data and rejects invalid projections',
    () async {
      var response = _json(_snapshot(_ownedChart()));
      final account = await _fixtureAccount((request) {
        expect(request.url.path, '/account/synastry-chart-snapshots/latest');
        expect(request.url.queryParameters, {
          'expectedOwnerId': 'member-fixture',
        });
        return response;
      }, member: true);
      var comparisons = 0;
      final controller = SynastryPageController(
        account: account,
        calculate: (profile, _) async =>
            _chart(profile.date.utcMidnight.toIso8601String()),
        compare: (a, b, _) async {
          comparisons++;
          expect(a['mode'], 'account_owner');
          expect(a['chart'], _ownedChart());
          return _comparison;
        },
      );
      addTearDown(controller.dispose);

      await _prepareComparison(controller, archiveA: true);
      expect(controller.ownChartStatus, OwnSynastryChartStatus.available);
      response = _json({}, 403);
      final refresh = controller.readOwnChart();
      expect(controller.a, isNull);
      expect(controller.result, isNull);
      await refresh;
      expect(controller.ownChartStatus, OwnSynastryChartStatus.failed);
      expect(controller.canCompare, isFalse);
      expect(controller.aFromArchive, isFalse);
      expect(controller.b, isNotNull);

      response = _json(_snapshot({..._ownedChart(), 'snapshotId': 'b' * 64}));
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.failed);
      expect(controller.canCompare, isFalse);

      response = _json({
        'status': 'missing_snapshot',
        'archiveId': 'a' * 64,
        'calculatedAt': '2026-10-20T09:00:00.000Z',
      });
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.missingSnapshot);
      expect(controller.a, isNull);

      response = _json(_snapshot({..._ownedChart(), 'timeKnown': false}));
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.unknownTime);
      expect(controller.a, isNull);
      expect(comparisons, 1);

      response = _json(_snapshot(_ownedChart()));
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.available);
      expect(controller.canCompare, isTrue);
    },
  );

  test('an unknown chart version cannot open or generate a report', () async {
    final account = await _fixtureAccount(
      (request) => throw StateError('Unexpected archive request'),
      share: true,
    );
    final controller = SynastryPageController(
      account: account,
      calculate: (profile, _) async => _chart('not-a-date'),
      compare: (a, b, _) async => _comparison,
      summarize: (_, _, _) async => throw StateError('Unexpected model call'),
    );
    addTearDown(controller.dispose);
    await _prepareComparison(controller);
    await controller.restoreComparedReport();
    expect(controller.report, isNull);
    expect(controller.message, '暂时无法确认双方盘面版本，请重新排盘。');
    await controller.generateSummary();
    expect(controller.report, isNull);
    expect(controller.message, '暂时无法确认双方盘面版本，请重新排盘。');
  });
}

const _permission = 'synastry.cloud_interpretation';

class _LoopbackHttpOverrides extends HttpOverrides {}

Future<AccountController> _fixtureAccount(
  FutureOr<http.Response> Function(http.Request) readArchives, {
  bool share = false,
  bool member = false,
}) async {
  Map<String, Object?> agreements(bool shared) => {
    'requiredAccepted': true,
    'permissions': {
      for (final purpose in aiPurposes.keys)
        purpose: shared && purpose == _permission,
    },
  };
  final api = AccountApi(
    JsonHttpClient(
      base: Uri.https('fixture.invalid'),
      client: MockClient(
        (request) async => switch (request.url.path) {
          '/account/session' =>
            member
                ? _json({
                    'user': {'id': 'member-fixture', 'displayName': '测试会员'},
                  })
                : _json({}, 401),
          '/account/auth/logout' => http.Response('', 204),
          '/account/auth/guest' => _json({
            'id': 'guest-fixture',
            'expiresAt': 4102444800000,
          }),
          '/account/auth/capabilities' => _json({}),
          '/account/agreements/catalog' => _json({
            'documents': [
              for (final id in ['privacy', 'terms', 'ai'])
                {
                  'id': id,
                  'title': id,
                  'version': '1',
                  'hash': 'sha',
                  'state': 'preview',
                  'sections': [],
                },
            ],
          }),
          '/account/agreements' => _json(agreements(share)),
          '/account/agreements/permission' => _json(agreements(false)),
          final path
              when path.startsWith('/account/reading-history') ||
                  path.startsWith('/social/') ||
                  path == '/account/synastry-chart-snapshots/latest' =>
            readArchives(request),
          final path => throw StateError('Unexpected path $path'),
        },
      ),
    ),
  );
  final account = AccountController(api, AgreementsApi(api));
  addTearDown(account.dispose);
  await account.initialize();
  return account;
}

Future<void> _prepareComparison(
  SynastryPageController controller, {
  bool archiveA = false,
}) async {
  BirthProfile profile(int day) => BirthProfile(
    date: BirthDate(1990, 6, day),
    time: const BirthTime(hour: 9, minute: 20),
    place: _place,
    gender: BirthGender.female,
  );
  controller.confirmConsent(true);
  if (archiveA) {
    await controller.readOwnChart();
    expect(controller.aFromArchive, isTrue);
  } else {
    expect(await controller.setManual(SynastrySide.a, profile(1)), isTrue);
  }
  expect(await controller.setManual(SynastrySide.b, profile(2)), isTrue);
  await controller.compareCharts();
  expect(controller.result, _comparison);
}

const _comparison = <String, Object?>{
  'comparison': {
    'sections': [
      {
        'system': 'bazi',
        'coverage': 'complete',
        'evidence': [
          {'observation': '八字真实对照事实'},
        ],
      },
    ],
  },
  'summaryRequest': {'rulesVersion': 'fixture', 'facts': []},
};

Map<String, Object?> _chart(String calculatedAt) => {
  'calculatedAt': calculatedAt,
  'bazi': {'status': 'complete'},
  'ziwei': {'status': 'complete'},
  'western': {'status': 'complete'},
};

Map<String, Object?> _ownedChart() => {
  ..._chart('2026-10-20T09:00:00.000Z'),
  'schemaVersion': 1,
  'snapshotId': 'a' * 64,
  'archiveId': 'a' * 64,
  'timeKnown': true,
  'ziwei': {'status': 'unavailable', 'reason': 'calculation_failed'},
};

Map<String, Object?> _snapshot(Map<String, Object?> chart) => {
  'status': 'available',
  'snapshot': chart,
};

Map<String, Object?> _entry(String id, String title) => {
  'id': id,
  'title': title,
  'calculatedAt': '2026-10-20T09:00:00.000Z',
  'savedAt': 1792490400000,
  'kind': 'synastry',
};

Map<String, Object?> _archived(String id, String prefix) => {
  ..._entry(id, '${prefix}合盘'),
  'report': {
    'version': 1,
    'kind': 'synastry',
    'sections': [
      for (final label in ['亲情', '友情', '爱情', '合作'])
        {'title': label, 'body': '$prefix${label}正文'},
    ],
  },
};

http.Response _json(Object? value, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(value)),
  status,
  headers: {'Content-Type': 'application/json; charset=utf-8'},
);

Future<void> _fillProfile(WidgetTester tester, String date) async {
  await selectBirthDate(tester, date);
  final timePicker = tester.element(find.byKey(const ValueKey('选择出生时间')));
  final method = timePicker.uiLabel('知道精确出生时间');
  await openBirthPicker(tester, '选择出生时间');
  await _tap(tester, method);
  await scrollBirthWheel(tester, 0, 9);
  await scrollBirthWheel(tester, 1, 20);
  await confirmBirthPicker(tester);
  await openBirthPicker(tester, '选择出生地点');
  final context = tester.element(find.byType(TextField).last);
  final search = find.widgetWithText(TextField, context.uiLabel('搜索城市'));
  await tester.enterText(search, '杭州');
  await tester.pumpAndSettle();
  await _tap(tester, '杭州市');
  final gender = context.uiLabel('女');
  await confirmBirthPicker(tester);
  await _tap(tester, gender);
}

(Offset, double) _orbCircle(CustomPainter painter, Size size, int index) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  final circle = canvas.invocations
      .map((call) => call.invocation)
      .where((call) => call.memberName == #drawCircle)
      .elementAt(4 + index)
      .positionalArguments;
  return (circle[0] as Offset, circle[1] as double);
}

Finder _avatar(SynastrySide side) => find
    .descendant(
      of: find.byType(SynastryPairHeader),
      matching: find.byType(InkWell),
    )
    .at(side.index);

Future<void> _tapAvatar(WidgetTester tester, SynastrySide side) =>
    _tapTarget(tester, _avatar(side));

Future<void> _tap(WidgetTester tester, String label) =>
    _tapTarget(tester, find.text(label));

Future<void> _chooseRelationship(WidgetTester tester, String label) =>
    _tap(tester, label);

Future<void> _tapTarget(WidgetTester tester, Finder found) async {
  if (found.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      found,
      180,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(found);
  await tester.pumpAndSettle();
  await tester.tap(found);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);
