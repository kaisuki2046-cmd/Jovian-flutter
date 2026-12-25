import 'package:material_ui/material_ui.dart';

import '../../../ui/popup_close_button.dart';
import '../../../ui/glass_popup.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../account/account.dart';

Future<void> showSynastryShareSheet(
  BuildContext context, {
  required AccountController? account,
  required ValueGetter<bool> previewAvailable,
  required ValueGetter<String?> readPair,
  required Listenable changes,
}) {
  final scope = account?.authorizedSession?.scope;
  return showGlassSheet<void>(
    contentPadding: popupHeaderInsets,
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (context) => SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: .90,
        child: _ShareSheet(
          changes: Listenable.merge([changes, account]),
          readPair: () {
            if (account?.sessionChanging == true ||
                account?.authorizedSession?.scope != scope ||
                !previewAvailable()) {
              return null;
            }
            return readPair()?.replaceFirst(' & ', '&') ??
                '${context.uiLabel('A 方')}&${context.uiLabel('B 方')}';
          },
        ),
      ),
    ),
  );
}

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({required this.changes, required this.readPair});

  final Listenable changes;
  final ValueGetter<String?> readPair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: LayoutBuilder(
              builder: (context, bounds) => ListenableBuilder(
                listenable: changes,
                builder: (context, _) => SingleChildScrollView(
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: switch (readPair()) {
                          final String pair => ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: (bounds.maxHeight - 8).clamp(
                                0.0,
                                double.infinity,
                              ),
                            ),
                            child: _PreviewCard(
                              pair: pair,
                              imageSize: (bounds.maxHeight * .46).clamp(
                                130.0,
                                256.0,
                              ),
                            ),
                          ),
                          null => const Padding(
                            padding: EdgeInsets.all(48),
                            child: UiText(
                              '合盘报告暂不可用。',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        },
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: PopupCloseButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              spacing: 12,
              children: [
                PopupHeading(
                  Icons.ios_share_rounded,
                  UiText(
                    '分享至',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const _ShareTargets(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ShareTargets extends StatelessWidget {
  const _ShareTargets();

  static const _targets = [
    (name: '微信好友', color: Color(0xff08b966), icon: Icons.forum_rounded),
    (name: '朋友圈', color: Color(0xff6fbe24), icon: Icons.camera_rounded),
    (name: 'QQ好友', color: Color(0xff16a8d8), icon: null),
    (name: 'QQ空间', color: Color(0xffefab12), icon: Icons.star_rounded),
    (name: '微博', color: Color(0xffe73c34), icon: Icons.rss_feed_rounded),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final tileWidth = (bounds.maxWidth / _targets.length).clamp(
        56.0,
        double.infinity,
      );
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final target in _targets)
              Semantics(
                label: context.uiLabel(target.name),
                button: true,
                enabled: false,
                excludeSemantics: true,
                child: SizedBox(
                  width: tileWidth,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      spacing: 7,
                      children: [
                        CircleAvatar(
                          radius: 23,
                          backgroundColor: target.color,
                          foregroundColor: Colors.white,
                          child: target.icon == null
                              ? const Text(
                                  'QQ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : JovianIcon(target.icon, size: 26),
                        ),
                        UiText(
                          target.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.pair, required this.imageSize});

  static const _joke =
      '我们之间到底是不是可以吃醋的关系，如果不可以，那吃点酱油呢？芥末呢？蛋黄酱呢？番茄酱呢？沙拉酱呢？'
      '白砂糖呢？黄豆粉呢？芝麻粉呢？抹茶粉呢？可可粉呢？烧烤酱呢？果酱呢？蛋挞液呢？鸡蛋液呢？面包糠呢？';

  final String pair;
  final double imageSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? const Color(0xfff7eef8) : const Color(0xff282339);
    final paper = dark ? const Color(0xff282436) : const Color(0xfffffcf9);
    return DecoratedBox(
      key: const ValueKey('synastry-share-preview'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff2c405b), Color(0xff3c3552), Color(0xff4a3941)]
              : const [Color(0xffdceafb), Color(0xffeee5f5), Color(0xfffaeade)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 14,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                pair,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: imageSize),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: paper,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff30213d).withValues(alpha: .16),
                        blurRadius: 16,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.asset(
                          'src/features/synastry/assets/share-relationship-meme.png',
                          fit: BoxFit.cover,
                          semanticLabel: context.uiLabel('表情包：是人与人之间的关系'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            UiText(
              '爱一个人的眼神是藏不住的',
              textAlign: TextAlign.start,
              style: theme.textTheme.titleMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: paper.withValues(alpha: .75),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: UiText(
                  _joke,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: ink,
                    height: 1.55,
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
