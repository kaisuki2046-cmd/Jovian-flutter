// GENERATED from node_modules/iztro/lib/astro/context.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v143_context_cache = <String, dynamic>{};
Map v143_context_load() {
  final $exports = v143_context_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $i18n_1 = absent;
  dynamic $config_1 = absent;
  dynamic $functionalPrototypes = absent;
  dynamic $registerContextClass = absent;
  dynamic $bindContext = absent;

  put($exports, "bindContext", put($exports, "registerContextClass", absent));
  $i18n_1 = ziweiNames;
  $config_1 = v137_config_load();
  $functionalPrototypes = construct(setFn, <dynamic>[]);
  $registerContextClass = (dynamic self, List argv) {
    dynamic $prototype = arg(argv, 0);

    invoke($functionalPrototypes, "add", <dynamic>[$prototype]);
    return absent;
  };
  put($exports, "registerContextClass", $registerContextClass);
  $bindContext = (dynamic self, List argv) {
    dynamic $config = absent;
    dynamic $language = absent;
    dynamic $bound = absent;
    dynamic $wrapped = absent;
    dynamic $bind = absent;
    dynamic $root = arg(argv, 0);

    $config = callFn(get($config_1, "getConfig"), <dynamic>[]);
    $language = callFn(get($i18n_1, "getLanguage"), <dynamic>[]);
    $bound = construct(setFn, <dynamic>[]);
    $wrapped = construct(setFn, <dynamic>[]);
    $bind = (dynamic self, List argv) {
      dynamic $prototype = absent;
      dynamic $object = absent;
      dynamic $keys = absent;
      dynamic $value = arg(argv, 0);

      if (((!truth($value) || truth((kindOf($value) != "object"))) ||
          truth(invoke($bound, "has", <dynamic>[$value])))) {
        return absent;
      }
      if (truth(invoke(arrayFn, "isArray", <dynamic>[$value]))) {
        invoke($bound, "add", <dynamic>[$value]);
        invoke($value, "forEach", <dynamic>[$bind]);
        return absent;
      }
      $prototype = invoke(objectClass, "getPrototypeOf", <dynamic>[$value]);
      while ((truth($prototype) && !truth(invoke($functionalPrototypes, "has", <dynamic>[$prototype])))) {
        ($prototype = invoke(objectClass, "getPrototypeOf", <dynamic>[$prototype]));
      }
      if (!truth($prototype)) {
        return absent;
      }
      invoke($bound, "add", <dynamic>[$value]);
      $object = $value;
      $keys = construct(setFn, <dynamic>[
        callFn(spreadArrayFn, <dynamic>[
          callFn(spreadArrayFn, <dynamic>[
            <dynamic>[],
            invoke(objectClass, "keys", <dynamic>[$object]),
            true,
          ]),
          invoke(objectClass, "getOwnPropertyNames", <dynamic>[$prototype]),
          true,
        ]),
      ]);
      invoke($keys, "forEach", <dynamic>[
        (dynamic self, List argv) {
          dynamic $member = absent;
          dynamic $method = absent;
          dynamic $key = arg(argv, 0);

          if (((truth(($key == "constructor")) || truth(invoke($key, "startsWith", <dynamic>["_"]))) ||
              truth(($key == "plugins")))) {
            return absent;
          }
          $member = get($object, keyOf($key));
          if (truth((kindOf($member) == "function"))) {
            if (truth(invoke($wrapped, "has", <dynamic>[$member]))) {
              return absent;
            }
            $method = (dynamic self, List argv) {
              dynamic $args = absent;
              dynamic $_i = absent;

              $args = <dynamic>[];
              {
                $_i = 0;
                for (; truth(relation($_i, "<", get(argv, "length"))); ($_i++)) {
                  put($args, keyOf($_i), get(argv, keyOf($_i)));
                }
              }
              return callFn(get($config_1, "withConfig"), <dynamic>[
                $config,
                (dynamic self, List argv) {
                  return callFn(get($i18n_1, "withLanguage"), <dynamic>[
                    $language,
                    (dynamic self, List argv) {
                      dynamic $result = absent;

                      $result = invoke($member, "apply", <dynamic>[$value, $args]);
                      callFn($bind, <dynamic>[$result]);
                      invoke($bound, "delete", <dynamic>[$value]);
                      callFn($bind, <dynamic>[$value]);
                      return $result;
                      return absent;
                    },
                  ]);
                  return absent;
                },
              ]);
              return absent;
            };
            invoke($wrapped, "add", <dynamic>[$method]);
            put($object, keyOf($key), $method);
          } else {
            callFn($bind, <dynamic>[$member]);
          }
          return absent;
        },
      ]);
      return absent;
    };
    callFn($bind, <dynamic>[$root]);
    return $root;
    return absent;
  };
  put($exports, "bindContext", $bindContext);
  return $exports;
}
