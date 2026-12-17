part of 'orbit_dial.dart';

typedef _ZodiacStyle = ({
  OrbitColors colors,
  Color glyph,
  Color middleDisc,
  Color outerTrack,
  Color middleTrack,
  Color innerTrack,
  Color arc,
  Color poleCore,
  Color sparkle,
});

const _ZodiacStyle _lightAries = (
  colors: (
    disc: Color(0xfff4efff),
    core: Color(0xfffcf9ff),
    ring: Color(0xff9467d0),
    planet: Color(0xff7142b2),
    star: Color(0xff4c267c),
    glint: Color(0xffbb9aef),
  ),
  glyph: Color(0xff40166e),
  middleDisc: Color(0xfffbf8ff),
  outerTrack: Color(0xffc6adf0),
  middleTrack: Color(0xffa387cd),
  innerTrack: Color(0xffb597e5),
  arc: Color(0xffb495e0),
  poleCore: Color(0xfff9f3ff),
  sparkle: Color(0xff7150a5),
);

const _ZodiacStyle _darkAries = (
  colors: (
    disc: Color(0xff504063),
    core: Color(0xff342745),
    ring: Color(0xffcca6e9),
    planet: Color(0xffdec3ff),
    star: Color(0xfff2e3ff),
    glint: Color(0xffc4a4e1),
  ),
  glyph: Color(0xfff2e3ff),
  middleDisc: Color(0xff392b4c),
  outerTrack: Color(0xffb396d9),
  middleTrack: Color(0xff9b7eba),
  innerTrack: Color(0xffaa8acc),
  arc: Color(0xffc4a4e1),
  poleCore: Color(0xff342745),
  sparkle: Color(0xffdec3ff),
);

// Aries through Scorpio use the original tints from the supplied illustrations.
// Pisces has the same path in both files but two distinct palettes.
enum ZodiacOrbit {
  aries(_lightAries),
  leo((
    colors: (
      disc: Color(0xffebfaf2),
      core: Color(0xfff8fffb),
      ring: Color(0xff42b185),
      planet: Color(0xff17805b),
      star: Color(0xff125c44),
      glint: Color(0xff88d9ac),
    ),
    glyph: Color(0xff0d523d),
    middleDisc: Color(0xfff5fdf8),
    outerTrack: Color(0xff91deb2),
    middleTrack: Color(0xff58b993),
    innerTrack: Color(0xff77caa4),
    arc: Color(0xff74c99d),
    poleCore: Color(0xfff6fffb),
    sparkle: Color(0xff17805b),
  )),
  virgo((
    colors: (
      disc: Color(0xffeff3ff),
      core: Color(0xfffafbff),
      ring: Color(0xff6586dc),
      planet: Color(0xff4265be),
      star: Color(0xff2b448b),
      glint: Color(0xff99b0f3),
    ),
    glyph: Color(0xff203678),
    middleDisc: Color(0xfff7f9ff),
    outerTrack: Color(0xffa5b9f5),
    middleTrack: Color(0xff7993db),
    innerTrack: Color(0xff91a8ea),
    arc: Color(0xff92a8e6),
    poleCore: Color(0xfff5f9ff),
    sparkle: Color(0xff4265be),
  )),
  venusPisces((
    colors: (
      disc: Color(0xfff2f6fa),
      core: Color(0xfffbfdff),
      ring: Color(0xff819bb8),
      planet: Color(0xff5c7798),
      star: Color(0xff425a77),
      glint: Color(0xffc6d5e5),
    ),
    glyph: Color(0xff324a66),
    middleDisc: Color(0xfff8fbfe),
    outerTrack: Color(0xffcad8e6),
    middleTrack: Color(0xff93a9bf),
    innerTrack: Color(0xffb0c3d6),
    arc: Color(0xffacc0d4),
    poleCore: Color(0xfff7fbff),
    sparkle: Color(0xff5c7798),
  )),
  gemini((
    colors: (
      disc: Color(0xfffff1ee),
      core: Color(0xfffffbfa),
      ring: Color(0xffe36d62),
      planet: Color(0xffc34d47),
      star: Color(0xff942f31),
      glint: Color(0xfff49f90),
    ),
    glyph: Color(0xff80232b),
    middleDisc: Color(0xfffff8f6),
    outerTrack: Color(0xfff2a99f),
    middleTrack: Color(0xffdc837a),
    innerTrack: Color(0xffed998d),
    arc: Color(0xffea988a),
    poleCore: Color(0xfffff7f5),
    sparkle: Color(0xffc34d47),
  )),
  mercuryPisces((
    colors: (
      disc: Color(0xffe9f9fc),
      core: Color(0xfff9feff),
      ring: Color(0xff3eacc6),
      planet: Color(0xff14839e),
      star: Color(0xff105e77),
      glint: Color(0xff81d5e7),
    ),
    glyph: Color(0xff084d65),
    middleDisc: Color(0xfff5fdff),
    outerTrack: Color(0xff92dde9),
    middleTrack: Color(0xff5bb4cb),
    innerTrack: Color(0xff76ccde),
    arc: Color(0xff73c9dc),
    poleCore: Color(0xfff4fcff),
    sparkle: Color(0xff14839e),
  )),
  cancer((
    colors: (
      disc: Color(0xfffff0f5),
      core: Color(0xfffffafd),
      ring: Color(0xffdc6193),
      planet: Color(0xffbc3d70),
      star: Color(0xff902653),
      glint: Color(0xfff298b9),
    ),
    glyph: Color(0xff801d4b),
    middleDisc: Color(0xfffff8fb),
    outerTrack: Color(0xfff5a7c1),
    middleTrack: Color(0xffde7da3),
    innerTrack: Color(0xffef92b2),
    arc: Color(0xffe991af),
    poleCore: Color(0xfffff6fb),
    sparkle: Color(0xffbc3d70),
  )),
  taurus((
    colors: (
      disc: Color(0xfff1efff),
      core: Color(0xfffbfaff),
      ring: Color(0xff8267de),
      planet: Color(0xff5941ba),
      star: Color(0xff402d8d),
      glint: Color(0xffa79af3),
    ),
    glyph: Color(0xff33217b),
    middleDisc: Color(0xfff9f8ff),
    outerTrack: Color(0xffb2a8f5),
    middleTrack: Color(0xff8d7ad8),
    innerTrack: Color(0xff9e8fe9),
    arc: Color(0xff9d8fe8),
    poleCore: Color(0xfff8f6ff),
    sparkle: Color(0xff5941ba),
  )),
  scorpio((
    colors: (
      disc: Color(0xfff7f0fb),
      core: Color(0xfffdfaff),
      ring: Color(0xffa36ac7),
      planet: Color(0xff8345a9),
      star: Color(0xff612f80),
      glint: Color(0xffc198da),
    ),
    glyph: Color(0xff51216f),
    middleDisc: Color(0xfffcf8fe),
    outerTrack: Color(0xffc7a5dc),
    middleTrack: Color(0xffa77cc1),
    innerTrack: Color(0xffba92d2),
    arc: Color(0xffb38dcb),
    poleCore: Color(0xfffcf7ff),
    sparkle: Color(0xff8345a9),
  )),
  // The remaining four palettes follow the accents of their report cards.
  libra((
    colors: (
      disc: Color(0xfffff0f8),
      core: Color(0xfffffbfe),
      ring: Color(0xffda71a6),
      planet: Color(0xffb64383),
      star: Color(0xff8f2e65),
      glint: Color(0xffef9ecd),
    ),
    glyph: Color(0xff792050),
    middleDisc: Color(0xfffff7fc),
    outerTrack: Color(0xfff3afcf),
    middleTrack: Color(0xffd982ae),
    innerTrack: Color(0xffe99ac1),
    arc: Color(0xffe797bd),
    poleCore: Color(0xfffff6fb),
    sparkle: Color(0xffb64383),
  )),
  sagittarius((
    colors: (
      disc: Color(0xfffff4e7),
      core: Color(0xfffffcf7),
      ring: Color(0xffe68b3f),
      planet: Color(0xffbd631f),
      star: Color(0xff924615),
      glint: Color(0xffffb875),
    ),
    glyph: Color(0xff783808),
    middleDisc: Color(0xfffff9f1),
    outerTrack: Color(0xfff8bf88),
    middleTrack: Color(0xffdf9959),
    innerTrack: Color(0xffeeac70),
    arc: Color(0xffe8a867),
    poleCore: Color(0xfffff9f0),
    sparkle: Color(0xffbd631f),
  )),
  capricorn((
    colors: (
      disc: Color(0xffe9f8f3),
      core: Color(0xfff9fffc),
      ring: Color(0xff4aa38e),
      planet: Color(0xff247965),
      star: Color(0xff155a4e),
      glint: Color(0xff82d3bc),
    ),
    glyph: Color(0xff104b40),
    middleDisc: Color(0xfff4fcf9),
    outerTrack: Color(0xff97d8c5),
    middleTrack: Color(0xff63af9a),
    innerTrack: Color(0xff7bc7b2),
    arc: Color(0xff77c2ad),
    poleCore: Color(0xfff5fffb),
    sparkle: Color(0xff247965),
  )),
  aquarius((
    colors: (
      disc: Color(0xffeaf6ff),
      core: Color(0xfff9fdff),
      ring: Color(0xff459cd3),
      planet: Color(0xff2076b3),
      star: Color(0xff135581),
      glint: Color(0xff8ac9f3),
    ),
    glyph: Color(0xff10476f),
    middleDisc: Color(0xfff5fbff),
    outerTrack: Color(0xff9cd1f3),
    middleTrack: Color(0xff63a9d7),
    innerTrack: Color(0xff80c0e9),
    arc: Color(0xff7cbde5),
    poleCore: Color(0xfff5fcff),
    sparkle: Color(0xff2076b3),
  ));

  const ZodiacOrbit(this._light);

  final _ZodiacStyle _light;

  _ZodiacStyle _resolve(Brightness brightness) {
    if (brightness == Brightness.light) return _light;
    if (this == aries) return _darkAries;
    // Match the contrast of the dark Aries dial while retaining the
    // individual track, planet and glyph hues of each illustration.
    final source = _light.colors;
    Color tint(Color color, double amount) =>
        Color.lerp(color, Colors.white, amount)!;
    Color shade(double amount) =>
        Color.lerp(const Color(0xff1b1924), source.ring, amount)!;
    final core = shade(.19);
    return (
      colors: (
        disc: shade(.34),
        core: core,
        ring: tint(source.ring, .43),
        planet: tint(source.glint, .43),
        star: tint(source.glint, .78),
        glint: source.glint,
      ),
      glyph: tint(source.glint, .78),
      middleDisc: shade(.22),
      outerTrack: Color.lerp(_light.outerTrack, source.ring, .28)!,
      middleTrack: _light.middleTrack,
      innerTrack: _light.innerTrack,
      arc: _light.arc,
      poleCore: core,
      sparkle: tint(source.glint, .43),
    );
  }
}
