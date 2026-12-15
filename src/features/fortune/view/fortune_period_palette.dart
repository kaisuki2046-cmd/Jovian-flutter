import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/orbit_dial.dart' show OrbitColors;

typedef FortuneOrbitColors = OrbitColors;

typedef FortunePeriodColors = ({
  Color lead,
  Color secondary,
  Color ink,
  Color secondaryInk,
  FortuneOrbitColors orbit,
});

const _light = <FortunePeriod, FortunePeriodColors>{
  FortunePeriod.day: (
    lead: Color(0xfff5dce7),
    secondary: Color(0xfffaeae3),
    ink: Color(0xff743f59),
    secondaryInk: Color(0xff955340),
    orbit: (
      disc: Color(0xfff6e6fa),
      core: Color(0xfffff9ff),
      ring: Color(0xffa264bc),
      planet: Color(0xff854297),
      star: Color(0xff602d79),
      glint: Color(0xffd493cb),
    ),
  ),
  FortunePeriod.week: (
    lead: Color(0xffd8eddf),
    secondary: Color(0xffe4f1ee),
    ink: Color(0xff2c654e),
    secondaryInk: Color(0xff376763),
    orbit: (
      disc: Color(0xffe2f6ec),
      core: Color(0xfff7fffb),
      ring: Color(0xff39896f),
      planet: Color(0xff226e60),
      star: Color(0xff15564c),
      glint: Color(0xff75bf9e),
    ),
  ),
  FortunePeriod.month: (
    lead: Color(0xffdce9fa),
    secondary: Color(0xffebe8f8),
    ink: Color(0xff3a5783),
    secondaryInk: Color(0xff65548a),
    orbit: (
      disc: Color(0xffe4f0ff),
      core: Color(0xfff8fcff),
      ring: Color(0xff567fbb),
      planet: Color(0xff3c65a2),
      star: Color(0xff29497e),
      glint: Color(0xff84bae6),
    ),
  ),
  FortunePeriod.year: (
    lead: Color(0xfff7e4c6),
    secondary: Color(0xfffbefdc),
    ink: Color(0xff795122),
    secondaryInk: Color(0xff86563b),
    orbit: (
      disc: Color(0xffffedc8),
      core: Color(0xfffffbef),
      ring: Color(0xffb57728),
      planet: Color(0xff9f581d),
      star: Color(0xff783e19),
      glint: Color(0xffe7ac48),
    ),
  ),
};

const _dark = <FortunePeriod, FortunePeriodColors>{
  FortunePeriod.day: (
    lead: Color(0xff49343e),
    secondary: Color(0xff422f2c),
    ink: Color(0xffefb4cd),
    secondaryInk: Color(0xfff1bbaa),
    orbit: (
      disc: Color(0xff513752),
      core: Color(0xff37243c),
      ring: Color(0xffd19bdc),
      planet: Color(0xffefb9e7),
      star: Color(0xffffdbf8),
      glint: Color(0xffb57bb9),
    ),
  ),
  FortunePeriod.week: (
    lead: Color(0xff2d4339),
    secondary: Color(0xff283c3b),
    ink: Color(0xffabe0bf),
    secondaryInk: Color(0xffa1d7d1),
    orbit: (
      disc: Color(0xff284b40),
      core: Color(0xff18322e),
      ring: Color(0xff83c8ae),
      planet: Color(0xffabe1c3),
      star: Color(0xffd3fae6),
      glint: Color(0xff62af97),
    ),
  ),
  FortunePeriod.month: (
    lead: Color(0xff303d55),
    secondary: Color(0xff373047),
    ink: Color(0xffbbcfff),
    secondaryInk: Color(0xffd2c0ef),
    orbit: (
      disc: Color(0xff30486a),
      core: Color(0xff1c2e47),
      ring: Color(0xff93bae9),
      planet: Color(0xffb1d7fa),
      star: Color(0xffddecff),
      glint: Color(0xff78a1d2),
    ),
  ),
  FortunePeriod.year: (
    lead: Color(0xff4a3928),
    secondary: Color(0xff3e3327),
    ink: Color(0xfff6ce96),
    secondaryInk: Color(0xffedbd9f),
    orbit: (
      disc: Color(0xff543e23),
      core: Color(0xff3c2b1c),
      ring: Color(0xffe2ac5e),
      planet: Color(0xffffcd83),
      star: Color(0xffffe8b9),
      glint: Color(0xffcc8f46),
    ),
  ),
};

FortunePeriodColors fortunePeriodColors(
  FortunePeriod period,
  Brightness brightness,
) => (brightness == Brightness.dark ? _dark : _light)[period]!;
