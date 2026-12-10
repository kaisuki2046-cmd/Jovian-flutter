import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../features/account/account.dart';
import '../features/synastry/synastry.dart' show SynastryInviteLink;
import '../ui/swipe_back.dart';
import 'app_browser_history.dart';
import 'app_shell.dart';

enum ProfileHistory {
  synastry(JovianTab.synastry, '/account/synastry-history'),
  divination(JovianTab.divination, '/account/divination-history');

  const ProfileHistory(this.tab, this.path);

  final JovianTab tab;
  final String path;
}

class JovianLocation {
  const JovianLocation(
    this.tab, {
    this.fortunePath,
    this.archiveId,
    this.fortunePeriod,
    this.fortunePermissionsPeriod,
    this.selectedCharts,
    this.synastryInvite,
    this.legacyFortuneLink = false,
    this.welcome = false,
    this.profileHistory,
    this.sections = const [],
  });

  final JovianTab tab;
  final String? fortunePath;
  final String? archiveId;
  final FortunePeriod? fortunePeriod;
  final FortunePeriod? fortunePermissionsPeriod;
  final ChartArchiveSelection? selectedCharts;
  final SynastryInviteLink? synastryInvite;
  final bool legacyFortuneLink;
  final bool welcome;
  final ProfileHistory? profileHistory;
  final List<AccountDestination> sections;

  @override
  bool operator ==(Object other) =>
      other is JovianLocation &&
      tab == other.tab &&
      fortunePath == other.fortunePath &&
      archiveId == other.archiveId &&
      fortunePeriod == other.fortunePeriod &&
      fortunePermissionsPeriod == other.fortunePermissionsPeriod &&
      selectedCharts == other.selectedCharts &&
      synastryInvite == other.synastryInvite &&
      legacyFortuneLink == other.legacyFortuneLink &&
      welcome == other.welcome &&
      profileHistory == other.profileHistory &&
      listEquals(sections, other.sections);

  @override
  int get hashCode => Object.hash(
    tab,
    fortunePath,
    archiveId,
    fortunePeriod,
    fortunePermissionsPeriod,
    selectedCharts,
    synastryInvite,
    legacyFortuneLink,
    welcome,
    profileHistory,
    Object.hashAll(sections),
  );
}

const _fortunePaths = {'/fortune', '/modules/fortune'};
const _chartsPath = '/account/reading-profile';
const _directInvitePath = '/modules/synastry/invite/';
const _destinyReportPath = '/destiny/reports';
const _tabAliases = {
  '/destiny': JovianTab.destiny,
  '/modules/destiny': JovianTab.destiny,
  '/modules/divination': JovianTab.divination,
  '/modules/social': JovianTab.messages,
  '/modules/account': JovianTab.account,
};
final _archiveId = RegExp(r'^[a-f0-9]{64}$');
final _profileId = RegExp(r'^[A-Za-z0-9_-]{1,128}$');
final _archiveScope = RegExp(r'^(member|guest):[A-Za-z0-9_-]{1,128}$');
final _sections = {
  for (final section in AccountSection.values) section.slug: section,
};

String _routePath(Uri uri) {
  final path = uri.path;
  return path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
}

String? _readFortuneArchive(RouteInformation information) {
  final requested = information.uri.queryParametersAll['snapshotId'];
  if (requested != null) {
    final id = requested.singleOrNull;
    // Keep invalid explicit selections in the existing missing-chart state.
    return id != null && _archiveId.hasMatch(id) ? id : '';
  }
  final state = information.state;
  return state is String && (state.isEmpty || _archiveId.hasMatch(state))
      ? state
      : null;
}

AccountSection? _accountSection(String path) => path.startsWith('/account/')
    ? _sections[path.substring('/account/'.length)]
    : null;

JovianTab _sectionTab(AccountSection section) => switch (section) {
  AccountSection.findUser ||
  AccountSection.newFollowers ||
  AccountSection.socialReports ||
  AccountSection.socialModeration => JovianTab.messages,
  _ => JovianTab.account,
};

List<AccountDestination> _defaultTrail(AccountSection section) {
  final parent = switch (section) {
    AccountSection.phone ||
    AccountSection.password ||
    AccountSection.identity ||
    AccountSection.deletion => AccountSection.security,
    AccountSection.security ||
    AccountSection.privacy ||
    AccountSection.agreements ||
    AccountSection.appearance ||
    AccountSection.language ||
    AccountSection.about => AccountSection.settings,
    AccountSection.aiPermissions ||
    AccountSection.privacyRights ||
    AccountSection.profilePreview ||
    AccountSection.socialPrivacy => AccountSection.privacy,
    _ => null,
  };
  return parent == null
      ? const []
      : [..._defaultTrail(parent), accountDestination(parent)];
}

RouteInformation initialJovianRoute(JovianTab fallback) {
  final platformRoute = Uri.tryParse(
    WidgetsBinding.instance.platformDispatcher.defaultRouteName,
  );
  if (platformRoute != null && platformRoute.path != '/') {
    final path = _routePath(platformRoute);
    return RouteInformation(
      uri: platformRoute,
      state: _fortunePaths.contains(path) || path == _chartsPath
          ? currentBrowserRouteState()
          : null,
    );
  }
  if (kIsWeb && Uri.base.fragment.isEmpty) {
    final base = Uri.base;
    final path = _routePath(base);
    if (path != '/' &&
        (_fortunePaths.contains(path) ||
            path == '/welcome' ||
            path.startsWith(_directInvitePath) ||
            path == _destinyReportPath ||
            _tabAliases.containsKey(path) ||
            path.startsWith('/account/') ||
            JovianTab.values.any((tab) => tab.path == path))) {
      return RouteInformation(
        uri: Uri(
          path: path,
          queryParameters: base.hasQuery ? base.queryParametersAll : null,
        ),
      );
    }
  }
  return RouteInformation(uri: Uri(path: fallback.path));
}

class JovianRouteParser extends RouteInformationParser<JovianLocation> {
  const JovianRouteParser({this.synastryOrigin});

  final Uri? synastryOrigin;

  @override
  Future<JovianLocation> parseRouteInformation(RouteInformation information) =>
      SynchronousFuture(_read(information));

  JovianLocation _read(RouteInformation information) {
    final path = _routePath(information.uri);
    final state = information.state;
    final uri = information.uri;
    final invite = SynastryInviteLink.parse(
      !uri.hasAuthority && uri.path.startsWith(_directInvitePath)
          ? 'jovian://synastry/invite/${uri.toString().substring(_directInvitePath.length)}'
          : uri.toString(),
      externalOrigin: synastryOrigin,
    );
    if (invite != null) {
      final tab = !invite.external && state == JovianTab.messages.name
          ? JovianTab.messages
          : JovianTab.synastry;
      return JovianLocation(tab, synastryInvite: invite);
    }
    if (_fortunePaths.contains(path)) {
      final query = information.uri.queryParametersAll;
      FortunePeriod? readPeriod(String key) {
        final name = query[key]?.singleOrNull;
        return FortunePeriod.values
            .where((period) => period.name == name)
            .firstOrNull;
      }

      return JovianLocation(
        JovianTab.destiny,
        fortunePath: path,
        archiveId: _readFortuneArchive(information),
        fortunePeriod: readPeriod('period'),
        fortunePermissionsPeriod: readPeriod('aiPermissions'),
        legacyFortuneLink: query.containsKey('snapshotId'),
      );
    }
    if (state
        case {'chartArchiveId': final String id, 'scope': final String scope}
        when path == _chartsPath &&
            _archiveId.hasMatch(id) &&
            _archiveScope.hasMatch(scope)) {
      return JovianLocation(
        JovianTab.destiny,
        selectedCharts: (id: id, scope: scope),
      );
    }
    if (path == '/welcome')
      return const JovianLocation(JovianTab.destiny, welcome: true);
    if (path == _destinyReportPath) {
      return JovianLocation(
        JovianTab.destiny,
        sections: [accountDestination(AccountSection.reports)],
      );
    }
    for (final history in ProfileHistory.values) {
      if (history.path == path) {
        return JovianLocation(history.tab, profileHistory: history);
      }
    }
    final section = _accountSection(path);
    if (section == AccountSection.socialProfile) {
      final query = information.uri.queryParameters;
      final from = switch (_sections[query['from']]) {
        AccountSection.followers => AccountSection.followers,
        AccountSection.following => AccountSection.following,
        AccountSection.newFollowers => AccountSection.newFollowers,
        _ => AccountSection.findUser,
      };
      final id = query['id'];
      return JovianLocation(
        _sectionTab(from),
        sections: [
          accountDestination(from),
          if (id != null && _profileId.hasMatch(id))
            accountDestination(section!, profileId: id),
        ],
      );
    }
    if (section != null) {
      final tab = _sectionTab(section);
      final trail =
          _restoreTrail(state, section, tab) ?? _defaultTrail(section);
      return JovianLocation(
        tab,
        sections: [...trail, accountDestination(section)],
      );
    }
    if (path.startsWith('/account/'))
      return const JovianLocation(JovianTab.account);
    return JovianLocation(
      _tabAliases[path] ??
          JovianTab.values.where((tab) => tab.path == path).firstOrNull ??
          JovianTab.destiny,
    );
  }

  List<AccountDestination>? _restoreTrail(
    Object? state,
    AccountSection current,
    JovianTab tab,
  ) {
    if (state is! List || state.length > 4) return null;
    final sections = <AccountDestination>[];
    for (final slug in state) {
      final section = _sections[slug];
      if (section == null ||
          section == current ||
          section == AccountSection.socialProfile ||
          _sectionTab(section) != tab) {
        return null;
      }
      final destination = accountDestination(section);
      if (sections.contains(destination)) return null;
      sections.add(destination);
    }
    return sections;
  }

  @override
  RouteInformation restoreRouteInformation(JovianLocation configuration) {
    if (configuration.synastryInvite case final invite?) {
      return RouteInformation(
        uri: invite.external
            ? synastryOrigin!.resolve('/invites/synastry/${invite.value}')
            : Uri(path: '$_directInvitePath${invite.value}'),
        state: configuration.tab.name,
      );
    }
    if (configuration.selectedCharts case final selection?) {
      return RouteInformation(
        uri: Uri(path: _chartsPath),
        state: {'chartArchiveId': selection.id, 'scope': selection.scope},
      );
    }
    if (configuration.profileHistory case final history?) {
      return RouteInformation(uri: Uri(path: history.path));
    }
    final sections = configuration.sections;
    if (sections.isNotEmpty) {
      final target = sections.last;
      final id = target.profileId;
      return RouteInformation(
        uri: Uri(
          path:
              configuration.tab == JovianTab.destiny &&
                  target.section == AccountSection.reports
              ? _destinyReportPath
              : '/account/${target.section.slug}',
          queryParameters: id == null
              ? null
              : {
                  'id': id,
                  'from': sections.length == 1
                      ? 'find-user'
                      : sections[sections.length - 2].section.slug,
                },
        ),
        state: [
          for (final parent in sections.take(sections.length - 1))
            parent.section.slug,
        ],
      );
    }
    final query = {
      if (configuration.legacyFortuneLink)
        'snapshotId': configuration.archiveId,
      if (configuration.fortunePeriod case final period?) 'period': period.name,
      if (configuration.fortunePermissionsPeriod case final period?)
        'aiPermissions': period.name,
    };
    return RouteInformation(
      uri: Uri(
        path:
            configuration.fortunePath ??
            (configuration.welcome ? '/welcome' : configuration.tab.path),
        queryParameters: query.isEmpty ? null : query,
      ),
      state: configuration.archiveId,
    );
  }
}

class JovianRouteInformationProvider extends PlatformRouteInformationProvider {
  JovianRouteInformationProvider({
    required super.initialRouteInformation,
    required this.navigation,
    required this.parser,
  }) : _reportedUri = initialRouteInformation.uri,
       _acceptedEntry = kIsWeb ? currentBrowserEntry() ?? 0 : null;

  final JovianRouter navigation;
  final JovianRouteParser parser;
  Uri _reportedUri;
  int? _acceptedEntry;
  ({RouteInformation route, int? entry})? _pending;
  bool _deciding = false;
  bool _returning = false;
  bool _closed = false;

  RouteInformation _unwrap(RouteInformation information) {
    final state = information.state;
    return state is Map && state['jovianEntry'] is num
        ? RouteInformation(uri: information.uri, state: state['routeState'])
        : information;
  }

  @override
  RouteInformation get value => _unwrap(super.value);

  @override
  void routerReportsNewRouteInformation(
    RouteInformation route, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    if (_deciding || _returning) return;
    final entry = _acceptedEntry;
    if (entry == null) {
      super.routerReportsNewRouteInformation(route, type: type);
      return;
    }
    final replace = switch (type) {
      RouteInformationReportingType.neglect => true,
      RouteInformationReportingType.navigate => false,
      RouteInformationReportingType.none => _reportedUri == route.uri,
    };
    _reportedUri = route.uri;
    _acceptedEntry = replace ? entry : entry + 1;
    super.routerReportsNewRouteInformation(
      RouteInformation(
        uri: route.uri,
        state: {'jovianEntry': _acceptedEntry, 'routeState': route.state},
      ),
      type: replace
          ? RouteInformationReportingType.neglect
          : RouteInformationReportingType.navigate,
    );
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation route) async {
    if (_returning || _closed) return true;
    _pending = (route: _unwrap(route), entry: currentBrowserEntry());
    if (_deciding) return true;
    _deciding = true;
    final confirmed = <AccountDestination>{};
    var requested = _pending!;
    var permission = await navigation._allowHistoryNavigation(
      parser._read(requested.route),
      confirmed,
    );
    while (!_closed && permission && !identical(requested, _pending)) {
      requested = _pending!;
      permission = await navigation._allowHistoryNavigation(
        parser._read(requested.route),
        confirmed,
      );
    }
    _deciding = false;
    if (_closed) return true;
    requested = _pending!;
    _pending = null;

    if (!permission) {
      final from = requested.entry;
      final to = _acceptedEntry;
      if (from != null && to != null && from != to) {
        // Keep the browser stack intact on cancellation, including Forward.
        _returning = true;
        try {
          await moveBrowserHistory(to - from);
        } finally {
          _returning = false;
        }
      }
      return true;
    }

    _reportedUri = requested.route.uri;
    _acceptedEntry = requested.entry ?? _acceptedEntry;
    return super.didPushRouteInformation(requested.route);
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}

class JovianRouter extends RouterDelegate<JovianLocation>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<JovianLocation> {
  JovianRouter({
    required this.shell,
    required this.fortune,
    required this.fortunePermissions,
    required this.archivedCharts,
    required this.synastryInvitation,
  });

  final Widget Function(JovianLocation) shell;
  final Widget Function(String?, FortunePeriod?) fortune;
  final Widget Function() fortunePermissions;
  final Widget Function(ChartArchiveSelection) archivedCharts;
  final Widget Function(SynastryInviteLink) synastryInvitation;

  static const _welcomeKey = ValueKey('jovian-welcome');
  static const _fortuneKey = ValueKey('jovian-fortune');
  static const _chartsKey = ValueKey('jovian-archived-charts');
  static const _synastryInviteKey = ValueKey('jovian-synastry-invite');
  static const _fortunePermissionsKey = ValueKey('jovian-fortune-permissions');

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  JovianLocation _location = const JovianLocation(JovianTab.destiny);
  JovianLocation? _welcomeOrigin;
  final _sectionsByTab = <JovianTab, List<AccountDestination>>{};
  final _pendingSections = <(JovianTab, AccountDestination), Completer<void>>{};
  final _accountLeaveGuards = <AccountDestination, Future<bool> Function()>{};

  bool _leavesAccount(JovianLocation next) =>
      _location.tab == JovianTab.account &&
      next.tab != JovianTab.account &&
      !next.welcome;

  VoidCallback protectAccountSection(
    AccountDestination section,
    Future<bool> Function() guard,
  ) {
    _accountLeaveGuards[section] = guard;
    return () {
      if (identical(_accountLeaveGuards[section], guard)) {
        _accountLeaveGuards.remove(section);
      }
    };
  }

  Future<bool> _allowHistoryNavigation(
    JovianLocation next,
    Set<AccountDestination> confirmed,
  ) async {
    if (_accountLeaveGuards.isEmpty || _location == next) return true;
    final removed = next.welcome
        ? _accountLeaveGuards.keys.toList()
        : _leavesAccount(next)
        ? sectionsFor(JovianTab.account)
        : sectionsFor(
            next.tab,
          ).where((section) => !next.sections.contains(section)).toList();
    for (final section in removed.reversed) {
      final guard = _accountLeaveGuards[section];
      if (guard == null || confirmed.contains(section)) continue;
      if (!await guard()) return false;
      confirmed.add(section);
    }
    return true;
  }

  @override
  JovianLocation get currentConfiguration => _location;

  List<AccountDestination> sectionsFor(JovianTab tab) =>
      _sectionsByTab[tab] ?? const [];

  Future<void> selectTab(JovianTab tab) async {
    final previous = _location;
    final next = JovianLocation(tab, sections: sectionsFor(tab));
    if (_leavesAccount(next) &&
        _accountLeaveGuards.isNotEmpty &&
        (!await _allowHistoryNavigation(next, {}) ||
            !identical(_location, previous))) {
      return;
    }
    _navigate(next);
  }

  void openProfileHistory(ProfileHistory history) =>
      _navigate(JovianLocation(history.tab, profileHistory: history));

  void closeProfileHistory(ProfileHistory history) {
    if (_location.profileHistory == history) selectTab(JovianTab.account);
  }

  void openFortune(String? archiveId, {FortunePeriod? period}) => _navigate(
    JovianLocation(
      JovianTab.destiny,
      fortunePath: '/fortune',
      archiveId: archiveId,
      fortunePeriod: period,
    ),
  );

  void openChartArchive(ChartArchiveSelection selection) =>
      _navigate(JovianLocation(JovianTab.destiny, selectedCharts: selection));

  void openSynastryInvite(SynastryInviteLink link) => _navigate(
    JovianLocation(
      _location.tab,
      sections: _location.sections,
      synastryInvite: link,
    ),
  );

  void openFortunePermissions(FortunePeriod period) =>
      _setFortunePermissions(period);

  void _setFortunePermissions(FortunePeriod? period) {
    final path = _location.fortunePath;
    if (path == null) return;
    _navigate(
      JovianLocation(
        _location.tab,
        fortunePath: path,
        archiveId: _location.archiveId,
        legacyFortuneLink: _location.legacyFortuneLink,
        fortunePeriod: period == null
            ? _location.fortunePermissionsPeriod ?? _location.fortunePeriod
            : _location.fortunePeriod,
        fortunePermissionsPeriod: period,
      ),
    );
  }

  void closeWelcome() {
    if (!_location.welcome) return;
    _navigate(_welcomeOrigin ?? const JovianLocation(JovianTab.destiny));
  }

  void openWelcome() {
    if (_location.welcome) return;
    _welcomeOrigin = _location;
    _navigate(const JovianLocation(JovianTab.destiny, welcome: true));
  }

  Future<void> openAccountSection(AccountDestination section) {
    final tab = switch (section.section) {
      AccountSection.socialProfile => _location.tab,
      AccountSection.reports when _location.tab == JovianTab.destiny =>
        JovianTab.destiny,
      _ => _sectionTab(section.section),
    };
    final sections = sectionsFor(tab);
    final previous = sections.indexOf(section);
    final completion = _pendingSections.putIfAbsent((
      tab,
      section,
    ), Completer<void>.new);
    _navigate(
      JovianLocation(
        tab,
        sections: previous < 0
            ? [...sections, section]
            : sections.sublist(0, previous + 1),
      ),
    );
    return completion.future;
  }

  void accountSectionPopped(JovianTab tab, AccountDestination section) {
    final sections = sectionsFor(tab);
    if (_location.tab == tab && sections.lastOrNull == section) {
      _navigate(
        JovianLocation(tab, sections: sections.sublist(0, sections.length - 1)),
      );
    }
  }

  void _storeLocation(JovianLocation next) {
    if (!next.welcome) _welcomeOrigin = null;
    final tab = next.tab;
    final resetAccount = _leavesAccount(next);
    if (resetAccount) _sectionsByTab.remove(JovianTab.account);
    _location = next;
    _sectionsByTab[tab] = next.sections;
    final removed = [
      for (final key in _pendingSections.keys)
        if ((key.$1 == tab && !next.sections.contains(key.$2)) ||
            (resetAccount && key.$1 == JovianTab.account))
          key,
    ];
    for (final key in removed) {
      _pendingSections.remove(key)!.complete();
    }
  }

  void _navigate(JovianLocation next) {
    if (_location == next) return;
    _storeLocation(next);
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(JovianLocation configuration) {
    if (_location.welcome && configuration.synastryInvite != null) {
      if (_welcomeOrigin?.synastryInvite != configuration.synastryInvite) {
        _welcomeOrigin = configuration;
      }
      return SynchronousFuture(null);
    }
    if (_location != configuration) {
      navigatorKey.currentState?.popUntil((route) => route.settings is Page);
      _storeLocation(configuration);
    }
    return SynchronousFuture(null);
  }

  @override
  Future<bool> popRoute() async {
    if (await super.popRoute()) return true;
    if (_location.profileHistory case final history?) {
      closeProfileHistory(history);
      return true;
    }
    if (_location.tab == JovianTab.destiny) return false;
    selectTab(JovianTab.destiny);
    return true;
  }

  @override
  void dispose() {
    for (final section in _pendingSections.values) {
      section.complete();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final welcomeOrigin = _location.welcome ? _welcomeOrigin : null;
    final underneath = welcomeOrigin ?? _location;
    return JovianViewport(
      fullWidth: _location.tab == JovianTab.synastry,
      child: NavigatorSwipeBack(
        navigator: navigatorKey,
        onFallback: _location.profileHistory == null
            ? null
            : () {
                if (_location.profileHistory case final history?) {
                  Router.neglect(context, () => closeProfileHistory(history));
                }
              },
        child: Navigator(
          key: navigatorKey,
          pages: [
            MaterialPage<void>(
              key: const ValueKey('jovian-home'),
              name: underneath.tab.path,
              child: shell(underneath),
            ),
            if (underneath.fortunePath case final path?)
              MaterialPage<void>(
                key: _fortuneKey,
                name: path,
                child: fortune(
                  underneath.archiveId,
                  underneath.fortunePermissionsPeriod ??
                      underneath.fortunePeriod,
                ),
              ),
            // Keep exact chart selections and real invitations in the root stack.
            if (underneath.selectedCharts case final selection?)
              MaterialPage<void>(
                key: _chartsKey,
                name: _chartsPath,
                child: archivedCharts(selection),
              ),
            if (underneath.synastryInvite case final invite?)
              MaterialPage<void>(
                key: _synastryInviteKey,
                child: synastryInvitation(invite),
              ),
            if (underneath.fortunePermissionsPeriod != null)
              MaterialPage<void>(
                key: _fortunePermissionsKey,
                child: fortunePermissions(),
              ),
            if (welcomeOrigin != null)
              MaterialPage<void>(
                key: _welcomeKey,
                name: '/welcome',
                child: shell(_location),
              ),
          ],
          onDidRemovePage: (page) {
            if (page.key == _welcomeKey && _location.welcome) {
              Router.neglect(context, closeWelcome);
            }
            if (page.key == _fortunePermissionsKey &&
                _location.fortunePermissionsPeriod != null) {
              Router.neglect(context, () => _setFortunePermissions(null));
            }
            if (page.key == _synastryInviteKey &&
                _location.synastryInvite != null) {
              Router.neglect(context, () => selectTab(_location.tab));
            }
            if ((page.key == _fortuneKey && _location.fortunePath != null) ||
                (page.key == _chartsKey && _location.selectedCharts != null)) {
              Router.neglect(context, () => selectTab(JovianTab.destiny));
            }
          },
        ),
      ),
    );
  }
}
