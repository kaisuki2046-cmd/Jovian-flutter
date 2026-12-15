// GENERATED from node_modules/iztro/lib/astro/config.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v137_config_cache = <String, dynamic>{};
Map v137_config_load() {
  final $exports = v137_config_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $i18n_1 = absent;
  dynamic $constants_1 = absent;
  dynamic $defaults = absent;
  dynamic $cloneTable = absent;
  dynamic $clone = absent;
  dynamic $globalConfig = absent;
  dynamic $activeConfig = absent;
  dynamic $getConfig = absent;
  dynamic $resetConfig = absent;
  dynamic $resolveConfig = absent;
  dynamic $config = absent;
  dynamic $withConfig = absent;

  put(
    $exports,
    "withConfig",
    put(
      $exports,
      "config",
      put($exports, "resolveConfig", put($exports, "resetConfig", put($exports, "getConfig", absent))),
    ),
  );
  $i18n_1 = ziweiNames;
  $constants_1 = ziweiTables;
  $defaults = (dynamic self, List argv) {
    return <String, dynamic>{
      "mutagens": <String, dynamic>{},
      "brightness": <String, dynamic>{},
      "yearDivide": "normal",
      "horoscopeDivide": "normal",
      "ageDivide": "normal",
      "dayDivide": "forward",
      "algorithm": "default",
    };
    return absent;
  };
  $cloneTable = (dynamic self, List argv) {
    dynamic $result = absent;
    dynamic $table = arg(argv, 0);

    $result = <String, dynamic>{};
    invoke(invoke(objectClass, "entries", <dynamic>[$table]), "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $key = absent;
        dynamic $values = absent;
        dynamic $_a = arg(argv, 0);

        $key = get($_a, keyOf(0));
        $values = get($_a, keyOf(1));
        if (truth($values)) {
          put($result, keyOf($key), callFn(spreadArrayFn, <dynamic>[<dynamic>[], $values, true]));
        }
        return absent;
      },
    ]);
    return $result;
    return absent;
  };
  $clone = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);

    return callFn(assignFn, <dynamic>[
      callFn(assignFn, <dynamic>[<String, dynamic>{}, $value]),
      <String, dynamic>{
        "mutagens": callFn($cloneTable, <dynamic>[get($value, "mutagens")]),
        "brightness": callFn($cloneTable, <dynamic>[get($value, "brightness")]),
      },
    ]);
    return absent;
  };
  $globalConfig = callFn($defaults, <dynamic>[]);

  $getConfig = (dynamic self, List argv) {
    return callFn($clone, <dynamic>[
      ((truth(($activeConfig != null)) && truth(($activeConfig != absent)))
          ? $activeConfig
          : callFn(assignFn, <dynamic>[
              callFn(assignFn, <dynamic>[<String, dynamic>{}, $globalConfig]),
              <String, dynamic>{"language": callFn(get($i18n_1, "getGlobalLanguage"), <dynamic>[])},
            ])),
    ]);
    return absent;
  };
  put($exports, "getConfig", $getConfig);
  $resetConfig = (dynamic self, List argv) {
    ($globalConfig = callFn($defaults, <dynamic>[]));
    callFn(get($i18n_1, "setLanguage"), <dynamic>["zh-CN"]);
    return absent;
  };
  put($exports, "resetConfig", $resetConfig);
  $resolveConfig = (dynamic self, List argv) {
    dynamic $result = absent;
    dynamic $choices = absent;
    dynamic $options = arg(argv, 0);
    dynamic $base = arg(argv, 1);

    if (truth(($options == absent))) {
      ($options = <String, dynamic>{});
    }
    if (truth(($base == absent))) {
      ($base = callFn(get($exports, "getConfig"), <dynamic>[]));
    }
    $result = callFn($clone, <dynamic>[$base]);
    $choices = <String, dynamic>{
      "language": callFn(spreadArrayFn, <dynamic>[<dynamic>[], get($constants_1, "LANGUAGES"), true]),
      "yearDivide": <dynamic>["normal", "exact"],
      "horoscopeDivide": <dynamic>["normal", "exact"],
      "ageDivide": <dynamic>["normal", "birthday"],
      "dayDivide": <dynamic>["current", "forward"],
      "algorithm": <dynamic>["default", "zhongzhou"],
    };
    invoke(invoke(objectClass, "keys", <dynamic>[$choices]), "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $_a = absent;
        dynamic $value = absent;
        dynamic $key = arg(argv, 0);

        $value = get($options, keyOf($key));
        if (truth(($value != absent))) {
          if (!truth(invoke(get($choices, keyOf($key)), "includes", <dynamic>[$value]))) {
            throw construct(errorFn, <dynamic>[
              invoke("invalid ", "concat", <dynamic>[$key, "."]),
            ]);
          }
          invoke(objectClass, "assign", <dynamic>[
            $result,
            [($_a = <String, dynamic>{}), put($_a, keyOf($key), $value), $_a].last,
          ]);
        }
        return absent;
      },
    ]);
    if (truth(get($options, "mutagens"))) {
      invoke(invoke(objectClass, "entries", <dynamic>[get($options, "mutagens")]), "forEach", <dynamic>[
        (dynamic self, List argv) {
          dynamic $key = absent;
          dynamic $stars = absent;
          dynamic $_a = arg(argv, 0);

          $key = get($_a, keyOf(0));
          $stars = get($_a, keyOf(1));
          put(
            get($result, "mutagens"),
            keyOf(callFn(get($i18n_1, "kot"), <dynamic>[$key])),
            invoke($stars, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);

                return callFn(get($i18n_1, "kot"), <dynamic>[$star]);
                return absent;
              },
            ]),
          );
          return absent;
        },
      ]);
    }
    if (truth(get($options, "brightness"))) {
      invoke(invoke(objectClass, "entries", <dynamic>[get($options, "brightness")]), "forEach", <dynamic>[
        (dynamic self, List argv) {
          dynamic $key = absent;
          dynamic $levels = absent;
          dynamic $_a = arg(argv, 0);

          $key = get($_a, keyOf(0));
          $levels = get($_a, keyOf(1));
          put(
            get($result, "brightness"),
            keyOf(callFn(get($i18n_1, "kot"), <dynamic>[$key])),
            invoke($levels, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $level = arg(argv, 0);

                return callFn(get($i18n_1, "kot"), <dynamic>[$level]);
                return absent;
              },
            ]),
          );
          return absent;
        },
      ]);
    }
    return $result;
    return absent;
  };
  put($exports, "resolveConfig", $resolveConfig);
  $config = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $language = absent;
    dynamic $nextConfig = absent;
    dynamic $options = arg(argv, 0);

    $_a = callFn(get($exports, "resolveConfig"), <dynamic>[
      $options,
      callFn(assignFn, <dynamic>[
        callFn(assignFn, <dynamic>[<String, dynamic>{}, $globalConfig]),
        <String, dynamic>{"language": callFn(get($i18n_1, "getGlobalLanguage"), <dynamic>[])},
      ]),
    ]);
    $language = get($_a, "language");
    $nextConfig = callFn(restFn, <dynamic>[
      $_a,
      <dynamic>["language"],
    ]);
    callFn(get($i18n_1, "setLanguage"), <dynamic>[$language]);
    ($globalConfig = $nextConfig);
    return absent;
  };
  put($exports, "config", $config);
  $withConfig = (dynamic self, List argv) {
    dynamic $previous = absent;
    dynamic $snapshot = arg(argv, 0);
    dynamic $calculate = arg(argv, 1);

    $previous = $activeConfig;
    ($activeConfig = $snapshot);
    try {
      return callFn($calculate, <dynamic>[]);
    } finally {
      ($activeConfig = $previous);
    }
    return absent;
  };
  put($exports, "withConfig", $withConfig);
  return $exports;
}
