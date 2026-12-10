import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

import '../../../../ui/theme.dart';
import '../../history/model/guest_report_selection.dart';
import '../../model/account_section.dart';
import '../../settings/model/agreements.dart';
import '../../profile/view/profile_dashboard.dart';
import '../../settings/view/account_settings_page.dart';
import '../../../compliance/agreements.dart';
import '../../settings/view/agreement_confirmation_dialog.dart';
import '../../view/account_section_links.dart';
import '../control/account_controller.dart';
import '../model/password.dart';
import '../model/session.dart';
import 'deletion_receipt_notice.dart';
import 'password_recovery_dialog.dart';
import 'welcome_art.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.account,
    this.standalone = false,
    this.active = true,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
    this.openMessages,
    this.openSynastryHistory,
    this.openDivinationHistory,
    this.openWelcome,
    this.onWelcomeExit,
    this.guestReports,
  });

  final AccountController account;
  final bool standalone;
  final bool active;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final VoidCallback? openMessages;
  final VoidCallback? openSynastryHistory;
  final VoidCallback? openDivinationHistory;
  final VoidCallback? openWelcome;
  final VoidCallback? onWelcomeExit;
  final GuestReportSelection? guestReports;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

enum _WelcomePane { landing, phone, email, registration }

class _AccountPageState extends State<AccountPage> {
  final _address = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _name = TextEditingController();
  final _code = TextEditingController();
  late AuthMethod _method = widget.guestReports == null
      ? AuthMethod.password
      : AuthMethod.register;
  _WelcomePane _pane = _WelcomePane.landing;
  AgreementCatalog? _accepted;
  AgreementDocument? _aiAccepted;
  ({String address, SignInCodeChallenge issued})? _challenge;
  late bool _upgrade = widget.guestReports != null;
  bool _passwordVisible = false;
  String? _validation;
  String? _recoveredAddress;

  AccountController get _account => widget.account;

  bool get _loginBusy =>
      _account.busy || (!_account.restored && _account.notice == null);

  Future<bool> _ensureLoginSetup() async {
    final account = _account;
    // Retry an incomplete initialization from the action the user chose.
    if (!account.restored ||
        account.catalog == null ||
        account.capabilities == null ||
        (account.session != null && account.agreementState == null)) {
      await account.initialize();
    }
    return mounted &&
        identical(account, _account) &&
        !account.busy &&
        account.restored &&
        account.catalog != null &&
        account.capabilities != null;
  }

  bool get _registrationAvailable {
    final capabilities = _account.capabilities;
    return capabilities != null &&
        (capabilities.emailRegistrationAvailable ||
            capabilities.phoneRegistrationWithoutCode ||
            capabilities.phoneCodesAvailable);
  }

  @override
  void dispose() {
    for (final field in [_address, _password, _confirmation, _name, _code]) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _account,
    builder: (context, _) {
      final session = _account.session;
      final showDashboard = !widget.standalone && session != null && !_upgrade;
      final renewAgreement =
          widget.standalone &&
          session != null &&
          _account.agreementState?.requiredAccepted != true;
      final statusPadding = showDashboard
          ? const EdgeInsets.symmetric(horizontal: 16)
          : EdgeInsets.zero;
      final innerWelcome =
          widget.standalone && !renewAgreement && _pane != _WelcomePane.landing;
      final landing = widget.standalone && !renewAgreement && !innerWelcome;
      final showForm =
          !showDashboard &&
          !renewAgreement &&
          (!widget.standalone || innerWelcome);
      final content = [
        if (_account.busy) const LinearProgressIndicator(),
        if (_account.notice case final message? when !showForm)
          Padding(
            padding: statusPadding,
            child: Semantics(liveRegion: true, child: UiText(message)),
          ),
        if (_account.deletion case final deletion?
            when _account.restored && session == null)
          DeletionReceiptNotice(service: deletion),
        if (renewAgreement)
          ..._renewAgreementForm(session)
        else if (showDashboard)
          ProfileDashboard(
            account: _account,
            openSettings: _openSettings,
            active: widget.active,
            openMessages: widget.openMessages,
            openSynastryHistory: widget.openSynastryHistory,
            openDivinationHistory: widget.openDivinationHistory,
            onUpgrade: widget.openWelcome ?? _beginUpgrade,
          )
        else if (landing)
          ..._landing(session != null)
        else
          ..._form(session != null),
        if (widget.standalone &&
            session?.kind == AccountKind.guest &&
            !renewAgreement)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: UiText(
              _account.capabilities?.guestReportRetentionAvailable == true
                  ? '登录或注册会结束游客会话。请从报告详情选择需要保留的报告。'
                  : '登录或注册成功后会结束当前游客会话并删除游客档案。',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
      ];
      final listPadding = showDashboard ? EdgeInsets.zero : jovianPagePadding;
      return PopScope<void>(
        canPop: !innerWelcome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && innerWelcome) _returnToLanding();
        },
        child: Scaffold(
          backgroundColor: widget.standalone ? null : Colors.transparent,
          appBar: widget.standalone
              ? null
              : showDashboard
              ? ProfileDashboard.toolbar(context, _openSettings)
              : jovianTabToolbar(
                  context,
                  label: widget.guestReports == null ? '个人中心' : '注册并保留',
                  backgroundColor: Colors.transparent,
                  automaticallyImplyLeading: true,
                ),
          body: SafeArea(
            top: widget.standalone,
            bottom: widget.standalone,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: widget.standalone ? 408 : double.infinity,
                ),
                child: AutofillGroup(
                  child: landing
                      ? _welcomeLayout(content)
                      : ListView(
                          key: ValueKey(widget.standalone ? _pane : null),
                          padding: widget.standalone
                              ? listPadding
                              : listPadding.copyWith(
                                  bottom:
                                      listPadding.bottom +
                                      MediaQuery.paddingOf(context).bottom,
                                ),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          children: [
                            if (renewAgreement)
                              const WelcomeBrand(compact: true),
                            // Mount the complete short form so focus can reveal a
                            // verification field added while the keyboard is open.
                            if (innerWelcome)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: content,
                              )
                            else
                              ...content,
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  // Keep the footer low on tall screens and let the whole welcome page scroll
  // when platform insets or larger text leave less room for its controls.
  Widget _welcomeLayout(List<Widget> content) => LayoutBuilder(
    builder: (context, constraints) {
      const padding = EdgeInsets.fromLTRB(24, 11, 24, 16);
      return SingleChildScrollView(
        key: const ValueKey(_WelcomePane.landing),
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - padding.vertical)
                .clamp(0, double.infinity)
                .toDouble(),
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _welcomeHeader(disabled: _loginBusy),
                const WelcomeBrand(),
                const Spacer(),
                ...content,
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _welcomeHeader({required bool disabled}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      if (_pane == _WelcomePane.landing)
        const SizedBox(height: 48)
      else
        IconButton(
          tooltip: context.uiLabel('返回'),
          onPressed: disabled ? null : _returnToLanding,
          icon: Icon(
            _pane == _WelcomePane.phone
                ? Icons.close_rounded
                : Icons.arrow_back_rounded,
          ),
        ),
      if (_pane == _WelcomePane.landing || _pane == _WelcomePane.phone)
        Flexible(
          child: TextButton(
            onPressed: disabled
                ? null
                : () => _openWelcomePane(_WelcomePane.registration),
            child: const UiText('注册', textAlign: TextAlign.end),
          ),
        ),
    ],
  );

  Widget _welcomeTitle(String label) => Semantics(
    header: true,
    child: UiText(
      label,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.headlineSmall,
    ),
  );

  void _openSettings() {
    AccountSectionLinks.openPage(
      context,
      AccountSection.settings,
      () => AccountSettingsPage(
        account: _account,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        onSignedOut: () {
          if (mounted) _clearForm();
        },
      ),
    );
  }

  void _beginUpgrade() => setState(() {
    _accepted = null;
    _aiAccepted = null;
    _upgrade = true;
    _validation = null;
  });

  List<Widget> _renewAgreementForm(AccountSession session) => [
    const UiText('请阅读并确认当前的《用户服务协议》和《隐私政策》后继续。'),
    const SizedBox(height: 12),
    FilledButton(
      onPressed: _account.busy
          ? null
          : () => _reviewRequiredAgreement(session.scope),
      child: const UiText('阅读并确认协议'),
    ),
    TextButton(
      onPressed: _account.busy
          ? null
          : () async {
              await _account.signOut();
              if (mounted && _account.session == null) _clearForm();
            },
      child: const UiText('退出登录'),
    ),
  ];

  Future<void> _reviewRequiredAgreement(String scope) async {
    if (!await _ensureLoginSetup() || _account.session?.scope != scope) return;
    final catalog = _account.catalog;
    if (catalog != null &&
        await confirmAccountAgreements(context, catalog) &&
        mounted &&
        _account.session?.scope == scope &&
        identical(_account.catalog, catalog)) {
      await _account.acceptRequired(catalog);
    }
  }

  List<Widget> _form(bool upgrading) {
    final capabilities = _account.capabilities;
    final registering = _method == AuthMethod.register;
    final phoneCode = _method == AuthMethod.phoneCode;
    final parsed = AccountIdentifier.parse(_address.text);
    final verifyPhone = registering && _phoneRegistrationNeedsCode(parsed);
    final unavailable = registering ? _unavailableRegistration(parsed) : null;
    final showCredentials = !verifyPhone && unavailable == null;
    final codeDisabled = phoneCode && capabilities?.phoneCodesAvailable != true;
    final needsCode =
        phoneCode ||
        (registering &&
            parsed?.isPhone == false &&
            capabilities?.emailRegistrationAvailable == true &&
            capabilities?.emailRegistrationCodeRequired == true);
    final disabled = _loginBusy;
    final small = Theme.of(context).textTheme.bodySmall;
    final phoneEntry =
        phoneCode || (widget.standalone && _pane == _WelcomePane.phone);
    final emailEntry = widget.standalone && _pane == _WelcomePane.email;
    // Keep registration discoverable even while every sign-up channel is closed.
    if (widget.standalone && registering && !_registrationAvailable) {
      return [
        _welcomeHeader(disabled: disabled),
        _welcomeTitle('注册'),
        const SizedBox(height: 16),
        UiText(
          capabilities == null ? '账号服务暂不可用。' : '注册暂未开放。',
          style: small,
          textAlign: TextAlign.center,
        ),
        _existingEmailAction(disabled),
      ];
    }
    final recoveryAvailable = switch ((
      phoneEntry,
      emailEntry,
      parsed?.isPhone,
    )) {
      (true, _, _) => capabilities?.phoneCodesAvailable == true,
      (_, true, _) => capabilities?.emailRecoveryAvailable == true,
      (_, _, true) => capabilities?.phoneCodesAvailable == true,
      (_, _, false) => capabilities?.emailRecoveryAvailable == true,
      _ =>
        capabilities?.phoneCodesAvailable == true ||
            capabilities?.emailRecoveryAvailable == true,
    };
    return [
      if (widget.standalone) ...[
        _welcomeHeader(disabled: disabled),
        _welcomeTitle(switch (_pane) {
          _WelcomePane.phone => '手机号登录',
          _WelcomePane.email => '邮箱登录',
          _ => '注册',
        }),
        SizedBox(height: phoneEntry ? 24 : 16),
      ],
      if (upgrading && !widget.standalone)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: disabled ? null : widget.onWelcomeExit ?? _clearForm,
            child: UiText(widget.guestReports == null ? '返回游客资料' : '返回报告'),
          ),
        ),
      if (!upgrading && !widget.standalone) ...[
        Row(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              child: const Icon(Icons.person_outline),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: UiText(
                '登录或注册',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
      if (widget.guestReports != null)
        UiText('所选报告将保存到本次注册或登录的账户。', style: small),
      if (!widget.standalone ||
          (_pane == _WelcomePane.phone &&
              capabilities?.phoneCodesAvailable == true))
        Wrap(
          spacing: 8,
          children: [
            for (final (method, label) in [
              (AuthMethod.password, '密码登录'),
              if (!widget.standalone) (AuthMethod.register, '注册'),
              if (capabilities?.phoneCodesAvailable == true)
                (AuthMethod.phoneCode, '短信验证码登录'),
            ])
              ChoiceChip(
                label: UiText(label),
                selected: _method == method,
                onSelected: disabled ? null : (_) => _selectMethod(method),
              ),
          ],
        ),
      const SizedBox(height: 12),
      TextField(
        controller: _address,
        enabled: !disabled,
        autofillHints: phoneEntry
            ? const [AutofillHints.telephoneNumber]
            : const [AutofillHints.username],
        autocorrect: false,
        textInputAction: verifyPhone
            ? TextInputAction.go
            : TextInputAction.next,
        onSubmitted: verifyPhone && !disabled ? (_) => _submit(_method) : null,
        keyboardType: phoneEntry
            ? TextInputType.phone
            : registering
            ? TextInputType.text
            : TextInputType.emailAddress,
        decoration: InputDecoration(
          labelText: context.uiLabel(
            phoneEntry
                ? '手机号'
                : emailEntry
                ? '邮箱'
                : '手机号或邮箱',
          ),
        ),
        onChanged: (_) => setState(() {
          _challenge = null;
          _code.clear();
          _validation = null;
        }),
      ),
      const SizedBox(height: 8),
      if (verifyPhone || phoneCode) ...[
        UiText('未注册的手机号验证后会自动创建账号。', style: small),
        const SizedBox(height: 8),
      ],
      if (unavailable != null) ...[
        Semantics(liveRegion: true, child: UiText(unavailable, style: small)),
        const SizedBox(height: 8),
      ],
      if (registering && showCredentials) ...[
        TextField(
          controller: _name,
          enabled: !disabled,
          autofillHints: const [AutofillHints.nickname],
          textInputAction: TextInputAction.next,
          maxLength: 40,
          decoration: InputDecoration(labelText: context.uiLabel('昵称')),
        ),
        const SizedBox(height: 8),
      ],
      if (!phoneCode && showCredentials)
        TextField(
          controller: _password,
          enabled: !disabled,
          obscureText: !_passwordVisible,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: registering
              ? TextInputAction.next
              : TextInputAction.done,
          onSubmitted: !registering && !disabled
              ? (_) => _submit(_method)
              : null,
          autofillHints: [
            registering ? AutofillHints.newPassword : AutofillHints.password,
          ],
          decoration: InputDecoration(
            labelText: context.uiLabel('密码'),
            helperText: registering
                ? context.uiLanguage.minimumCharacters(minimumPasswordLength)
                : null,
            suffixIcon: IconButton(
              tooltip: context.uiLabel(_passwordVisible ? '隐藏密码' : '显示密码'),
              onPressed: disabled
                  ? null
                  : () => setState(() => _passwordVisible = !_passwordVisible),
              icon: Icon(
                _passwordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
        ),
      if (registering && showCredentials) ...[
        const SizedBox(height: 8),
        TextField(
          controller: _confirmation,
          enabled: !disabled,
          obscureText: !_passwordVisible,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: needsCode
              ? TextInputAction.next
              : TextInputAction.done,
          onSubmitted: !needsCode && !disabled ? (_) => _submit(_method) : null,
          decoration: InputDecoration(labelText: context.uiLabel('确认密码')),
        ),
      ],
      if (needsCode) ...[
        const SizedBox(height: 8),
        TextField(
          controller: _code,
          enabled: !disabled && !codeDisabled,
          autofillHints: const [AutofillHints.oneTimeCode],
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onSubmitted: disabled || codeDisabled
              ? null
              : (_) => _submit(_method),
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: context.uiLabel('验证码'),
            counterText: '',
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: disabled || codeDisabled ? null : _sendCode,
            child: UiText(_challenge == null ? '发送验证码' : '重新发送'),
          ),
        ),
        if (_challenge case final challenge?)
          Semantics(
            liveRegion: true,
            child: UiText(
              challenge.issued.localInbox
                  ? '请在本机模拟认证服务的收件箱查找最新验证码。'
                  : '验证码已发送，请查收。',
              style: small,
            ),
          ),
      ],
      const SizedBox(height: 12),
      if (!registering &&
          !phoneCode &&
          _recoveredAddress == parsed?.value &&
          _recoveredAddress != null) ...[
        Semantics(liveRegion: true, child: const UiText('密码已重置，请使用新密码登录。')),
        const SizedBox(height: 8),
      ],
      if ((_validation ?? _account.notice) case final message?
          when message != unavailable) ...[
        Semantics(
          liveRegion: true,
          child: UiText(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        const SizedBox(height: 8),
      ],
      FilledButton(
        style: widget.standalone
            ? _signInPill(
                background: phoneEntry ? const Color(0xffdf2449) : null,
                foreground: phoneEntry ? Colors.white : null,
              )
            : null,
        onPressed: disabled || codeDisabled || unavailable != null
            ? null
            : () => _submit(_method),
        child: UiText(
          verifyPhone
              ? '继续验证手机号'
              : registering
              ? '创建账号'
              : '登录',
        ),
      ),
      if (widget.standalone && registering) _existingEmailAction(disabled),
      if (widget.standalone && _pane == _WelcomePane.phone) ...[
        const SizedBox(height: 12),
        _signInMethodRow([
          _socialMethodTile(AuthMethod.wechat),
          _socialMethodTile(AuthMethod.qq),
        ]),
      ],
      if (capabilities != null &&
          (!widget.standalone || _pane == _WelcomePane.phone))
        _socialLoginNote(capabilities),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          if (!widget.standalone)
            TextButton.icon(
              onPressed: _socialSignInAvailable(AuthMethod.wechat)
                  ? () => _submit(AuthMethod.wechat)
                  : null,
              icon: const SignInMarkIcon(SignInMark.wechat),
              label: const UiText('微信登录'),
            ),
          if (!widget.standalone)
            TextButton.icon(
              onPressed: _socialSignInAvailable(AuthMethod.qq)
                  ? () => _submit(AuthMethod.qq)
                  : null,
              icon: const SignInMarkIcon(SignInMark.qq),
              label: const UiText('QQ 登录'),
            ),
          if (!registering && recoveryAvailable)
            TextButton(
              onPressed: disabled ? null : _openRecovery,
              child: const UiText('找回账号'),
            ),
          if (!upgrading && !widget.standalone)
            TextButton(
              onPressed: disabled ? null : () => _submit(AuthMethod.guest),
              child: const UiText('游客体验'),
            ),
        ],
      ),
      ..._consentControls(disabled: disabled),
    ];
  }

  List<Widget> _consentControls({required bool disabled}) {
    final catalog = _account.catalog;
    final small = Theme.of(context).textTheme.bodySmall;
    return [
      Row(
        children: [
          Semantics(
            container: true,
            child: Checkbox(
              shape: const CircleBorder(),
              semanticLabel: context.uiLabel('同意登录协议'),
              value: catalog != null && identical(_accepted, catalog),
              onChanged: disabled || catalog == null
                  ? null
                  : (checked) => setState(
                      () => _accepted = checked == true ? catalog : null,
                    ),
            ),
          ),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                UiText('我已阅读并同意', style: small),
                if (catalog != null) ...[
                  AgreementLink(document: catalog.terms, compact: true),
                  AgreementLink(document: catalog.privacy, compact: true),
                ] else
                  UiText('《用户服务协议》和《隐私政策》', style: small),
              ],
            ),
          ),
        ],
      ),
      if (catalog != null)
        Row(
          children: [
            Semantics(
              container: true,
              child: Checkbox(
                shape: const CircleBorder(),
                semanticLabel: context.uiLabel('同意全部 AI 授权'),
                value: identical(_aiAccepted, catalog.ai),
                onChanged: disabled
                    ? null
                    : (checked) => setState(
                        () => _aiAccepted = checked == true ? catalog.ai : null,
                      ),
              ),
            ),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  UiText('同时开启全部 AI 在线解读（可选）', style: small),
                  AgreementLink(document: catalog.ai, compact: true),
                ],
              ),
            ),
          ],
        ),
    ];
  }

  List<Widget> _landing(bool upgrading) {
    final capabilities = _account.capabilities;
    final disabled = _loginBusy;
    final colors = Theme.of(context).colorScheme;
    return [
      FilledButton.icon(
        style: _signInPill(
          background: wechatSignInGreen,
          foreground: Colors.white,
        ),
        onPressed: _socialSignInAvailable(AuthMethod.wechat)
            ? () => _submit(AuthMethod.wechat)
            : null,
        icon: const SignInMarkIcon(SignInMark.wechat),
        label: const UiText('微信登录', textAlign: TextAlign.center),
      ),
      const SizedBox(height: 11),
      FilledButton.tonalIcon(
        style: _signInPill(
          background: colors.surfaceContainerHigh,
          foreground: colors.onSurface,
        ),
        onPressed: disabled ? null : () => _openWelcomePane(_WelcomePane.phone),
        icon: const SignInMarkIcon(SignInMark.phone),
        label: const UiText('手机号登录', textAlign: TextAlign.center),
      ),
      const SizedBox(height: 6),
      TextButton(
        onPressed: disabled ? null : _chooseSignInMethod,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: UiText('其他登录方式', textAlign: TextAlign.center)),
            Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      ),
      if (capabilities != null) _socialLoginNote(capabilities),
      if (_validation case final message?)
        Semantics(
          liveRegion: true,
          child: UiText(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ),
      TextButton(
        onPressed: disabled
            ? null
            : upgrading
            ? widget.onWelcomeExit ?? _clearForm
            : () => _submit(AuthMethod.guest),
        child: UiText(upgrading ? '返回游客资料' : '游客体验'),
      ),
      ..._consentControls(disabled: disabled),
    ];
  }

  ButtonStyle _signInPill({Color? background, Color? foreground}) {
    final theme = Theme.of(context);
    return FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: background == null
          ? null
          : Color.lerp(background, theme.colorScheme.surface, .36),
      disabledForegroundColor: foreground?.withValues(alpha: .82),
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.standard,
      textStyle: theme.textTheme.labelLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _existingEmailAction(bool disabled) => TextButton(
    onPressed: disabled ? null : () => _openWelcomePane(_WelcomePane.email),
    child: const UiText('已有邮箱账户'),
  );

  Widget _socialLoginNote(AuthCapabilities capabilities) => UiText(
    capabilities.localSocialProviders.isEmpty
        ? '微信和 QQ 登录暂不可用。'
        : '第三方登录使用本机模拟身份。',
    style: Theme.of(context).textTheme.bodySmall,
    textAlign: TextAlign.center,
  );

  // Keep the original provider marks visible when the server disables sign-in.
  bool _socialSignInAvailable(AuthMethod method) =>
      _account.restored &&
      !_account.busy &&
      _account.capabilities?.localSocialProviders.contains(method.name) == true;

  Widget _socialMethodTile(AuthMethod method, {VoidCallback? onTap}) {
    final wechat = method == AuthMethod.wechat;
    return SignInMethodTile(
      mark: wechat ? SignInMark.wechat : SignInMark.qq,
      label: wechat ? '微信登录' : 'QQ 登录',
      onTap: _socialSignInAvailable(method)
          ? onTap ?? () => _submit(method)
          : null,
    );
  }

  Widget _signInMethodRow(List<Widget> tiles) => LayoutBuilder(
    builder: (context, constraints) {
      const spacing = 6.0;
      final width =
          (constraints.maxWidth - spacing * (tiles.length - 1)) / tiles.length;
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: spacing,
        runSpacing: 4,
        children: [
          for (final tile in tiles)
            SizedBox(width: width.clamp(76, 118).toDouble(), child: tile),
        ],
      );
    },
  );

  Future<void> _chooseSignInMethod() async {
    // Keep the menu reachable even if the first capabilities request failed.
    if (!await _ensureLoginSetup() || _pane != _WelcomePane.landing) return;
    final capabilities = _account.capabilities;
    final method = await showModalBottomSheet<AuthMethod>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 460),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: UiText(
                        '选择登录方式',
                        style: Theme.of(sheetContext).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: sheetContext.uiLabel('关闭'),
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              _signInMethodRow([
                SignInMethodTile(
                  mark: SignInMark.phone,
                  label: '手机号登录',
                  onTap: capabilities == null
                      ? null
                      : () => Navigator.pop(sheetContext, AuthMethod.phoneCode),
                ),
                _socialMethodTile(
                  AuthMethod.qq,
                  onTap: () => Navigator.pop(sheetContext, AuthMethod.qq),
                ),
                _socialMethodTile(
                  AuthMethod.wechat,
                  onTap: () => Navigator.pop(sheetContext, AuthMethod.wechat),
                ),
              ]),
              const SizedBox(height: 10),
              TextButton(
                onPressed: capabilities == null
                    ? null
                    : () => Navigator.pop(sheetContext, AuthMethod.password),
                child: const UiText('邮箱登录'),
              ),
              if (capabilities != null) _socialLoginNote(capabilities),
            ],
          ),
        ),
      ),
    );
    if (!mounted || method == null || _pane != _WelcomePane.landing) return;
    switch (method) {
      case AuthMethod.phoneCode:
        await _openWelcomePane(_WelcomePane.phone);
      case AuthMethod.password:
        await _openWelcomePane(_WelcomePane.email);
      case AuthMethod.wechat || AuthMethod.qq:
        await _submit(method);
      default:
        break;
    }
  }

  Future<void> _openWelcomePane(_WelcomePane pane) async {
    final previous = _pane;
    if (_account.busy || pane == previous) return;
    if (!await _ensureLoginSetup() || _pane != previous) return;
    if (pane != _WelcomePane.registration) {
      final catalog = _account.catalog;
      if (catalog == null ||
          !await _acceptRequired(catalog) ||
          !mounted ||
          _pane != previous)
        return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _clearCredentials();
      _pane = pane;
      _method = switch (pane) {
        _WelcomePane.registration => AuthMethod.register,
        _WelcomePane.phone
            when _account.capabilities?.phoneCodesAvailable == true =>
          AuthMethod.phoneCode,
        _ => AuthMethod.password,
      };
      _validation = null;
    });
  }

  void _returnToLanding() {
    if (_account.busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _clearCredentials();
      _pane = _WelcomePane.landing;
    });
  }

  void _selectMethod(AuthMethod method) => setState(() {
    if (_method != method) {
      _password.clear();
      _confirmation.clear();
    }
    _method = method;
    _challenge = null;
    _code.clear();
    _validation = null;
    _passwordVisible = false;
  });

  void _show(String message) => setState(() => _validation = message);

  void _clearForm() => setState(() {
    _clearCredentials();
    _accepted = null;
    _aiAccepted = null;
    _pane = _WelcomePane.landing;
    _upgrade = false;
  });

  void _clearCredentials() {
    _address.clear();
    _password.clear();
    _confirmation.clear();
    _name.clear();
    _code.clear();
    _challenge = null;
    _validation = null;
    _recoveredAddress = null;
    _method = AuthMethod.password;
    _passwordVisible = false;
  }

  Future<void> _sendCode() async {
    final account = _account;
    final method = _method;
    final pane = _pane;
    final identifier = AccountIdentifier.parse(_address.text);
    if (identifier == null ||
        identifier.isPhone != (method == AuthMethod.phoneCode)) {
      _show(method == AuthMethod.phoneCode ? '请输入有效的手机号。' : '请输入有效的邮箱。');
      return;
    }
    bool isCurrent() =>
        mounted &&
        identical(account, _account) &&
        _method == method &&
        _pane == pane &&
        AccountIdentifier.parse(_address.text)?.value == identifier.value;
    if (!await _ensureLoginSetup() || !isCurrent()) return;
    final catalog = account.catalog;
    if (catalog == null || !await _acceptRequired(catalog) || !isCurrent()) {
      return;
    }
    setState(() => _validation = null);
    final challenge = await account.sendCode(identifier);
    if (challenge == null || !isCurrent()) return;
    setState(() {
      _challenge = (address: identifier.value, issued: challenge);
      _code.clear();
    });
  }

  Future<void> _submit(AuthMethod method) async {
    setState(() => _validation = null);
    final pane = _pane;
    if (!await _ensureLoginSetup() || _pane != pane) return;
    final catalog = _account.catalog;
    final capabilities = _account.capabilities;
    if (catalog == null || capabilities == null) return;
    final social = method == AuthMethod.wechat || method == AuthMethod.qq;
    if (social && !capabilities.localSocialProviders.contains(method.name)) {
      _show('暂未接入${method == AuthMethod.wechat ? '微信' : 'QQ'}登录服务。');
      return;
    }
    if (!await _acceptRequired(catalog) || !mounted) return;
    final input = <String, Object?>{};
    if (!social && method != AuthMethod.guest) {
      final identifier = AccountIdentifier.parse(_address.text);
      final phoneCode = method == AuthMethod.phoneCode;
      final registering = method == AuthMethod.register;
      final phoneEntry =
          phoneCode || (widget.standalone && _pane == _WelcomePane.phone);
      final emailEntry = widget.standalone && _pane == _WelcomePane.email;
      if (identifier == null ||
          (phoneEntry && !identifier.isPhone) ||
          (emailEntry && identifier.isPhone)) {
        _show(
          phoneEntry
              ? '请输入有效的手机号。'
              : emailEntry
              ? '请输入有效的邮箱。'
              : '请输入有效的手机号或邮箱。',
        );
        return;
      }
      if (registering) {
        if (_unavailableRegistration(identifier) case final message?) {
          _show(message);
          return;
        }
        if (_phoneRegistrationNeedsCode(identifier)) {
          FocusManager.instance.primaryFocus?.unfocus();
          if (widget.standalone) _pane = _WelcomePane.phone;
          _selectMethod(AuthMethod.phoneCode);
          return;
        }
      }
      input[identifier.field] = identifier.value;
      if (!phoneCode) {
        final password = _password.text;
        final length = password.runes.length;
        if (length < (registering ? minimumPasswordLength : 1) ||
            length > maximumPasswordLength) {
          _show(
            registering
                ? '密码需要 $minimumPasswordLength 至 $maximumPasswordLength 个字符。'
                : '请输入有效的密码。',
          );
          return;
        }
        input['password'] = password;
      }
      if (registering) {
        if (_password.text != _confirmation.text) {
          _show('两次输入的密码不一致。');
          return;
        }
        if (_name.text.trim().isEmpty) {
          _show('请输入昵称。');
          return;
        }
        input['displayName'] = _name.text.trim();
      }
      if (phoneCode ||
          (registering &&
              !identifier.isPhone &&
              capabilities.emailRegistrationCodeRequired)) {
        final challenge = _challenge;
        if (challenge == null ||
            challenge.address != identifier.value ||
            _code.text.length != 6) {
          _show('请先向当前手机号或邮箱发送验证码，再输入 6 位验证码。');
          return;
        }
        input['challengeId'] = challenge.issued.id;
        input['code'] = _code.text;
      }
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final submittedChallenge = _challenge;
    if (await _account.signIn(
          method,
          input,
          catalog,
          grantAi: identical(_aiAccepted, catalog.ai),
          guestReports: widget.guestReports,
          onCodeInvalidated: () {
            if (!mounted || _challenge != submittedChallenge) return;
            setState(() {
              _challenge = null;
              _code.clear();
            });
          },
        ) &&
        mounted) {
      if (widget.guestReports != null) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(const SnackBar(content: UiText('所选报告已保留，可在「我的报告」查看。')));
      }
      _clearForm();
      widget.onWelcomeExit?.call();
    }
  }

  String? _unavailableRegistration(AccountIdentifier? identifier) {
    final capabilities = _account.capabilities;
    if (identifier == null || capabilities == null) return null;
    if (!identifier.isPhone) {
      return capabilities.emailRegistrationAvailable ? null : '当前邮箱注册服务暂不可用。';
    }
    return capabilities.phoneRegistrationWithoutCode ||
            capabilities.phoneCodesAvailable
        ? null
        : '当前暂不支持手机号注册，请使用邮箱。';
  }

  bool _phoneRegistrationNeedsCode(AccountIdentifier? identifier) =>
      identifier?.isPhone == true &&
      _account.capabilities?.phoneCodesAvailable == true &&
      _account.capabilities?.phoneRegistrationWithoutCode == false;

  Future<bool> _acceptRequired(AgreementCatalog catalog) async {
    if (identical(catalog, _accepted)) return true;
    if (!await confirmAccountAgreements(context, catalog) || !mounted)
      return false;
    if (_account.busy || !identical(catalog, _account.catalog)) return false;
    setState(() => _accepted = catalog);
    return true;
  }

  Future<void> _openRecovery() async {
    final identifier = AccountIdentifier.parse(_address.text);
    final phoneEntry =
        _method == AuthMethod.phoneCode ||
        (widget.standalone && _pane == _WelcomePane.phone);
    final emailEntry = widget.standalone && _pane == _WelcomePane.email;
    if (identifier == null ||
        (phoneEntry && !identifier.isPhone) ||
        (emailEntry && identifier.isPhone)) {
      _show(
        phoneEntry
            ? '请输入账号已绑定的手机号。'
            : emailEntry
            ? '请输入注册邮箱。'
            : '请输入账号已绑定的手机号或注册邮箱。',
      );
      return;
    }
    if (!await _ensureLoginSetup() ||
        AccountIdentifier.parse(_address.text)?.value != identifier.value) {
      return;
    }
    final catalog = _account.catalog;
    if (catalog == null || !await _acceptRequired(catalog) || !mounted) return;
    FocusScope.of(context).unfocus();
    if (_validation != null) setState(() => _validation = null);
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          PasswordRecoveryDialog(account: _account, identifier: identifier),
    );
    if (saved != true || !mounted) return;
    _password.clear();
    _selectMethod(AuthMethod.password);
    setState(() => _recoveredAddress = identifier.value);
  }
}
