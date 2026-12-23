import 'dart:async';
import 'dart:math' as math;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'ritual/tarot_deck.dart';
import 'ritual/tarot_foil.dart';

const _guidePositions = ['现状', '关键影响', '趋势'];

class TarotTurningCard extends StatefulWidget {
  const TarotTurningCard({
    super.key,
    required this.card,
    required this.revealed,
    required this.reducedMotion,
    this.animateBack = false,
    this.cool = false,
  });

  final TarotDrawnCard card;
  final bool revealed, reducedMotion, animateBack, cool;

  @override
  State<TarotTurningCard> createState() => _TarotTurningCardState();
}

class _TarotTurningCardState extends State<TarotTurningCard> {
  String? _prepared;
  void _prepare() {
    final id = widget.card.face.card.id;
    if (widget.revealed || id == _prepared) return;
    _prepared = id;
    // Decode only the chosen illustrations, ahead of the edge-on frame.
    unawaited(precacheImage(TarotFaceArt.imageFor(id), context));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _prepare();
  }

  @override
  void didUpdateWidget(TarotTurningCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _prepare();
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    shape: const TarotCardShape(),
    clipBehavior: Clip.antiAlias,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: widget.revealed ? 1 : 0),
      duration: widget.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 405),
      curve: const Cubic(.38, .02, .24, 1),
      builder: (context, progress, _) {
        final turned = progress >= .5;
        final card = widget.card;
        final turn = (turned ? progress - 1 : progress) * math.pi;
        final tilt = math.sin(turn).abs();
        final cool =
            widget.cool && Theme.of(context).brightness == Brightness.light;
        final surface = turned
            ? RotatedBox(
                quarterTurns: card.face.orientation == TarotOrientation.reversed
                    ? 2
                    : 0,
                child: TarotFaceArt(cardId: card.face.card.id),
              )
            : TarotFoilBack(
                cool: widget.cool,
                active: widget.animateBack && !widget.reducedMotion,
              );

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .0018)
            ..rotateY(turn),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              gradient: tilt < .001
                  ? null
                  : LinearGradient(
                      begin: turned
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      end: turned
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      colors: [
                        const Color(0xff170f22).withValues(alpha: .44 * tilt),
                        const Color(0xff170f22).withValues(alpha: .12 * tilt),
                        (cool
                                ? const Color(0xffe1e5ff)
                                : const Color(0xfffae5b0))
                            .withValues(alpha: .22 * tilt),
                      ],
                      stops: const [0, .75, 1],
                    ),
            ),
            child: surface,
          ),
        );
      },
    ),
  );
}

class TarotGrid extends StatelessWidget {
  const TarotGrid({
    super.key,
    required this.slotCount,
    required this.selectedSlots,
    required this.choose,
    this.busy = false,
  });

  final int slotCount;
  final List<int> selectedSlots;
  final ValueChanged<int> choose;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Text('已选 ${selectedSlots.length} / 3 张 · 现状、关键影响、趋势'),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 6.0;
            final columns = ((constraints.maxWidth + gap) / (44 + gap))
                .floor()
                .clamp(1, 9);
            return GridView.builder(
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: gap,
                mainAxisSpacing: gap,
                childAspectRatio: tarotAspectRatio,
              ),
              itemCount: slotCount,
              itemBuilder: (context, slot) {
                final position = selectedSlots.indexOf(slot);
                final selected = position >= 0;
                final tap = selected || busy ? null : () => choose(slot);
                return Semantics(
                  key: ValueKey('tarot-slot-$slot'),
                  button: true,
                  selected: selected,
                  enabled: tap != null,
                  label:
                      '第 ${slot + 1} 张牌'
                      '${selected ? '，已选为${_guidePositions[position]}' : ''}',
                  onTap: tap,
                  excludeSemantics: true,
                  child: Material(
                    color: color.secondaryContainer,
                    borderRadius: BorderRadius.circular(5),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const TarotBackArt(),
                        Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            onTap: tap,
                            excludeFromSemantics: true,
                            child: selected
                                ? Center(
                                    child: CircleAvatar(
                                      radius: 11,
                                      backgroundColor: color.primaryContainer,
                                      foregroundColor: color.onPrimaryContainer,
                                      child: Text('${position + 1}'),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class TarotReveal extends StatelessWidget {
  const TarotReveal({super.key, required this.draw});

  final TarotDraw draw;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final card in draw.cards)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  UiText(
                    _guidePositions[card.position.index],
                    textAlign: TextAlign.center,
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  AspectRatio(
                    aspectRatio: tarotAspectRatio,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: RotatedBox(
                        quarterTurns:
                            card.face.orientation == TarotOrientation.reversed
                            ? 2
                            : 0,
                        child: TarotFaceArt(cardId: card.face.card.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(card.face.card.name, textAlign: TextAlign.center),
                  UiText(
                    card.face.orientation == TarotOrientation.reversed
                        ? '逆位'
                        : '正位',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
