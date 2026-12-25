import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/popup_close_button.dart';
import '../../../ui/interface_language.dart';
import 'jelly_assistant.dart';
import 'jelly_outfit.dart';

part 'jelly_zodiac_gallery.dart';

class JellyWardrobe extends StatefulWidget {
  const JellyWardrobe({super.key, required this.child, this.sunSign});
  final Widget child;
  final String? sunSign;

  static JellyOutfit of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Look>()?.outfit ?? plainJelly;

  static Future<void> open(BuildContext context) async {
    final owner = context.findAncestorStateOfType<_JellyWardrobeState>();
    if (owner == null) return;
    FocusScope.of(context).unfocus();
    await owner.ready;
    if (!context.mounted || !owner.mounted) return;
    final choice = await showModalBottomSheet<JellyOutfit>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 480),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (_) => ValueListenableBuilder<JellyEars?>(
        valueListenable: owner.gift,
        builder: (_, gift, _) =>
            _FittingRoom(initial: owner.visible, gift: gift),
      ),
    );
    if (choice != null && owner.mounted) await owner.apply(choice);
  }

  @override
  State<JellyWardrobe> createState() => _JellyWardrobeState();
}

class _Look extends InheritedWidget {
  const _Look(this.outfit, {required super.child});
  final JellyOutfit outfit;
  @override
  bool updateShouldNotify(_Look old) => old.outfit != outfit;
}

class _JellyWardrobeState extends State<JellyWardrobe> {
  static const store = FlutterSecureStorage();
  static const key = 'jovian.guide.outfit.v1';
  JellyOutfit look = plainJelly;
  JellyEars? get currentGift => JellyEars.forSun(widget.sunSign);
  late final gift = ValueNotifier(currentGift);
  JellyOutfit get visible => look.ears.sign == null || look.ears == currentGift
      ? look
      : look.withEars(JellyEars.none);
  late final Future<void> ready;

  @override
  void didUpdateWidget(covariant JellyWardrobe oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The open fitting room lives in the navigator's overlay, outside this build.
    if (oldWidget.sunSign != widget.sunSign) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) gift.value = currentGift;
      });
    }
  }

  @override
  void dispose() {
    gift.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    ready = restore();
  }

  Future<void> restore() async {
    try {
      final parts = (await store.read(key: key))?.split('/');
      if (!mounted || parts == null || parts.length < 2 || parts.length > 4)
        return;
      // Earlier releases stored the zodiac name in the hat field.
      final legacy = JellyEars.zodiac
          .where((e) => e.name == parts[1])
          .firstOrNull;
      final saved = (
        clothes: JellyClothes.values.byName(parts.first),
        hat: legacy == null ? JellyHat.values.byName(parts[1]) : JellyHat.none,
        tone: parts.length == 4
            ? JellyTone.values.byName(parts[3])
            : JellyTone.original,
        ears:
            legacy ??
            (parts.length >= 3
                ? JellyEars.values.byName(
                    parts[2] == 'mouse' ? 'wings' : parts[2],
                  )
                : JellyEars.none),
      );
      setState(() => look = saved);
    } catch (_) {
      // A missing storage provider or an unknown outfit leaves the default look.
    }
  }

  Future<void> apply(JellyOutfit choice) async {
    if (choice.ears.sign != null && choice.ears != currentGift) return;
    setState(() => look = choice);
    try {
      await store.write(
        key: key,
        value:
            '${choice.clothes.name}/${choice.hat.name}/${choice.ears.name}/${choice.tone.name}',
      );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(context.uiLabel('已换装，无法保存到本机'))),
        );
    }
  }

  @override
  Widget build(BuildContext context) => _Look(visible, child: widget.child);
}

class _FittingRoom extends StatefulWidget {
  const _FittingRoom({required this.initial, required this.gift});
  final JellyOutfit initial;
  final JellyEars? gift;
  @override
  State<_FittingRoom> createState() => _FittingRoomState();
}

class _FittingRoomState extends State<_FittingRoom> {
  late JellyOutfit draft = widget.initial;
  bool gallery = false;

  @override
  void didUpdateWidget(_FittingRoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gift == widget.gift) return;
    if (draft == oldWidget.initial) draft = widget.initial;
    if (draft.ears.sign != null && draft.ears != widget.gift) {
      draft = draft.withEars(JellyEars.none);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (gallery) {
      return _ZodiacGallery(
        draft: draft,
        gift: widget.gift,
        onBack: () => setState(() => gallery = false),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final h = MediaQuery.sizeOf(context).height;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? const [Color(0xff24243c), Color(0xff40304a)]
                      : const [
                          Color(0xffe0f4ff),
                          Color(0xfff1edff),
                          Color(0xffffe9f1),
                        ],
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 6, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              context.uiLabel('衣橱'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        _ZodiacEntry(
                          gift: widget.gift,
                          onTap: () => setState(() => gallery = true),
                        ),
                        CloseButton(style: PopupCloseButton.style),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: (h - 506).clamp(116.0, 244.0),
                    child: JellyAssistant(outfit: draft, ambientMotion: false),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row(
                    '衣服',
                    const ['原样', '云朵裙', '星空斗篷', '莓果围巾', '圣诞裙', '女仆上衣', '黄色雨衣'],
                    [
                      for (final v in JellyClothes.values)
                        (
                          clothes: v,
                          hat: JellyHat.none,
                          tone: JellyTone.original,
                          ears: JellyEars.none,
                        ),
                    ],
                    draft.clothes.index,
                    (i) => draft = (
                      clothes: JellyClothes.values[i],
                      hat: draft.hat,
                      tone: draft.tone,
                      ears: draft.ears,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _row(
                    '头饰',
                    const ['不戴', '蝴蝶结', '小皇冠', '嫩芽', '圣诞帽', '眼镜'],
                    [
                      for (final v in JellyHat.values)
                        (
                          clothes: JellyClothes.none,
                          hat: v,
                          tone: JellyTone.original,
                          ears: JellyEars.none,
                        ),
                    ],
                    draft.hat.index,
                    (i) => draft = (
                      clothes: draft.clothes,
                      hat: JellyHat.values[i],
                      tone: draft.tone,
                      ears: draft.ears,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _row(
                    '耳机装饰',
                    const ['原装', '天使翅膀', '卷羊角', '樱桃海豹', '糖果鹿', '冬青铃', '蕾丝边'],
                    [
                      for (final v in JellyEars.regular)
                        (
                          clothes: JellyClothes.none,
                          hat: JellyHat.none,
                          tone: JellyTone.original,
                          ears: v,
                        ),
                    ],
                    JellyEars.regular.indexOf(draft.ears),
                    (i) => draft = draft.withEars(JellyEars.regular[i]),
                    extraLabel: draft.ears.sign,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.uiLabel('耳机配色'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final tone in JellyTone.values)
                        IconButton(
                          constraints: const BoxConstraints.tightFor(
                            width: 42,
                            height: 42,
                          ),
                          padding: EdgeInsets.zero,
                          tooltip: context.uiLabel(tone.label),
                          isSelected: draft.tone == tone,
                          onPressed: () => setState(
                            () => draft = (
                              clothes: draft.clothes,
                              hat: draft.hat,
                              ears: draft.ears,
                              tone: tone,
                            ),
                          ),
                          icon: Container(
                            width: 27,
                            height: 27,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [tone.lining, tone.band, tone.color],
                              ),
                            ),
                            child: draft.tone == tone
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 19,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => setState(() => draft = plainJelly),
                        child: Text(context.uiLabel('恢复默认')),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 46),
                            backgroundColor: dark
                                ? colors.primary
                                : const Color(0xff6c63ac),
                            foregroundColor: dark
                                ? colors.onPrimary
                                : Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context, draft),
                          child: Text(context.uiLabel('保存装扮')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String title,
    List<String> labels,
    List<JellyOutfit> items,
    int selected,
    ValueChanged<int> select, {
    String? extraLabel,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? const Color(0xffc8bfff) : const Color(0xff7264b6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              context.uiLabel(title),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (extraLabel != null) ...[
              const SizedBox(width: 8),
              Text(
                context.uiLabel(extraLabel),
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 7),
              Expanded(
                child: Semantics(
                  selected: i == selected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => setState(() => select(i)),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: i == selected
                            ? accent.withValues(alpha: .14)
                            : accent.withValues(alpha: .055),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: i == selected ? accent : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 7,
                          horizontal: 3,
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 34,
                              width: 54,
                              child: i == 0
                                  ? Icon(
                                      Icons.block_rounded,
                                      size: 21,
                                      color: accent,
                                    )
                                  : CustomPaint(
                                      painter: JellyOutfitPainter(
                                        items[i],
                                        crop: items[i].ears == JellyEars.holly
                                            ? const Rect.fromLTRB(
                                                230,
                                                20,
                                                410,
                                                190,
                                              )
                                            : items[i].ears == JellyEars.wings
                                            ? const Rect.fromLTRB(
                                                175,
                                                12,
                                                465,
                                                221,
                                              )
                                            : items[i].ears != JellyEars.none
                                            ? const Rect.fromLTRB(
                                                23,
                                                -8,
                                                617,
                                                237,
                                              )
                                            : switch (items[i].hat) {
                                                JellyHat.none
                                                    when items[i].clothes ==
                                                        JellyClothes.raincoat =>
                                                  const Rect.fromLTRB(
                                                    20,
                                                    70,
                                                    620,
                                                    564,
                                                  ),
                                                JellyHat.none
                                                    when items[i].clothes ==
                                                            JellyClothes
                                                                .christmas ||
                                                        items[i].clothes ==
                                                            JellyClothes.maid =>
                                                  const Rect.fromLTRB(
                                                    55,
                                                    390,
                                                    585,
                                                    658,
                                                  ),
                                                JellyHat.none =>
                                                  const Rect.fromLTRB(
                                                    118,
                                                    424,
                                                    522,
                                                    644,
                                                  ),
                                                JellyHat.glasses =>
                                                  const Rect.fromLTRB(
                                                    108,
                                                    310,
                                                    532,
                                                    470,
                                                  ),
                                                JellyHat.santa =>
                                                  const Rect.fromLTRB(
                                                    39,
                                                    0,
                                                    610,
                                                    293,
                                                  ),
                                                JellyHat.crown =>
                                                  const Rect.fromLTRB(
                                                    288,
                                                    95,
                                                    464,
                                                    231,
                                                  ),
                                                JellyHat.bow =>
                                                  const Rect.fromLTRB(
                                                    322,
                                                    111,
                                                    486,
                                                    251,
                                                  ),
                                                _ => const Rect.fromLTRB(
                                                  238,
                                                  92,
                                                  402,
                                                  202,
                                                ),
                                              },
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                context.uiLabel(labels[i]),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: i == selected ? accent : null,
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
            ],
          ],
        ),
      ],
    );
  }
}
