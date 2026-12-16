import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../bootstrap/account.dart';
import '../bootstrap/app_updates.dart';
import '../bootstrap/destiny.dart';
import '../bootstrap/divination.dart';
import '../bootstrap/fortune.dart';
import '../bootstrap/synastry.dart';
import '../features/account/account.dart';
import '../features/destiny/destiny.dart';
import '../features/divination/divination.dart';
import '../features/fortune/fortune.dart';
import '../features/social/social.dart';
import '../features/synastry/synastry.dart';
import '../ui/app_background.dart';
import '../ui/interface_language.dart';
import '../ui/tab_dock_appearance.dart';
import '../ui/tab_glyph.dart';
import '../ui/theme.dart';
import 'app_navigation.dart';
import 'app_shell.dart';
import 'synastry_link_launcher.dart'
    if (dart.library.js_interop) 'synastry_link_launcher_web.dart';

export 'app_shell.dart' show JovianTab;

final _localWeb =
    kIsWeb && const {'localhost', '127.0.0.1', '::1'}.contains(Uri.base.host);
final _useSynastrySamples = const bool.hasEnvironment('JOVIAN_SYNASTRY_DEMO')
    ? const bool.fromEnvironment('JOVIAN_SYNASTRY_DEMO')
    : _localWeb;

void main() {
  if (kIsWeb &&
      SynastryInviteLink.parse(
            Uri.base.toString(),
            externalOrigin: synastryExternalOrigin,
          )?.external ==
          true) {
    runApp(
      MaterialApp(
        title: '木星环',
        theme: jovianTheme(Brightness.light),
        darkTheme: jovianTheme(Brightness.dark),
        themeAnimationDuration: Duration.zero,
        builder: (context, child) => JovianAppBackground(child: child!),
        home: SynastryInviteLanding(
          invite: Uri.base,
          openApp: openSynastryWebLink,
          install: synastryInstallUrl,
          iosInstall: synastryIosInstallUrl,
          openInstall: openSynastryWebLink,
        ),
      ),
    );
    return;
  }
  final account = configureAccount();
  // Only the local phone preview emulates insets. Installed apps and
  // ordinary web sessions use the platform and padding reported by Flutter.
  final phone = _localWeb ? Uri.base.queryParameters['previewPhone'] : null;
  final platform = switch (phone) {
    'ios' => TargetPlatform.iOS,
    'android' => TargetPlatform.android,
    _ => null,
  };
  final app = JovianApp(
    onlineGuide: account == null ? configureOnlineGuide() : null,
    account: account,
    readFortuneTime: configureFortuneTime(),
    updates: configureAppUpdates(),
    persistTheme: true,
    themeBuilder: platform == null
        ? jovianTheme
        : (brightness) => jovianTheme(brightness).copyWith(
            platform: platform,
            visualDensity: VisualDensity.standard,
            materialTapTargetSize: MaterialTapTargetSize.padded,
          ),
  );
  if (platform == null) {
    runApp(app);
    return;
  }
  runApp(
    Builder(
      builder: (context) {
        final media = MediaQuery.of(context);
        final portrait = media.orientation == Orientation.portrait;
        final padding = switch (platform) {
          TargetPlatform.iOS =>
            portrait
                ? EdgeInsets.only(
                    top: media.size.width >= 420 ? 59 : 47,
                    bottom: 34,
                  )
                : const EdgeInsets.fromLTRB(47, 0, 47, 21),
          _ =>
            portrait
                ? const EdgeInsets.only(top: 28, bottom: 24)
                : const EdgeInsets.fromLTRB(28, 0, 28, 24),
        };
        return MediaQuery(
          data: media.copyWith(padding: padding, viewPadding: padding),
          child: app,
        );
      },
    ),
  );
}

class JovianApp extends StatefulWidget {
  const JovianApp({
    super.key,
    this.onlineGuide,
    this.account,
    this.readFortuneTime,
    this.updates,
    this.initialTab = JovianTab.destiny,
    this.themeMode = ThemeMode.system,
    this.persistTheme = false,
    this.themeBuilder = jovianTheme,
    this.previewThemeMode,
    this.previewTextScaler,
  });

  final OnlineGuideController? onlineGuide;
  final AccountController? account;
  final Future<DateTime> Function()? readFortuneTime;
  final AppUpdateController? updates;
  final JovianTab initialTab;
  final ThemeMode themeMode;
  final bool persistTheme;
  final ThemeData Function(Brightness) themeBuilder;
  final ThemeMode? previewThemeMode;
  final TextScaler? previewTextScaler;

  @override
  State<JovianApp> createState() => _JovianAppState();
}

class _JovianAppState extends State<JovianApp> with WidgetsBindingObserver {
  static const _appearanceKey = 'jovian.ui.theme.v1';
  static const _languageKey = 'jovian.ui.language.v1';
  static const _appearance = FlutterSecureStorage();
  late final _dockAppearance = TabDockAppearanceController(
    storage: widget.persistTheme ? _appearance : null,
  );
  late final _legacyPreferences = readLegacyDevicePreferences();
  late final _routeParser = JovianRouteParser(
    synastryOrigin: synastryExternalOrigin,
  );
  ({SynastryInviteBindings bindings, VoidCallback close})? _invitations;
  late final _navigation = JovianRouter(
    shell: _shellPage,
    fortune: _fortunePage,
    fortunePermissions: _fortunePermissionsPage,
    synastryInvitation: _invitationPage,
  );
  late final _routeInformation = JovianRouteInformationProvider(
    initialRouteInformation: initialJovianRoute(widget.initialTab),
    navigation: _navigation,
    parser: _routeParser,
  );
  late final _router = RouterConfig<JovianLocation>(
    routeInformationProvider: _routeInformation,
    routeInformationParser: _routeParser,
    routerDelegate: _navigation,
    backButtonDispatcher: RootBackButtonDispatcher(),
  );
  late ThemeMode _themeMode = widget.themeMode;
  InterfaceLanguage _language = InterfaceLanguage.chinese;
  bool _appearanceChanged = false;
  bool _languageChanged = false;
  Future<void> _appearanceWrites = Future<void>.value();
  Future<void> _languageWrites = Future<void>.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectInvitations();
    if (widget.persistTheme) {
      final binding = WidgetsBinding.instance;
      if (!binding.firstFrameRasterized) {
        binding.deferFirstFrame();
        unawaited(_readAppearance().whenComplete(binding.allowFirstFrame));
      } else {
        unawaited(_readAppearance());
      }
      unawaited(_readLanguage());
      unawaited(_dockAppearance.restore());
    }
    _restoreAccount();
  }

  @override
  void didUpdateWidget(covariant JovianApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account != widget.account) {
      _connectInvitations();
      oldWidget.account?.dispose();
      _restoreAccount();
    }
  }

  void _connectInvitations() {
    _invitations?.close();
    final account = widget.account;
    _invitations = account == null
        ? null
        : configureSynastryInvitations(
            account: account,
            openSignIn: (context) => _invitationAccountPage(context, account),
            openGuest: (context) => _invitationAccountPage(context, account),
            openAiSettings: (context) => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => AccountPrivacyPage(
                  account: account,
                  onlyAiPermissions: true,
                ),
              ),
            ),
          );
  }

  Future<void> _invitationAccountPage(
    BuildContext context,
    AccountController account,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => AccountPage(
          account: account,
          standalone: true,
          themeMode: _themeMode,
          onThemeModeChanged: _changeAppearance,
          onWelcomeExit: () {
            if (ModalRoute.isCurrentOf(context) == true) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
    );
  }

  Widget _invitationPage(SynastryInviteLink link) {
    final bindings = _invitations?.bindings;
    if (bindings == null) {
      return _ModuleStatusPage(
        tab: JovianTab.synastry,
        message: supportsSynastryInvitations
            ? '合盘邀请服务暂不可用。'
            : '请在手机版木星环打开合盘邀请。',
      );
    }
    return SynastryInvitationsPage(
      key: ObjectKey(bindings),
      bindings: bindings,
      loadPlaces: loadBirthPlaces,
      calculate: configureSynastryChart(),
      link: link,
    );
  }

  void _restoreAccount() {
    final account = widget.account;
    if (account == null || account.restored) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(widget.account, account)) {
        unawaited(account.initialize());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.account?.checkGuestExpiry();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _routeInformation.dispose();
    _navigation.dispose();
    _invitations?.close();
    _dockAppearance.dispose();
    widget.account?.dispose();
    super.dispose();
  }

  Future<void> _readAppearance() async {
    try {
      final stored = await _appearance
          .read(key: _appearanceKey)
          .onError((_, _) => null);
      final savedMode = ThemeMode.values
          .where((item) => item.name == stored)
          .firstOrNull;
      final legacy = savedMode == null
          ? (await _legacyPreferences)?.appearance
          : null;
      final mode =
          savedMode ??
          ThemeMode.values.where((item) => item.name == legacy).firstOrNull;
      if (mounted && !_appearanceChanged && mode != null) {
        setState(() => _themeMode = mode);
      }
    } catch (_) {
      // The system appearance still works when device storage is unavailable.
    }
  }

  Future<void> _changeAppearance(ThemeMode mode) async {
    _appearanceChanged = true;
    setState(() => _themeMode = mode);
    if (!widget.persistTheme) return;
    _appearanceWrites = _appearanceWrites.then((_) async {
      try {
        await _appearance.write(key: _appearanceKey, value: mode.name);
      } catch (_) {
        // Keep the selected appearance for this session.
      }
    });
    await _appearanceWrites;
  }

  Future<void> _readLanguage() async {
    try {
      final stored = await _appearance
          .read(key: _languageKey)
          .onError((_, _) => null);
      final language =
          InterfaceLanguage.parse(stored) ??
          InterfaceLanguage.parse((await _legacyPreferences)?.language);
      if (mounted && !_languageChanged && language != null) {
        setState(() => _language = language);
      }
    } catch (_) {
      // The default language remains available without device storage.
    }
  }

  void _changeLanguage(InterfaceLanguage language) {
    if (language == _language) return;
    _languageChanged = true;
    setState(() => _language = language);
    if (!widget.persistTheme) return;
    _languageWrites = _languageWrites.then((_) async {
      try {
        await _appearance.write(key: _languageKey, value: language.code);
      } catch (_) {
        // Keep applying the selected language for this session.
      }
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => context.uiLabel('木星环'),
    debugShowCheckedModeBanner: false,
    theme: widget.themeBuilder(Brightness.light),
    darkTheme: widget.themeBuilder(Brightness.dark),
    themeMode: widget.previewThemeMode ?? _themeMode,
    themeAnimationDuration: Duration.zero,
    locale: _language.locale,
    supportedLocales: [
      for (final language in InterfaceLanguage.values) language.locale,
    ],
    localizationsDelegates: const [
      interfaceStringsDelegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    routerConfig: _router,
    builder: (context, child) {
      final nav = switch (widget.account) {
        final account? => NicknameSetupGate(account: account, child: child!),
        null => child!,
      };
      final viewport = TabDockAppearanceScope(
        controller: _dockAppearance,
        child: InterfaceLanguageScope(onChanged: _changeLanguage, child: nav),
      );
      final app = switch (widget.updates) {
        final updates? => AppUpdateHost(
          key: ValueKey(updates),
          updates: updates,
          navigator: _navigation.navigatorKey,
          account: widget.account,
          child: viewport,
        ),
        null => viewport,
      };
      final previewTextScaler = widget.previewTextScaler;
      final preview = previewTextScaler == null
          ? app
          : MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: previewTextScaler),
              child: app,
            );
      final theme = Theme.of(context);
      if (kIsWeb ||
          (theme.platform != TargetPlatform.iOS &&
              theme.platform != TargetPlatform.android)) {
        return JovianAppBackground(child: preview);
      }
      final statusStyle = jovianStatusBarStyle(theme.brightness);
      final background = theme.scaffoldBackgroundColor;
      return JovianAppBackground(
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: theme.platform == TargetPlatform.android
              ? statusStyle.copyWith(
                  systemNavigationBarColor: background,
                  systemNavigationBarDividerColor: background,
                  systemNavigationBarIconBrightness:
                      statusStyle.statusBarIconBrightness,
                  systemNavigationBarContrastEnforced: false,
                )
              : statusStyle,
          child: preview,
        ),
      );
    },
  );

  Widget _shellPage(JovianLocation location) => _accountEntry(
    AccountSectionLinks(
      open: _navigation.openAccountSection,
      protectFromHistory: _navigation.protectAccountSection,
      child: _AppHome(
        key: ObjectKey(widget.account),
        account: widget.account,
        onlineGuide: widget.onlineGuide,
        tab: location.tab,
        profileHistory: location.profileHistory,
        openProfileHistory: _navigation.openProfileHistory,
        closeProfileHistory: _navigation.closeProfileHistory,
        showDock:
            location.sections.lastOrNull?.section != AccountSection.reports,
        allowPageSwipe:
            location.sections.isEmpty && location.profileHistory == null,
        onTabSelected: _navigation.selectTab,
        openFortune: _navigation.openFortune,
        embeddedFortune: _buildInlineFortune,
        openWelcome: _navigation.openWelcome,
        inviteBindings: _invitations?.bindings,
        openSynastryInvite: _navigation.openSynastryInvite,
        sectionsFor: _navigation.sectionsFor,
        onSectionPopped: _navigation.accountSectionPopped,
        themeMode: _themeMode,
        onThemeModeChanged: _changeAppearance,
      ),
    ),
    welcome: location.welcome,
    allowMessageDemo:
        location.tab == JovianTab.messages && location.sections.isEmpty,
  );

  Widget _accountEntry(
    Widget child, {
    bool welcome = false,
    bool allowMessageDemo = false,
  }) {
    final account = widget.account;
    if (account == null) return child;
    return ListenableBuilder(
      key: ObjectKey(account),
      listenable: account,
      child: child,
      builder: (context, admitted) {
        final authorized = account.authorizedSession;
        if (authorized != null && !welcome) return admitted!;
        if (allowMessageDemo &&
            !welcome &&
            (account.restored || account.notice != null)) {
          return admitted!;
        }
        if (welcome && account.memberId != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Router.neglect(context, _navigation.closeWelcome);
            }
          });
          return admitted!;
        }
        if (!account.restored && account.notice == null) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: context.uiLabel('正在检查登录状态…'),
              ),
            ),
          );
        }
        return AccountPage(
          account: account,
          standalone: true,
          themeMode: _themeMode,
          onThemeModeChanged: _changeAppearance,
          onWelcomeExit: welcome
              ? () => Router.neglect(context, _navigation.closeWelcome)
              : null,
        );
      },
    );
  }

  Widget _fortunePage(String? archiveId, FortunePeriod? period) =>
      _accountEntry(
        FortunePage(
          account: widget.account,
          loadDisplay: loadFortuneDisplay,
          readServerTime: widget.readFortuneTime,
          connectOnline: () => configureFortuneOnline(
            widget.readFortuneTime,
            readNativeSession: widget.account?.readNativeSession,
          ),
          archiveId: archiveId,
          restoredPeriod: period,
          openAiPermissions: _navigation.openFortunePermissions,
        ),
      );

  Widget _buildInlineFortune() => FortunePage(
    embedded: true,
    account: widget.account,
    loadDisplay: loadFortuneDisplay,
    readServerTime: widget.readFortuneTime,
    connectOnline: () => configureFortuneOnline(
      widget.readFortuneTime,
      readNativeSession: widget.account?.readNativeSession,
    ),
  );

  Widget _fortunePermissionsPage() => _accountEntry(
    AccountSectionPage(
      account: widget.account,
      target: accountDestination(AccountSection.aiPermissions),
      themeMode: _themeMode,
      onThemeModeChanged: _changeAppearance,
      openAccount: _navigation.openWelcome,
    ),
  );
}

class _AppHome extends StatefulWidget {
  const _AppHome({
    super.key,
    required this.account,
    required this.onlineGuide,
    required this.tab,
    required this.profileHistory,
    required this.openProfileHistory,
    required this.closeProfileHistory,
    required this.showDock,
    required this.allowPageSwipe,
    required this.onTabSelected,
    required this.openFortune,
    required this.embeddedFortune,
    required this.openWelcome,
    required this.inviteBindings,
    required this.openSynastryInvite,
    required this.sectionsFor,
    required this.onSectionPopped,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final AccountController? account;
  final OnlineGuideController? onlineGuide;
  final JovianTab tab;
  final ProfileHistory? profileHistory;
  final ValueChanged<ProfileHistory> openProfileHistory;
  final ValueChanged<ProfileHistory> closeProfileHistory;
  final bool showDock;
  final bool allowPageSwipe;
  final ValueChanged<JovianTab> onTabSelected;
  final void Function(String? archiveId, {FortunePeriod? period}) openFortune;
  final Widget Function() embeddedFortune;
  final VoidCallback openWelcome;
  final SynastryInviteBindings? inviteBindings;
  final ValueChanged<SynastryInviteLink> openSynastryInvite;
  final List<AccountDestination> Function(JovianTab) sectionsFor;
  final void Function(JovianTab, AccountDestination) onSectionPopped;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<_AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends State<_AppHome> {
  // The portable preview serves a temporary guest store at the same origin.
  // Keep the other tabs independent of sign-in and external services.
  AccountController? _offlineProfile;
  String? _scope;
  OnlineGuideController? _guide;
  final _socialReads = ValueNotifier(0);
  bool _messageDetailsVisible = false;
  bool _guideHistoryVisible = false;
  // A scene change only needs to retheme the dock, not rebuild every tab.
  final _synastryDockTheme = ValueNotifier<ThemeData?>(null);
  late final _nightDockTheme = jovianTheme(Brightness.dark);

  void _updateMessageDock(bool hasDetail) {
    if (!mounted || _messageDetailsVisible == hasDetail) return;
    setState(() => _messageDetailsVisible = hasDetail);
  }

  void _updateGuideHistoryVisibility(bool visible) {
    if (!mounted || _guideHistoryVisible == visible) return;
    setState(() => _guideHistoryVisible = visible);
  }

  @override
  void initState() {
    super.initState();
    if (widget.account == null &&
        _localWeb &&
        const bool.fromEnvironment('JOVIAN_OFFLINE_PROFILE')) {
      _offlineProfile = configureAccount(value: '/');
      unawaited(_offlineProfile?.initialize());
    }
    if (widget.account case final account?) {
      account.addListener(_updateGuideOwner);
      _updateGuideOwner();
    }
  }

  void _updateGuideOwner() {
    final account = widget.account!;
    final scope = account.sessionChanging
        ? null
        : account.authorizedSession?.scope;
    if (scope == _scope) return;
    _guide?.dispose();
    setState(() {
      _scope = scope;
      _synastryDockTheme.value = null;
      _guideHistoryVisible = false;
      _guide = scope == null
          ? null
          : configureOnlineGuide(
              ownerScope: scope,
              readNativeSession: account.readNativeSession,
            );
    });
  }

  Future<void> _openGuidePermissions() async {
    final account = widget.account;
    final scope = _scope;
    if (account == null || scope == null) return;
    await account.initialize();
    if (!mounted || !identical(widget.account, account) || _scope != scope)
      return;
    final links = context.getInheritedWidgetOfExactType<AccountSectionLinks>();
    await links?.open(accountDestination(AccountSection.aiPermissions));
  }

  @override
  void dispose() {
    widget.account?.removeListener(_updateGuideOwner);
    _offlineProfile?.dispose();
    _guide?.dispose();
    _socialReads.dispose();
    _synastryDockTheme.dispose();
    super.dispose();
  }

  VoidCallback? _historyReturn(ProfileHistory history) =>
      widget.profileHistory != history
      ? null
      : () =>
            Router.neglect(context, () => widget.closeProfileHistory(history));

  @override
  Widget build(BuildContext context) => JovianShell(
    initialTab: widget.tab,
    dockTheme: widget.tab == JovianTab.synastry ? _synastryDockTheme : null,
    showDock:
        widget.showDock &&
        (widget.tab != JovianTab.messages || !_messageDetailsVisible),
    allowPageSwipe:
        widget.allowPageSwipe &&
        (widget.tab != JovianTab.divination || !_guideHistoryVisible),
    onTabSelected: widget.onTabSelected,
    buildPage: (context, tab, active, selectTab) => switch (tab) {
      JovianTab.destiny => _sectionNavigator(
        context,
        tab,
        active: active,
        child: DestinyPage(
          key: ValueKey(_scope),
          loadPlaces: loadBirthPlaces,
          calculateReading: calculateDestinyReading,
          requestReport: configureDestinyReport(
            readNativeSession: widget.account?.readNativeSession,
          ),
          account: widget.account,
          active: active,
          coveredByPage: ModalRoute.isCurrentOf(context) == false,
          openFortune: widget.openFortune,
          embeddedFortune: widget.embeddedFortune,
          openFortunePeriod: (period) =>
              widget.openFortune(null, period: period),
        ),
      ),
      JovianTab.synastry => SynastryPage(
        key: ValueKey(_scope),
        active: active,
        onNightChanged: (night) =>
            _synastryDockTheme.value = night ? _nightDockTheme : null,
        returnFromHistory: _historyReturn(ProfileHistory.synastry),
        useSampleProfiles: _useSynastrySamples,
        inviteBindings: widget.inviteBindings,
        loadPlaces: loadBirthPlaces,
        account: widget.account,
        calculate: configureSynastryChart(),
        compare: configureSynastryComparison(),
        summarize: configureSynastrySummary(
          readNativeSession: widget.account?.readNativeSession,
        ),
        openAccount: widget.account == null
            ? null
            : () => selectTab(JovianTab.account),
        openDestiny: () => selectTab(JovianTab.destiny),
      ),
      JovianTab.divination => DivinationPage(
        key: ValueKey(_scope),
        onlineGuide: widget.account == null ? widget.onlineGuide : _guide,
        openSynastry: () => selectTab(JovianTab.synastry),
        openAiPermissions: widget.account == null
            ? null
            : _openGuidePermissions,
        active: active,
        returnFromHistory: _historyReturn(ProfileHistory.divination),
        onHistoryVisibilityChanged: _updateGuideHistoryVisibility,
      ),
      JovianTab.messages => _sectionNavigator(
        context,
        tab,
        active: active,
        child: SocialPage(
          account: widget.account,
          active: active,
          openAccount: widget.openWelcome,
          followerAlertReads: _socialReads,
          onDetailVisibilityChanged: _updateMessageDock,
          invitationAction: (body) {
            final link = SynastryInviteLink.fromMessage(body);
            if (link == null) return null;
            return (
              label: '查看合盘邀请',
              open: () => widget.openSynastryInvite(link),
            );
          },
        ),
      ),
      JovianTab.account => switch (widget.account ?? _offlineProfile) {
        final account? => _sectionNavigator(
          context,
          tab,
          active: active,
          child: AccountPage(
            account: account,
            openMessages: () => selectTab(JovianTab.messages),
            openSynastryHistory: () =>
                widget.openProfileHistory(ProfileHistory.synastry),
            openDivinationHistory: () =>
                widget.openProfileHistory(ProfileHistory.divination),
            openWelcome: widget.account == null ? null : widget.openWelcome,
            themeMode: widget.themeMode,
            onThemeModeChanged: widget.onThemeModeChanged,
          ),
        ),
        null => const _ModuleStatusPage(
          tab: JovianTab.account,
          message: '连接账号服务后可登录并查看报告。',
        ),
      },
    },
  );

  Widget _sectionNavigator(
    BuildContext context,
    JovianTab tab, {
    required bool active,
    required Widget child,
  }) => JovianTabNavigator(
    active: active,
    sections: widget.sectionsFor(tab),
    buildSection: (target) => AccountSectionPage(
      account:
          widget.account ?? (tab == JovianTab.account ? _offlineProfile : null),
      target: target,
      themeMode: widget.themeMode,
      onThemeModeChanged: widget.onThemeModeChanged,
      openAccount: widget.openWelcome,
      onFollowerAlertRead: () {
        if (mounted) _socialReads.value++;
      },
    ),
    onSectionPopped: (section) =>
        Router.neglect(context, () => widget.onSectionPopped(tab, section)),
    child: child,
  );
}

class _ModuleStatusPage extends StatelessWidget {
  const _ModuleStatusPage({required this.tab, required this.message});

  final JovianTab tab;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: jovianTabToolbar(context, label: tab.label),
    body: SafeArea(
      top: false,
      child: Padding(
        padding: jovianPagePadding,
        child: Card(
          child: ListTile(leading: TabGlyph(tab.glyph), title: Text(message)),
        ),
      ),
    ),
  );
}
