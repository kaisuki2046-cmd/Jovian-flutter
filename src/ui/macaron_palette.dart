import 'package:material_ui/material_ui.dart';

enum JovianMacaron {
  rose(0xfff7e4eb, 0xff3d2b35, 0xff824761, 0xffefb9cf),
  peach(0xfffae9df, 0xff3d302b, 0xff884f3d, 0xffefbba9),
  vanilla(0xfff8edd7, 0xff393226, 0xff765721, 0xffe5c487),
  mint(0xffe6f2e7, 0xff293a32, 0xff356347, 0xffb2dcc1),
  sky(0xffe4eff8, 0xff293644, 0xff3d617b, 0xffb4d1ed),
  lilac(0xffeee8f7, 0xff342e42, 0xff645282, 0xffd7c5ef);

  const JovianMacaron(this._light, this._dark, this._lightInk, this._darkInk);

  final int _light;
  final int _dark;
  final int _lightInk;
  final int _darkInk;

  Color surface(Brightness brightness) =>
      Color(brightness == Brightness.dark ? _dark : _light);

  Color ink(Brightness brightness) =>
      Color(brightness == Brightness.dark ? _darkInk : _lightInk);
}
