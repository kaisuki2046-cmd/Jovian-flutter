import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

typedef FortunePeriodColors = ({
  Color lead,
  Color secondary,
  Color ink,
  Color secondaryInk,
});

const _light = <FortunePeriod, FortunePeriodColors>{
  FortunePeriod.day: (
    lead: Color(0xfff5dce7),
    secondary: Color(0xfffaeae3),
    ink: Color(0xff743f59),
    secondaryInk: Color(0xff955340),
  ),
  FortunePeriod.week: (
    lead: Color(0xffd8eddf),
    secondary: Color(0xffe4f1ee),
    ink: Color(0xff2c654e),
    secondaryInk: Color(0xff376763),
  ),
  FortunePeriod.month: (
    lead: Color(0xffdce9fa),
    secondary: Color(0xffebe8f8),
    ink: Color(0xff3a5783),
    secondaryInk: Color(0xff65548a),
  ),
  FortunePeriod.year: (
    lead: Color(0xfff7e4c6),
    secondary: Color(0xfffbefdc),
    ink: Color(0xff795122),
    secondaryInk: Color(0xff86563b),
  ),
};

const _dark = <FortunePeriod, FortunePeriodColors>{
  FortunePeriod.day: (
    lead: Color(0xff49343e),
    secondary: Color(0xff422f2c),
    ink: Color(0xffefb4cd),
    secondaryInk: Color(0xfff1bbaa),
  ),
  FortunePeriod.week: (
    lead: Color(0xff2d4339),
    secondary: Color(0xff283c3b),
    ink: Color(0xffabe0bf),
    secondaryInk: Color(0xffa1d7d1),
  ),
  FortunePeriod.month: (
    lead: Color(0xff303d55),
    secondary: Color(0xff373047),
    ink: Color(0xffbbcfff),
    secondaryInk: Color(0xffd2c0ef),
  ),
  FortunePeriod.year: (
    lead: Color(0xff4a3928),
    secondary: Color(0xff3e3327),
    ink: Color(0xfff6ce96),
    secondaryInk: Color(0xffedbd9f),
  ),
};

FortunePeriodColors fortunePeriodColors(
  FortunePeriod period,
  Brightness brightness,
) => (brightness == Brightness.dark ? _dark : _light)[period]!;
