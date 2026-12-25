import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/popup_close_button.dart';
import 'account_form_style.dart';

import '../../../../ui/glass_popup.dart';
import '../../../../ui/interface_language.dart';

import '../../../../ui/jovian_icon.dart';
import '../../../../ui/theme.dart';
import '../../model/account_section.dart';
import '../../settings/model/agreements.dart';
import '../../profile/view/profile_dashboard.dart';
import '../../settings/view/account_settings_page.dart';
import '../../settings/view/agreement_document_page.dart';
import '../../view/account_section_links.dart';
import '../control/account_controller.dart';
import '../model/password.dart';
import '../model/session.dart';
import 'deletion_receipt_notice.dart';
import 'password_recovery_dialog.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.account,
    this.standalone = false,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
    this.openSynastryHistory,
    this.openDivinationHistory,
    this.openWelcome,
    this.onWelcomeExit,
  });

  final AccountController account;
  final bool standalone;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final VoidCallback? openSynastryHistory;
  final VoidCallback? openDivinationHistory;
  final VoidCallback? openWelcome;
  final VoidCallback? onWelcomeExit;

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
  AuthMethod _method = AuthMethod.password;
  _WelcomePane _pane = _WelcomePane.landing;
  AgreementCatalog? _accepted;
  AgreementDocument? _aiAccepted;
  ({String address, SignInCodeChallenge issued})? _challenge;
  bool _upgrade = false;
  bool _passwordVisible = false;
  String? _validation;
  String? _recoveredPhone;

  AccountController get _account => widget.account;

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
      final showForm =
          !showDashboard &&
          !renewAgreement &&
          (!widget.standalone || innerWelcome);
      final listPadding = showDashboard ? EdgeInsets.zero : jovianPagePadding;
      final landing = widget.standalone && !innerWelcome && !renewAgreement;
      final content = <Widget>[
        if (renewAgreement) const _WelcomeBrand(),
        if (_account.busy) const LinearProgressIndicator(),
        if (_account.notice case final message? when !showForm)
          Padding(
            padding: statusPadding,
            child: Semantics(liveRegion: true, child: UiText(message)),
          ),
        if (_account.deletion case final deletion?
            when _account.restored && session == null)
          DeletionReceiptNotice(service: deletion),
        if ((_account.catalog == null ||
                _account.capabilities == null ||
                (session != null && _account.agreementState == null) ||
                _account.notice != null) &&
            !_account.busy)
          Padding(
            padding: statusPadding,
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _account.initialize,
                child: const UiText('刷新账号与协议'),
              ),
            ),
          ),
        if (renewAgreement)
          AccountFormCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _renewAgreementForm(session),
            ),
          )
        else if (showDashboard)
          ProfileDashboard(
            account: _account,
            openSettings: _openSettings,
            openSynastryHistory: widget.openSynastryHistory,
            openDivinationHistory: widget.openDivinationHistory,
            onUpgrade: widget.openWelcome ?? _beginUpgrade,
          )
        else if (landing)
          ..._landingActions()
        else
          ..._form(session != null),
        if (widget.standalone &&
            session?.kind == AccountKind.guest &&
            !renewAgreement)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: UiText(
              '登录或注册成功后会结束当前游客会话并删除游客档案。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ];
      final page = PopScope<void>(
        canPop: !innerWelcome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && innerWelcome) _returnToLanding();
        },
        child: Scaffold(
          backgroundColor: showDashboard
              ? Colors.transparent
              : accountCanvas(context),
          appBar: widget.standalone
              ? null
              : showDashboard
              ? ProfileDashboard.toolbar(context, _openSettings)
              : jovianTabToolbar(
                  context,
                  label: '个人中心',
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
                  maxWidth: showDashboard ? double.infinity : 480,
                ),
                child: AutofillGroup(
                  child: landing
                      ? _landing(content, session != null)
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
                          children: content,
                        ),
                ),
              ),
            ),
          ),
        ),
      );
      return showDashboard ? page : AccountFormTheme(child: page);
    },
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
      onPressed: _account.busy || _account.catalog == null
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
    final disabled = _account.busy || !_account.restored;
    final small = Theme.of(context).textTheme.bodySmall;
    final phoneEntry =
        phoneCode || (widget.standalone && _pane == _WelcomePane.phone);
    final emailEntry = widget.standalone && _pane == _WelcomePane.email;
    final compact = MediaQuery.sizeOf(context).height < 710;
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 20;
    final inlineCode =
        !largeText &&
        MediaQuery.sizeOf(context).width >= 320 &&
        context.uiLanguage == InterfaceLanguage.chinese;
    final sendCode = TextButton(
      onPressed: disabled || codeDisabled ? null : _sendCode,
      child: UiText(_challenge == null ? '发送验证码' : '重新发送'),
    );
    return [
      if (widget.standalone) ...[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: disabled ? null : _returnToLanding,
              icon: const JovianIcon(Icons.arrow_back_rounded),
              label: const UiText('返回'),
            ),
            if (_pane == _WelcomePane.phone && _registrationAvailable)
              TextButton(
                onPressed: disabled
                    ? null
                    : () => _openWelcomePane(_WelcomePane.registration),
                child: const UiText('注册'),
              ),
          ],
        ),
        if (!largeText && (!compact || !registering))
          Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 4 : 14),
            child: Center(
              child: Image.asset(
                'src/ui/assets/login-assistant-four-feet.png',
                width: compact ? 60 : 88,
                height: compact ? 60 : 88,
                excludeFromSemantics: true,
              ),
            ),
          ),
      ],
      AccountFormCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.standalone) ...[
              UiText(
                switch (_pane) {
                  _WelcomePane.phone => '手机号登录',
                  _WelcomePane.email => '邮箱登录',
                  _ => '注册',
                },
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (upgrading && !widget.standalone)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: disabled
                      ? null
                      : widget.onWelcomeExit ?? _clearForm,
                  child: const UiText('返回游客资料'),
                ),
              ),
            if (!upgrading && !widget.standalone) ...[
              Row(
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(
                      context,
                    ).colorScheme.onPrimaryContainer,
                    child: const JovianIcon(Icons.person_outline),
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
                      onSelected: disabled
                          ? null
                          : (_) => _selectMethod(method),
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
              onSubmitted: verifyPhone && !disabled
                  ? (_) => _submit(_method)
                  : null,
              keyboardType: phoneEntry
                  ? TextInputType.phone
                  : registering
                  ? TextInputType.text
                  : TextInputType.emailAddress,
              decoration: InputDecoration(
                prefixIcon:
                    (phoneEntry
                            ? AccountField.phone
                            : emailEntry
                            ? AccountField.email
                            : AccountField.person)
                        .leading(context),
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
              Semantics(
                liveRegion: true,
                child: UiText(unavailable, style: small),
              ),
              const SizedBox(height: 8),
            ],
            if (registering && showCredentials) ...[
              TextField(
                controller: _name,
                enabled: !disabled,
                autofillHints: const [AutofillHints.nickname],
                textInputAction: TextInputAction.next,
                maxLength: 40,
                decoration: InputDecoration(
                  prefixIcon: AccountField.person.leading(context),
                  labelText: context.uiLabel('昵称'),
                ),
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
                  registering
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                decoration: InputDecoration(
                  prefixIcon: AccountField.password.leading(context),
                  labelText: context.uiLabel('密码'),
                  helperText: registering
                      ? context.uiLanguage.minimumCharacters(
                          minimumPasswordLength,
                        )
                      : null,
                  suffixIcon: IconButton(
                    tooltip: context.uiLabel(
                      _passwordVisible ? '隐藏密码' : '显示密码',
                    ),
                    onPressed: disabled
                        ? null
                        : () => setState(
                            () => _passwordVisible = !_passwordVisible,
                          ),
                    icon: JovianIcon(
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
                onSubmitted: !needsCode && !disabled
                    ? (_) => _submit(_method)
                    : null,
                decoration: InputDecoration(
                  prefixIcon: AccountField.password.leading(context),
                  labelText: context.uiLabel('确认密码'),
                ),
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
                  suffixIcon: inlineCode ? sendCode : null,
                  prefixIcon: AccountField.code.leading(context),
                  labelText: context.uiLabel('验证码'),
                  counterText: '',
                ),
              ),
              if (!inlineCode)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: sendCode,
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
                _recoveredPhone == parsed?.value &&
                _recoveredPhone != null) ...[
              Semantics(
                liveRegion: true,
                child: const UiText('密码已重置，请使用新密码登录。'),
              ),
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
            if (widget.standalone && registering)
              TextButton(
                onPressed: disabled
                    ? null
                    : () => _openWelcomePane(_WelcomePane.email),
                child: const UiText('已有邮箱账户'),
              ),
            if (!widget.standalone && capabilities != null)
              UiText(
                capabilities.localSocialProviders.isEmpty
                    ? '微信和 QQ 登录暂不可用。'
                    : '第三方登录使用本机模拟身份。',
                style: small,
                textAlign: TextAlign.center,
              ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                if (!widget.standalone)
                  TextButton(
                    onPressed: disabled
                        ? null
                        : () => _submit(AuthMethod.wechat),
                    child: const UiText('微信登录'),
                  ),
                if (!widget.standalone)
                  TextButton(
                    onPressed: disabled ? null : () => _submit(AuthMethod.qq),
                    child: const UiText('QQ 登录'),
                  ),
                if (!registering &&
                    (!widget.standalone || _pane == _WelcomePane.phone) &&
                    capabilities?.phoneCodesAvailable == true)
                  TextButton(
                    onPressed: disabled ? null : _openRecovery,
                    child: const UiText('找回账号'),
                  ),
                if (!upgrading && !widget.standalone)
                  TextButton(
                    onPressed: disabled
                        ? null
                        : () => _submit(AuthMethod.guest),
                    child: const UiText('游客体验'),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _consentControls(disabled: disabled),
    ];
  }

  Widget _consentControls({required bool disabled, Color? muted}) {
    final catalog = _account.catalog;
    const checkSize = 40.0;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 372),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final theme = Theme.of(context);
            // The longer AI notice takes about 28 full-width characters.
            // Leave room for link padding and respect system text scaling.
            final available = constraints.maxWidth - checkSize - 8;
            final small = theme.textTheme.bodySmall!.copyWith(
              fontSize: (available / 28).clamp(9.5, 11.5),
              letterSpacing: 0,
              height: 1.35,
            );
            Widget option({
              required String label,
              required String prompt,
              required bool checked,
              required ValueChanged<bool?>? onChanged,
              required List<AgreementDocument> documents,
            }) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox.square(
                  dimension: checkSize,
                  child: Semantics(
                    container: true,
                    child: Checkbox(
                      shape: const CircleBorder(),
                      semanticLabel: context.uiLabel(label),
                      value: checked,
                      onChanged: onChanged,
                    ),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: checkSize),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: 1,
                          child: UiText(
                            prompt,
                            style: small.copyWith(color: muted),
                          ),
                        ),
                      ),
                      if (documents.isEmpty)
                        UiText(
                          '《用户服务协议》和《隐私政策》',
                          style: small.copyWith(color: muted),
                        ),
                      for (final document in documents)
                        AgreementLink(document: document, compact: true),
                    ],
                  ),
                ),
              ],
            );
            return Theme(
              data: theme.copyWith(
                textTheme: theme.textTheme.copyWith(bodySmall: small),
              ),
              child: Column(
                children: [
                  option(
                    label: '同意登录协议',
                    prompt: '我已阅读并同意',
                    checked: catalog != null && identical(_accepted, catalog),
                    onChanged: disabled || catalog == null
                        ? null
                        : (checked) => setState(
                            () => _accepted = checked == true ? catalog : null,
                          ),
                    documents: [
                      if (catalog != null) ...[catalog.terms, catalog.privacy],
                    ],
                  ),
                  if (catalog != null)
                    option(
                      label: '同意全部 AI 授权',
                      prompt: '同时开启全部 AI 在线解读（可选）',
                      checked: identical(_aiAccepted, catalog.ai),
                      onChanged: disabled
                          ? null
                          : (checked) => setState(
                              () => _aiAccepted = checked == true
                                  ? catalog.ai
                                  : null,
                            ),
                      documents: [catalog.ai],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _welcomeHeader(double height, bool upgrading) {
    final disabled = _account.busy || !_account.restored;
    final guest = TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xffbdc9df)
            : const Color(0xff56647c),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        textStyle: Theme.of(context).textTheme.bodyMedium,
      ),
      onPressed: disabled
          ? null
          : upgrading
          ? widget.onWelcomeExit ?? _clearForm
          : () => _submit(AuthMethod.guest),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.chevron_right_rounded, size: 17),
      label: UiText(upgrading ? '返回游客资料' : '游客体验'),
    );
    final brand = SizedBox(
      width: double.infinity,
      child: _WelcomeBrand(landingHeight: height),
    );
    if (MediaQuery.textScalerOf(context).scale(14) > 18 ||
        (upgrading && context.uiLanguage != InterfaceLanguage.chinese)) {
      return Column(
        children: [
          Align(alignment: AlignmentDirectional.topEnd, child: guest),
          brand,
        ],
      );
    }
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        brand,
        PositionedDirectional(end: 12, top: 6, child: guest),
      ],
    );
  }

  Widget _landing(List<Widget> content, bool upgrading) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: const ValueKey(_WelcomePane.landing),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _welcomeHeader(constraints.maxHeight, upgrading),
              const SizedBox(height: 12),
              Material(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xff222b3c)
                    : Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(36),
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: constraints.maxHeight < 735 ? 26 : 36,
                    bottom: (constraints.maxHeight * .029).clamp(16.0, 32.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: content,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _landingActions() {
    final capabilities = _account.capabilities;
    final disabled = _account.busy || !_account.restored;
    final unavailable = disabled || capabilities == null;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final link = dark ? const Color(0xffb5d4ef) : const Color(0xff335caa);
    final muted = dark ? const Color(0xffb6b6b6) : const Color(0xff596983);
    final small = theme.textTheme.bodySmall?.copyWith(color: muted);
    ButtonStyle pill(Color background, Color foreground) =>
        FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: const StadiumBorder(),
          textStyle: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        );
    return [
      FractionallySizedBox(
        widthFactor: .83,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              style: pill(const Color(0xff0bb760), Colors.white),
              onPressed:
                  unavailable ||
                      !capabilities.localSocialProviders.contains('wechat')
                  ? null
                  : () => _submit(AuthMethod.wechat),
              icon: const JovianIcon(Icons.wechat, size: 24),
              label: const UiText('微信登录', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              style: pill(
                dark ? const Color(0xff303c52) : const Color(0xffebf1fe),
                dark ? Colors.white : const Color(0xff335caa),
              ),
              onPressed: unavailable
                  ? null
                  : () => _openWelcomePane(_WelcomePane.phone),
              icon: const JovianIcon(Icons.phone_iphone_rounded, size: 21),
              label: const UiText('手机号登录', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
      const SizedBox(height: 2),
      Center(
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: link,
            textStyle: theme.textTheme.bodyMedium,
          ),
          onPressed: disabled ? null : _chooseSignInMethod,
          iconAlignment: IconAlignment.end,
          icon: JovianIcon(
            Icons.chevron_right_rounded,
            size: 16,
            outlineColor: link,
          ),
          label: const UiText('其他登录方式', textAlign: TextAlign.center),
        ),
      ),
      if (_validation case final message?)
        Semantics(
          liveRegion: true,
          child: UiText(
            message,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      const SizedBox(height: 14),
      Theme(
        data: theme.copyWith(
          checkboxTheme: CheckboxThemeData(
            side: BorderSide(
              color: dark ? const Color(0xff868686) : const Color(0xff97a1b3),
              width: 1.2,
            ),
            visualDensity: VisualDensity.compact,
            fillColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? link : null,
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: link,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _consentControls(disabled: disabled, muted: muted),
        ),
      ),
      if (capabilities != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: UiText(
            capabilities.localSocialProviders.isEmpty
                ? '微信和 QQ 登录暂不可用。'
                : '第三方登录使用本机模拟身份。',
            style: small,
            textAlign: TextAlign.center,
          ),
        ),
    ];
  }

  Future<void> _chooseSignInMethod() async {
    final capabilities = _account.capabilities;
    final method = await showGlassSheet<AuthMethod>(
      contentPadding: popupHeaderInsets,
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: popupButtonGap,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const PopupIcon(
                    Icons.login_rounded,
                    tone: PopupTone.blue,
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: UiText(
                        '选择登录方式',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  PopupCloseButton(
                    tooltip: context.uiLabel('关闭'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              for (final (method, label, available) in [
                (AuthMethod.phoneCode, '手机号登录', capabilities != null),
                (
                  AuthMethod.qq,
                  'QQ 登录',
                  capabilities?.localSocialProviders.contains('qq') == true,
                ),
                (
                  AuthMethod.wechat,
                  '微信登录',
                  capabilities?.localSocialProviders.contains('wechat') == true,
                ),
                (AuthMethod.password, '邮箱登录', capabilities != null),
                if (_registrationAvailable) (AuthMethod.register, '注册', true),
              ])
                ListTile(
                  contentPadding: const EdgeInsets.only(left: 16, right: 32),
                  leading: switch (method) {
                    AuthMethod.phoneCode => const PopupIcon(
                      Icons.phone_iphone_rounded,
                    ),
                    AuthMethod.qq => const PopupIcon(
                      Icons.chat_rounded,
                      tone: PopupTone.violet,
                    ),
                    AuthMethod.wechat => const PopupIcon(
                      Icons.forum_rounded,
                      tone: PopupTone.mint,
                    ),
                    AuthMethod.password => const PopupIcon(
                      Icons.email_rounded,
                      tone: PopupTone.gold,
                    ),
                    _ => const PopupIcon(
                      Icons.person_add_alt_rounded,
                      tone: PopupTone.pink,
                    ),
                  },
                  enabled: available,
                  title: UiText(label),
                  onTap: available
                      ? () => Navigator.pop(context, method)
                      : null,
                ),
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
      case AuthMethod.register:
        if (_registrationAvailable) {
          await _openWelcomePane(_WelcomePane.registration);
        }
      case AuthMethod.wechat || AuthMethod.qq:
        await _submit(method);
      default:
        break;
    }
  }

  Future<void> _openWelcomePane(_WelcomePane pane) async {
    final previous = _pane;
    if (_account.busy || pane == previous) return;
    if (pane != _WelcomePane.registration) {
      final catalog = _account.catalog;
      if (catalog == null) {
        _show('协议暂时无法加载，请刷新后重试。');
        return;
      }
      if (!await _acceptRequired(catalog) || !mounted || _pane != previous)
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
    _recoveredPhone = null;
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
    final catalog = _account.catalog;
    if (catalog == null) {
      _show('协议暂时无法加载，请刷新后重试。');
      return;
    }
    bool isCurrent() =>
        mounted &&
        identical(account, _account) &&
        _method == method &&
        _pane == pane &&
        AccountIdentifier.parse(_address.text)?.value == identifier.value;
    if (!await _acceptRequired(catalog) || !isCurrent()) return;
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
    final catalog = _account.catalog;
    if (catalog == null) {
      _show('协议暂时无法加载，请刷新后重试。');
      return;
    }
    final capabilities = _account.capabilities;
    if (capabilities == null) {
      _show('账号服务暂时无法连接，请刷新后重试。');
      return;
    }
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
          onCodeInvalidated: () {
            if (!mounted || _challenge != submittedChallenge) return;
            setState(() {
              _challenge = null;
              _code.clear();
            });
          },
        ) &&
        mounted) {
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
    if (identifier == null || !identifier.isPhone) {
      _show('请输入账号已绑定的手机号。');
      return;
    }
    final catalog = _account.catalog;
    if (catalog == null) {
      _show('协议暂时无法加载，请刷新后重试。');
      return;
    }
    if (!await _acceptRequired(catalog) || !mounted) return;
    FocusScope.of(context).unfocus();
    if (_validation != null) setState(() => _validation = null);
    final phone = identifier.value;
    final saved = await showDialog<bool>(
      barrierColor: popupBarrierColor,
      context: context,
      barrierDismissible: false,
      builder: (_) => PasswordRecoveryDialog(account: _account, phone: phone),
    );
    if (saved != true || !mounted) return;
    _password.clear();
    _selectMethod(AuthMethod.password);
    setState(() => _recoveredPhone = phone);
  }
}

class _WelcomeBrand extends StatelessWidget {
  const _WelcomeBrand({this.landingHeight});

  final double? landingHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final height = landingHeight;
    final landing = height != null;
    final size = landing ? (height * .13).clamp(76.0, 110.0) : 0.0;
    return Padding(
      padding: landing
          ? EdgeInsets.fromLTRB(
              12,
              ((height - 520) * .22).clamp(12.0, 88.0),
              12,
              8,
            )
          : const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          ExcludeSemantics(
            child: landing
                ? Image.asset(
                    'src/ui/assets/login-assistant-four-feet.png',
                    width: size,
                    height: size,
                    cacheWidth:
                        (size *
                                MediaQuery.devicePixelRatioOf(
                                  context,
                                ).clamp(2.0, 4.0))
                            .ceil(),
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.onPrimaryContainer,
                        child: const JovianIcon(Icons.public, size: 30),
                      ),
                      Transform.rotate(
                        angle: -.38,
                        child: Container(
                          width: 78,
                          height: 24,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: theme.colorScheme.primary,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          Semantics(
            header: true,
            child: UiText(
              '木星环',
              textAlign: TextAlign.center,
              style: landing
                  ? theme.textTheme.headlineMedium?.copyWith(
                      fontFamily: 'JovianHand',
                      fontFamilyFallback: const ['JovianSansSC'],
                      fontSize: 42,
                      height: 1.15,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w400,
                      color: dark ? Colors.white : Colors.black,
                    )
                  : theme.textTheme.headlineMedium,
            ),
          ),
          UiText(
            '在这里，慢慢认识自己',
            textAlign: TextAlign.center,
            style: landing
                ? theme.textTheme.bodyLarge?.copyWith(
                    color: dark ? Colors.white : const Color(0xff333333),
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
