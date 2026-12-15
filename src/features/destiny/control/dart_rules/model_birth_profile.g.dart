// GENERATED from src/features/destiny/model/birth-profile.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v9_birth_profile_genderLabels = <String, dynamic>{"female": "女", "male": "男", "other": "其他"};
dynamic v9_birth_profile_birthGenderOptions = <dynamic>["female", "male"];
dynamic v9_birth_profile_isBirthGenderOption(dynamic self, List argv) {
  dynamic $gender = arg(argv, 0);
  return invoke(v9_birth_profile_birthGenderOptions, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $option = arg(argv, 0);
      return ($option == $gender);
    },
  ]);
  return absent;
}

dynamic v9_birth_profile_firstBirthYear = 1900;
dynamic v9_birth_profile_unknownBirthTime = <String, dynamic>{"timeKnown": false, "hour": null, "minute": null};
dynamic v9_birth_profile_birthTimeFromParts(dynamic self, List argv) {
  dynamic $hour = arg(argv, 0);
  dynamic $minute = arg(argv, 1);
  if (truth(($hour == null))) {
    return <String, dynamic>{"timeKnown": false, "hour": $hour, "minute": $minute};
  }
  if (truth(($minute == null))) {
    return <String, dynamic>{"timeKnown": false, "hour": $hour, "minute": $minute};
  }
  return <String, dynamic>{"timeKnown": true, "hour": $hour, "minute": $minute};
  return absent;
}

dynamic v9_birth_profile_daysInMonth(dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  dynamic $month = arg(argv, 1);
  return invoke(
    construct(dateFn, <dynamic>[
      invoke(dateFn, "UTC", <dynamic>[$year, $month, 0]),
    ]),
    "getUTCDate",
    <dynamic>[],
  );
  return absent;
}

dynamic v9_birth_profile_isBirthDate(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $today = defaultValue(arg(argv, 1), () => construct(dateFn, <dynamic>[]));
  final temp1 = $date;
  dynamic $year = get(temp1, "year");
  dynamic $month = get(temp1, "month");
  dynamic $day = get(temp1, "day");
  return both(
    both(
      both(
        both(
          both(
            both(
              both(
                both(
                  both(
                    invoke(numberFn, "isInteger", <dynamic>[$year]),
                    () => relation($year, ">=", v9_birth_profile_firstBirthYear),
                  ),
                  () => relation($year, "<=", invoke($today, "getFullYear", <dynamic>[])),
                ),
                () => invoke(numberFn, "isInteger", <dynamic>[$month]),
              ),
              () => relation($month, ">=", 1),
            ),
            () => relation($month, "<=", 12),
          ),
          () => invoke(numberFn, "isInteger", <dynamic>[$day]),
        ),
        () => relation($day, ">=", 1),
      ),
      () => relation($day, "<=", callFn(v9_birth_profile_daysInMonth, <dynamic>[$year, $month])),
    ),
    () => relation(
      invoke(dateFn, "UTC", <dynamic>[$year, ($month - 1), $day]),
      "<=",
      invoke(dateFn, "UTC", <dynamic>[
        invoke($today, "getFullYear", <dynamic>[]),
        invoke($today, "getMonth", <dynamic>[]),
        invoke($today, "getDate", <dynamic>[]),
      ]),
    ),
  );
  return absent;
}

dynamic v9_birth_profile_isBirthTime(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  if (!truth($time)) {
    return false;
  }
  final temp2 = $time;
  dynamic $hour = get(temp2, "hour");
  dynamic $minute = get(temp2, "minute");
  return both(
    both(
      (get($time, "timeKnown") == both(($hour != null), () => ($minute != null))),
      () => either(
        ($hour == null),
        () => both(
          both(invoke(numberFn, "isInteger", <dynamic>[$hour]), () => relation($hour, ">=", 0)),
          () => relation($hour, "<", 24),
        ),
      ),
    ),
    () => either(
      ($minute == null),
      () => both(
        both(invoke(numberFn, "isInteger", <dynamic>[$minute]), () => relation($minute, ">=", 0)),
        () => relation($minute, "<", 60),
      ),
    ),
  );
  return absent;
}

dynamic v9_birth_profile_birthPlaces = <dynamic>[
  <String, dynamic>{
    "id": "1816670",
    "name": "中国 · 北京市",
    "countryCode": "CN",
    "country": "中国",
    "region": "北京市",
    "city": "北京",
    "latitude": 39.907,
    "longitude": 116.397,
    "timeZone": "Asia/Shanghai",
  },
  <String, dynamic>{
    "id": "1796236",
    "name": "中国 · 上海市",
    "countryCode": "CN",
    "country": "中国",
    "region": "上海市",
    "city": "上海",
    "latitude": 31.222,
    "longitude": 121.458,
    "timeZone": "Asia/Shanghai",
  },
  <String, dynamic>{
    "id": "1809858",
    "name": "中国 · 广东省 · 广州市",
    "countryCode": "CN",
    "country": "中国",
    "region": "广东省",
    "city": "广州市",
    "latitude": 23.117,
    "longitude": 113.25,
    "timeZone": "Asia/Shanghai",
  },
  <String, dynamic>{
    "id": "1795565",
    "name": "中国 · 广东省 · 深圳市",
    "countryCode": "CN",
    "country": "中国",
    "region": "广东省",
    "city": "深圳市",
    "adminCode": "4403",
    "latitude": 22.546,
    "longitude": 114.068,
    "timeZone": "Asia/Shanghai",
  },
  <String, dynamic>{
    "id": "CN-440307",
    "name": "中国 · 广东省 · 深圳市 · 龙岗区",
    "countryCode": "CN",
    "country": "中国",
    "region": "广东省",
    "city": "深圳市",
    "district": "龙岗区",
    "adminCode": "440307",
    "latitude": 22.672,
    "longitude": 114.255,
    "timeZone": "Asia/Shanghai",
  },
  <String, dynamic>{
    "id": "5128581",
    "name": "美国 · 纽约州 · 纽约市",
    "countryCode": "US",
    "country": "美国",
    "region": "纽约州",
    "city": "纽约市",
    "adminCode": "NY",
    "latitude": 40.714,
    "longitude": (-74.006),
    "timeZone": "America/New_York",
  },
  <String, dynamic>{
    "id": "2643743",
    "name": "英国 · 英格兰 · 伦敦",
    "countryCode": "GB",
    "country": "英国",
    "region": "英格兰",
    "city": "伦敦",
    "latitude": 51.509,
    "longitude": (-0.126),
    "timeZone": "Europe/London",
  },
];
