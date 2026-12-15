// GENERATED from node_modules/lunar-lite/lib/constants.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v161_constants_cache = <String, dynamic>{};
Map v161_constants_load() {
  final $exports = v161_constants_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;

  put(
    $exports,
    "FIVE_TIGER",
    put(
      $exports,
      "MONTHLY_EARTHLY_BRANCHES",
      put($exports, "ZODIAC", put($exports, "EARTHLY_BRANCHES", put($exports, "HEAVENLY_STEMS", absent))),
    ),
  );
  put($exports, "HEAVENLY_STEMS", <dynamic>["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]);
  put($exports, "EARTHLY_BRANCHES", <dynamic>["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]);
  put($exports, "ZODIAC", <dynamic>["鼠", "牛", "虎", "兔", "龙", "蛇", "马", "羊", "猴", "鸡", "狗", "猪"]);
  put($exports, "MONTHLY_EARTHLY_BRANCHES", <dynamic>["寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥", "子", "丑"]);
  put($exports, "FIVE_TIGER", <dynamic>["丙", "戊", "庚", "壬", "甲", "丙", "戊", "庚", "壬", "甲"]);
  return $exports;
}
