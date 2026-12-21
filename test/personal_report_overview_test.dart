import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';
import '../src/ui/report_glass_surface.dart';
import '../src/ui/theme.dart';

void main() {
  for (final mode in Brightness.values) {
    testWidgets('命理综述的章节使用主界面的背景、标签和卡片宽度 ${mode.name}', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final theme = jovianTheme(mode);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: PersonalReportPage(account: null, embedded: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final reader = find.byKey(
        const ValueKey('personal-report-chapter-reader'),
      );
      final mainTag = tester.widget<Text>(find.text('比肩 40%').first).style!;
      for (final title in ['我的命盘综述', '我的性格内核', '我的天赋与优势']) {
        final cover = find.text(title);
        await tester.ensureVisible(cover);
        await tester.pumpAndSettle();
        final width = tester
            .getSize(
              find
                  .ancestor(
                    of: cover,
                    matching: find.byType(ReportGlassSurface),
                  )
                  .first,
            )
            .width;
        await tester.tap(cover);
        await tester.pumpAndSettle();
        expect(reader, findsOneWidget);
        final page = tester.widget<Scaffold>(
          find.ancestor(of: reader, matching: find.byType(Scaffold)).first,
        );
        expect(page.backgroundColor, reportBackground(theme.colorScheme));
        final glass = find
            .descendant(of: reader, matching: find.byType(ReportGlassSurface))
            .first;
        expect(tester.widget<ReportGlassSurface>(glass).translucent, isTrue);
        expect(tester.getSize(glass).width, width);
        final tag = tester
            .widget<Text>(
              find.descendant(of: reader, matching: find.text('综述')),
            )
            .style!;
        expect(tag.fontSize, mainTag.fontSize);
        expect(tag.color, mainTag.color);
        await tester.drag(reader, const Offset(0, -200));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(reader, findsNothing);
        expect(cover, findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
