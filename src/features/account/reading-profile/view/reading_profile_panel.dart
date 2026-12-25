import 'package:material_ui/material_ui.dart';

import '../../../../ui/glass_popup.dart';
import '../../../../ui/interface_language.dart';
import '../../../../ui/minimal_form.dart';

import '../../view/account_entry_card.dart';
import '../../view/permission_style.dart';
import '../control/reading_profile_controller.dart';
import '../model/account_reading_profile.dart';
import 'birth_selection.dart';

class ReadingProfilePanel extends StatefulWidget {
  const ReadingProfilePanel({
    super.key,
    required this.profile,
    this.privacy = false,
  });

  final ReadingProfileController profile;
  final bool privacy;

  @override
  State<ReadingProfilePanel> createState() => _ReadingProfilePanelState();
}

class _ReadingProfilePanelState extends State<ReadingProfilePanel>
    with AutomaticKeepAliveClientMixin {
  DialogRoute<String>? _selection;

  ReadingProfileController get _profile => widget.profile;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    if (_selection case final route?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    super.dispose();
  }

  Future<void> _select(ReadingField field, String initial) async {
    if (_selection != null || !_profile.current) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<String>(
      barrierColor: popupBarrierColor,
      context: context,
      builder: (_) =>
          BirthSelection(field: field, initial: initial, choose: navigator.pop),
    );
    _selection = route;
    final value = await navigator.push(route);
    _selection = null;
    if (mounted && value != null) _profile.setValue(field, value);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: _profile,
      builder: (context, _) {
        if (!_profile.current) return const SizedBox.shrink();
        final draft = _profile.draft;
        final busy = _profile.loading || _profile.saving;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.privacy) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PermissionHeading(
                      '出生资料可见性',
                      Icons.visibility_outlined,
                      permissionMint,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '资料默认保密。公开并保存后，其他已登录用户可查看对应资料。',
                      style: permissionHint(context),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Semantics(
                header: true,
                child: Text(
                  '出生资料',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (draft != null) ...[
              if (widget.privacy)
                AccountEntryGroup(
                  children: [
                    for (final field in ReadingField.values)
                      PermissionSwitch(
                        icon: _fieldIcon(field).$1,
                        color: _fieldIcon(field).$2,
                        title: Text('公开${field.label}'),
                        value: draft.isVisible(field),
                        onChanged: busy
                            ? null
                            : (value) => _profile.setVisibility(field, value),
                      ),
                  ],
                )
              else ...[
                for (final field in ReadingField.values.take(3))
                  _field(field, draft.value(field), busy),
                FormSegments(
                  label: ReadingField.gender.label,
                  children: [
                    for (final (value, label) in const [
                      ('', '不填写'),
                      ('female', '女'),
                      ('male', '男'),
                      ('other', '其他'),
                    ])
                      (
                        label: label,
                        selected: draft.fields.gender == value,
                        onTap: busy
                            ? null
                            : () =>
                                  _profile.setValue(ReadingField.gender, value),
                      ),
                  ],
                ),
              ],
            ],
            if (busy) const LinearProgressIndicator(),
            if (_profile.notice case final message?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Semantics(liveRegion: true, child: Text(message)),
              ),
            if (_profile.conflict)
              OutlinedButton(
                style: widget.privacy ? permissionAction(context) : null,
                onPressed: busy ? null : () => _profile.load(discard: true),
                child: const UiText('放弃本次修改并加载最新资料'),
              )
            else if (_profile.failed)
              OutlinedButton(
                style: widget.privacy ? permissionAction(context) : null,
                onPressed: busy ? null : () => _profile.load(),
                child: const UiText('重新加载出生资料'),
              )
            else if (draft != null)
              Padding(
                padding: EdgeInsets.only(top: widget.privacy ? 12 : 8),
                child: FilledButton(
                  style: widget.privacy
                      ? permissionSave
                      : formActionStyle(context),
                  onPressed: busy || !_profile.dirty ? null : _profile.save,
                  child: Text(
                    _profile.saving
                        ? '保存中…'
                        : widget.privacy
                        ? '保存出生资料可见性'
                        : '保存出生资料',
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  (IconData, Color) _fieldIcon(ReadingField field) => switch (field) {
    ReadingField.birthDate => (Icons.calendar_month_outlined, permissionBlue),
    ReadingField.birthTime => (Icons.schedule_outlined, permissionViolet),
    ReadingField.birthPlace => (Icons.place_outlined, permissionRose),
    ReadingField.gender => (Icons.person_outline, permissionGold),
  };
  Widget _field(ReadingField field, String value, bool disabled) =>
      FormChoiceRow(
        label: field.label,
        value: value.isEmpty ? null : field.display(value),
        hint: '未填写',
        onPressed: disabled ? null : () => _select(field, value),
      );
}
