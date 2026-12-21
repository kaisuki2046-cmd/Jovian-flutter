import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/synastry_object.dart';
import 'synastry_night_scene.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;

part 'synastry_object_art.dart';

class SynastryObjectStage extends StatefulWidget {
  const SynastryObjectStage({
    super.key,
    required this.active,
    required this.sceneSize,
    required this.progress,
    required this.person,
    required this.personAvatar,
    required this.onPersonPressed,
    required this.object,
    required this.onPressed,
  });
  final bool active;
  final Size sceneSize;
  final Animation<double> progress;
  final String person;
  final ImageProvider? personAvatar;
  final VoidCallback? onPersonPressed;
  final SynastryTarget? object;
  final VoidCallback onPressed;
  @override
  State<SynastryObjectStage> createState() => _SynastryObjectStageState();
}

class _SynastryObjectStageState extends State<SynastryObjectStage>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: SynastryFishSchool.cycle,
  );

  void _sync() {
    final enabled =
        widget.active &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false &&
        !synastryReduceMotion(context);
    if (enabled && !_pulse.isAnimating) {
      _pulse.repeat();
    }
    if (!enabled && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SynastryObjectStage old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final object = widget.object;
    final kind = object?.illustration ?? Companion.mouse;
    final reduced = synastryReduceMotion(context);
    final empty = object == null;
    final avatar = widget.personAvatar;
    final owner = _disc(
      id: 'synastry-fun-person',
      label: '${context.uiLabel('选择 A 方')}，${widget.person}',
      onTap: widget.onPersonPressed,
      child: avatar == null
          ? Icon(
              Icons.person_outline_rounded,
              size: 36,
              color: const Color(0xffffe5a3),
            )
          : Image(image: avatar, fit: BoxFit.cover),
    );
    final clock = reduced
        ? const AlwaysStoppedAnimation<double>(0.034)
        : _pulse;
    // Keep the raised portrait clear of the top arc on short screens.
    final liftScale = ((widget.sceneSize.width - 188) / 110).clamp(.3, 1.0);
    return SizedBox(
      width: double.infinity,
      height: widget.sceneSize.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.fromSize(
            size: widget.sceneSize,
            child: SynastryNightOrbit(clock: clock, paired: !empty),
          ),
          Positioned.fill(
            child: SynastryFishSchool(
              clock: clock,
              radius: _diameter / 2,
              paired: !empty,
            ),
          ),
          ScaleTransition(
            scale: reduced
                ? const AlwaysStoppedAnimation(1.0)
                : widget.progress.drive(Tween(begin: .90, end: 1.0)),
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: clock,
                builder: (context, _) {
                  final t = reduced ? .26 : (clock.value * 4) % 1;
                  final angle = t * math.pi * 2;
                  final kick = reduced ? 0.0 : _beat(t);
                  final moving = !reduced && object is SynastryObject;
                  final lift = moving
                      ? (-13 * kick - 5 * math.sin(angle)) * liftScale
                      : 0.0;
                  final tilt = moving
                      ? .113 * math.sin(angle) - .12 * kick
                      : 0.0;
                  return Transform.scale(
                    scale: 1 + .035 * kick,
                    child: SizedBox(
                      width: _diameter * 2 - _overlap,
                      height: _diameter,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(left: 0, child: owner),
                          Positioned(
                            right: 0,
                            child: Transform.translate(
                              offset: Offset(0, lift),
                              child: Transform.rotate(
                                key: const ValueKey('synastry-object-motion'),
                                angle: tilt,
                                child: _disc(
                                  id: empty
                                      ? 'synastry-add-object'
                                      : 'synastry-edit-object',
                                  label: context.uiLabel(
                                    empty ? '添加照片或手动填写' : '编辑信息',
                                  ),
                                  onTap: widget.onPressed,
                                  child: object == null
                                      ? Icon(
                                          Icons.add_rounded,
                                          size: 40,
                                          color: const Color(0xffffe5a3),
                                        )
                                      : _subject(object, kind, t),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  double get _diameter => (widget.sceneSize.width * .23).clamp(54.0, 98.0);
  static const _overlap = 14.0;

  Widget _disc({
    required String id,
    required String label,
    required VoidCallback? onTap,
    required Widget child,
  }) => SizedBox.square(
    dimension: _diameter,
    child: Semantics(
      label: label,
      button: true,
      enabled: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xfff4d08b), width: 1.45),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff566187), Color(0xff283858), Color(0xff162544)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4420151b),
              blurRadius: 8,
              offset: Offset(0, 5),
            ),
            BoxShadow(
              color: Color(0x2affe1a4),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipOval(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.all(2),
                child: ClipOval(child: child),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: ValueKey(id),
                  customBorder: const CircleBorder(),
                  onTap: onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _subject(SynastryTarget target, Companion kind, double phase) {
    if (target is SynastryObject && target.drawing != null) {
      return Image.memory(
        target.drawing!.color,
        fit: BoxFit.contain,
        cacheWidth: 360,
      );
    }
    if (target.photo case final bytes?) {
      return Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 360);
    }
    if (target is SynastryFriend) {
      return Center(
        child: Text(
          target.name.characters.first,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: const Color(0xffffe5a3),
            fontSize: 26,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    return synastryKeepsake(kind, phase: phase);
  }
}

// Quick lift, smaller rebound, then a longer rest.
double _beat(double t) {
  double hop(double start, double duration) {
    final p = ((t - start) / duration).clamp(0.0, 1.0);
    return math.pow(math.sin(p * math.pi), 2).toDouble();
  }

  return hop(.015, .255) + .42 * hop(.27, .19);
}
