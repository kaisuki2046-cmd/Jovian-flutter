// GENERATED from src/features/fortune/control/facts/context.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v23_context_factLayerVersion = "fortune-calculation-fact-layer-v1.612";
dynamic v23_context_factPolicies = <String, dynamic>{
  "bazi": <String, dynamic>{
    "engine": "lunar-javascript",
    "version": "1.7.8",
    "rules": "fortune-bazi-layers-beijing-sect2-v2",
    "timeZone": "Asia/Shanghai",
    "boundary": "立春换年、十二节换月、23:00换日",
    "provisionalStartSect": 2,
    "luckSelectionPolicy": "archived-table-recomputed-sect2-v1",
    "rootPolicy": "same-element-hidden-qi-v1",
    "sourceContextPolicy": v37_bazi_source_context_baziSourceContextPolicy,
    "luRootlessDayPolicy": v92_bazi_lu_rootless_luRootlessDayPolicy,
    "smthMonthCasePolicy": v94_bazi_smth_month_cases_smthMonthCasePolicy,
    "smthHourBladePolicy": v95_bazi_smth_hour_blade_smthHourBladePolicy,
    "annualLuckPolicy": v74_bazi_annual_luck_baziAnnualLuckPolicy,
    "smthMonthDutyPolicy": v77_bazi_smth_month_duty_smthMonthDutyPolicy,
    "smthSealHurtingPolicy": v78_bazi_smth_seal_hurting_smthSealHurtingPolicy,
    "smthOfficerMixPolicy": v79_bazi_smth_officer_mix_smthOfficerMixPolicy,
    "schoolPolicy": v81_bazi_school_baziSchoolPolicy,
    "schoolExamPolicy": v75_bazi_school_exam_baziSchoolExamPolicy,
    "fateClearPolicy": v83_bazi_fateclear_fateClearBaziPolicy,
    "minorLuckPolicy": v82_bazi_minor_luck_baziMinorLuckPolicy,
    "zpqzLuckPolicy": v90_bazi_zpqz_zpqzLuckPolicy,
    "zpqzRootPairingPolicy": v90_bazi_zpqz_zpqzRootPairingPolicy,
    "zpqzMovingPolicy": v97_bazi_zpqz_relations_zpqzMovingPolicy,
    "zpqzStemPolicy": v100_bazi_zpqz_stems_zpqzStemPolicy,
    "zpqzMonthPolicy": v99_bazi_zpqz_month_zpqzMonthPolicy,
    "zpqzSealFoodPolicy": v101_bazi_zpqz_seal_food_zpqzSealFoodPolicy,
    "zpqzFoodKillerPolicy": v106_bazi_zpqz_food_killer_zpqzFoodKillerPolicy,
    "zpqzKillerOrderPolicy": v108_bazi_zpqz_killer_order_zpqzKillerOrderPolicy,
    "zpqzWealthPolicy": v109_bazi_zpqz_wealth_zpqzWealthPolicy,
    "zpqzOfficerPolicy": v110_bazi_zpqz_officer_zpqzOfficerPolicy,
    "annualRelationPolicy": v91_bazi_annual_relations_baziAnnualRelationPolicy,
  },
  "ziwei": <String, dynamic>{
    "engine": "iztro",
    "version": "2.6.5",
    "rules": "standard-new-year-leap-split-late-zi-current-v1",
    "timeZone": "Asia/Shanghai",
    "boundary": "农历新年、北京午夜、闰月第十六日",
    "config": v25_ziwei_flows_ziweiFlowConfig,
    "sourceProfiles": <dynamic>[
      v27_ziwei_ling_lingZiweiPolicy,
      v30_ziwei_quanshu_quanshuZiweiPolicy,
      v66_ziwei_yun_yunZiweiPolicy,
      v34_ziwei_kongjie_quanshuKongJiePolicy,
      v35_ziwei_source_support_quanshuSupportPolicy,
      v45_ziwei_source_year_quanshuYearPolicy,
      v58_ziwei_doujun_months_quanshuDoujunMonthPolicy,
      v41_ziwei_firebell_quanshuFireBellPolicy,
      v40_ziwei_body_limits_quanshuBodyLimitPolicy,
      v102_ziwei_horse_voids_quanshuHorseVoidPolicy,
      v56_ziwei_tiger_layers_quanshuTigerPolicy,
      v103_ziwei_yang_taboos_quanshuYangTabooPolicy,
      v38_ziwei_killer_echo_quanshuKillerEchoPolicy,
      v43_ziwei_limit_chapter_quanshuLimitChapterPolicy,
      v46_ziwei_transform_limits_quanshuTransformLimitPolicy,
      v47_ziwei_limit_combinations_quanshuLimitCombinationPolicy,
      v48_ziwei_annual_sha_quanshuAnnualShaPolicy,
      v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy,
      v50_ziwei_limit_branches_quanshuLimitBranchesPolicy,
      v51_ziwei_limit_timing_quanshuLimitTimingPolicy,
      v52_ziwei_year_and_limits_quanshuYearAndLimitsPolicy,
      v59_ziwei_shangshi_limits_quanshuShangShiLimitPolicy,
      v44_ziwei_kongjie_limits_quanshuKongJieLimitPolicy,
      v53_ziwei_limit_verse_contacts_quanshuLimitVerseContactPolicy,
      v54_ziwei_solar_wu_po_limits_quanshuSolarWuPoPolicy,
      v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy,
      v57_ziwei_year_encounters_quanshuYearEncountersPolicy,
      v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounterPolicy,
    ],
  },
  "western": <String, dynamic>{
    "engine": "astronomy-engine",
    "version": "2.1.19",
    "rules": "fortune-western-calculation-v2",
    "timeZone": "UTC",
    "zodiac": "tropical",
    "coordinateFrame": "geocentric apparent ecliptic of date",
    "houseSystem": "whole-sign",
    "orbPolicy": v24_solar_transits_westernOrbPolicy,
    "searchPolicy": v24_solar_transits_westernSearchPolicy,
    "progressionPolicy": v26_western_progressions_progressionPolicy,
    "sourceHousePolicy": v36_western_houses_westernHousePolicy,
    "sourceTimePolicies": <dynamic>[
      v60_ptolemy_times_ptolemyTimePolicy,
      v63_western_time_links_westernTimeLinksPolicy,
      v64_sepharial_lunation_sepharialLunationPolicy,
    ],
    "sourceContextPolicy": v67_leo_source_context_leoSourcePolicy,
    "lunarConditionPolicy": v70_leo_lunar_conditions_leoLunarConditionPolicy,
    "leoNatalAspectPolicy": v69_leo_natal_aspects_leoNatalAspectPolicy,
    "leoNatalTransitPolicy": v72_leo_transit_natal_leoNatalTransitPolicy,
    "leoJupiterHousePolicy": v72_leo_transit_natal_leoJupiterHousePolicy,
    "lunarHousePolicy": v80_leo_lunar_houses_leoLunarHousePolicy,
    "ascendantPolicy": v73_leo_ascendant_leoAscendantPolicy,
    "lillyReturnPolicy": v86_lilly_returns_lillyReturnPolicy,
    "lillySeventhReturnPolicy": v86_lilly_returns_lillySeventhReturnPolicy,
    "heindelSourcePolicy": v96_heindel_source_context_heindelSourcePolicy,
    "leoJupiterLuminaryPolicy": v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy,
    "heindelJupiterRepeatPolicy": v105_heindel_jupiter_repeats_heindelJupiterRepeatPolicy,
    "timePrecision": "second",
  },
  "almanac": <String, dynamic>{
    "engine": "lunar-javascript",
    "version": "1.7.8",
    "rules": "fortune-almanac-beijing-noon-v1",
    "timeZone": "Asia/Shanghai",
  },
};
dynamic v23_context_createWriter(dynamic self, List argv) {
  dynamic $method = arg(argv, 0);
  dynamic $input = arg(argv, 1);
  dynamic $reference = arg(argv, 2);
  dynamic $runId = arg(argv, 3);
  dynamic $rawFacts = <dynamic>[];
  dynamic $facts = <dynamic>[];
  dynamic $policy = get(v23_context_factPolicies, keyOf($method));
  dynamic $raw = (dynamic self, List argv) {
    dynamic $payload = arg(argv, 0);
    dynamic $id = plus(plus(plus(plus($runId, ":"), $method), ":raw:"), get($rawFacts, "length"));
    invoke($rawFacts, "push", <dynamic>[
      <String, dynamic>{"rawFactId": $id, "method": $method, "payload": $payload},
    ]);
    return $id;
    return absent;
  };
  dynamic $add(dynamic self, List argv) {
    dynamic $range = arg(argv, 0);
    dynamic $record = arg(argv, 1);
    dynamic $sourceFactIds = argv.skip(2).toList();
    final temp1 = callFn(v19_fact_time_context_utcRange, <dynamic>[get($range, "start"), get($range, "end")]);
    dynamic $startInstant = get(temp1, "startInstant");
    dynamic $endInstantExclusive = get(temp1, "endInstantExclusive");
    invoke($facts, "push", <dynamic>[
      <String, dynamic>{
        "factId": plus(plus(plus(plus($runId, ":"), $method), ":"), get($facts, "length")),
        "calculationRunId": $runId,
        "profileId": (truth(($method == "almanac")) ? absent : maybeGet($reference, "profileId")),
        "natalChartSnapshotId": (truth(($method == "almanac")) ? absent : maybeGet($reference, "snapshotId")),
        "periodType": get($input, "periodType"),
        "method": $method,
        "activeFrom": $startInstant,
        "activeTo": $endInstantExclusive,
        "timePrecision": "range",
        "timeZone": get($policy, "timeZone"),
        "sourceEngine": get($policy, "engine"),
        "engineVersion": get($policy, "version"),
        "rulesetVersion": get($policy, "rules"),
        "completeness": "complete",
        "warnings": <dynamic>[],
        ...fields($record),
        "sourceFactIds": $sourceFactIds,
      },
    ]);
    return absent;
  }

  return <String, dynamic>{"raw": $raw, "add": $add, "facts": $facts, "rawFacts": $rawFacts};
  return absent;
}
