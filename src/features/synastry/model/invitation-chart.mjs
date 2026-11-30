const pillars = ['year', 'month', 'day', 'hour'];
const stems = '甲乙丙丁戊己庚辛壬癸';
const branches = '子丑寅卯辰巳午未申酉戌亥';
const planets = ['Sun', 'Moon', 'Mercury', 'Venus', 'Mars', 'Jupiter', 'Saturn', 'Uranus', 'Neptune', 'Pluto'];
const palaces = ['命宫', '兄弟', '夫妻', '子女', '财帛', '疾厄', '迁移', '仆役', '官禄', '田宅', '福德', '父母'];

function invalid() {
  throw new TypeError('Incomplete invitation chart');
}

function label(value) {
  if (typeof value !== 'string' || !value.length || value.length > 80) invalid();
  return value;
}

function oneOf(value, options) {
  if (typeof value !== 'string' || value.length === 0 || !options.includes(value)
      || (typeof options === 'string' && value.length !== 1)) invalid();
  return value;
}

function longitude(value) {
  if (!Number.isFinite(value) || value < 0 || value >= 360) invalid();
  return value;
}

function list(value, max, project) {
  if (!Array.isArray(value) || value.length > max) invalid();
  return value.map(project);
}

function completeList(value, size, project, key) {
  const entries = list(value, size, project);
  if (entries.length !== size || (key && new Set(entries.map(key)).size !== size)) invalid();
  return entries;
}

function version(value) {
  if (value?.status !== 'complete') invalid();
  return {
    engineName: label(value.engineName),
    engineVersion: label(value.engineVersion),
    rulesetVersion: label(value.rulesetVersion),
    status: 'complete',
  };
}

function stars(value) {
  return list(value, 100, (star) => ({
    name: label(star?.name),
    ...(star.mutagen && { mutagen: oneOf(star.mutagen, '禄权科忌') }),
    ...(star.mutagenOrigin === 'birth_year' && { mutagenOrigin: 'birth_year' }),
    ...(star.brightness && star.brightnessProfile && {
      brightness: label(star.brightness), brightnessProfile: label(star.brightnessProfile),
    }),
  }));
}

export function projectInvitationChart(input, now) {
  if (!input || input.timeKnown === false) invalid();
  const { bazi, ziwei, western } = input;
  return {
    calculatedAt: new Date(now).toISOString(),
    bazi: {
      ...version(bazi),
      pillars: completeList(bazi.pillars, 4, (pillar) => ({
        position: oneOf(pillar?.position, pillars),
        stem: oneOf(pillar.stem, stems),
        branch: oneOf(pillar.branch, branches),
        hiddenStems: pillar.hiddenStems == null ? null : list(pillar.hiddenStems, 3, (stem) => oneOf(stem, stems)),
        shenSha: list(pillar.shenSha ?? [], 100, (hit) => ({
          name: label(hit?.name), sourcePillars: list(hit.sourcePillars, 4, (source) => oneOf(source, pillars)),
        })),
        shenShaComplete: pillar.shenShaComplete === true,
      }), (pillar) => pillar.position),
    },
    ziwei: {
      ...version(ziwei),
      lifePalaceBranch: oneOf(ziwei.lifePalaceBranch, branches),
      bodyPalaceBranch: oneOf(ziwei.bodyPalaceBranch, branches),
      palaces: completeList(ziwei.palaces, 12, (palace) => {
        const name = label(palace?.name);
        oneOf(name, palaces);
        return {
          name, earthlyBranch: oneOf(palace.earthlyBranch, branches),
          majorStars: stars(palace.majorStars), minorStars: stars(palace.minorStars),
          adjectiveStars: stars(palace.adjectiveStars),
          ...(palace.heavenlyStem && palace.stemTransformations && {
            heavenlyStem: oneOf(palace.heavenlyStem, stems),
            stemTransformations: list(palace.stemTransformations, 4, (item) => ({
              marker: oneOf(item?.marker, '禄权科忌'), star: label(item.star),
            })),
          }),
        };
      }, (palace) => palace.earthlyBranch),
    },
    western: {
      ...version(western),
      zodiac: oneOf(western.zodiac, ['tropical']),
      houseSystem: oneOf(western.houseSystem, ['whole-sign']),
      ascendant: longitude(western.ascendant),
      midheaven: longitude(western.midheaven),
      houses: completeList(western.houses, 12, longitude),
      positions: completeList(western.positions, 10, (item) => ({
        planet: oneOf(item?.planet, planets), longitude: longitude(item.longitude),
      }), (item) => item.planet),
    },
  };
}
