import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/minimal_form.dart';
import '../model/birth_profile_draft.dart';
import 'birth_display_labels.dart';
import 'birth_place_picker.dart';
import 'birth_time_date_picker.dart';

class BirthProfileEditor extends StatefulWidget {
  const BirthProfileEditor({
    super.key,
    required this.loadPlaces,
    required this.submitLabel,
    required this.onSubmit,
    this.busy = false,
    this.showTimeHint = false,
    this.minimumHeight = 0,
    this.requireKnownTime = false,
    this.initialDraft = const BirthProfileDraft(),
    this.countryCode,
    this.timePicker,
    this.timeLabel,
    this.dialogBuilder,
  });

  final Future<List<BirthPlace>> Function() loadPlaces;
  final String submitLabel;
  final Widget Function(Widget fields, Widget submit)? dialogBuilder;
  final ValueChanged<BirthProfile> onSubmit;
  final bool busy;
  final bool showTimeHint;
  final double minimumHeight;
  final bool requireKnownTime;
  final BirthProfileDraft initialDraft;
  final String? countryCode;
  final Future<BirthTime?> Function(BuildContext, BirthTime?)? timePicker;
  final String Function(BuildContext, BirthTime)? timeLabel;

  @override
  State<BirthProfileEditor> createState() => _BirthProfileEditorState();
}

class _BirthProfileEditorState extends State<BirthProfileEditor> {
  late BirthDate? _date = widget.initialDraft.date;
  late BirthTime? _time = widget.initialDraft.time;
  late Future<List<BirthPlace>> _places = widget.loadPlaces();
  late BirthPlace? _place = switch (widget.initialDraft.place) {
    final place?
        when widget.countryCode == null ||
            place.countryCode == widget.countryCode =>
      place,
    _ => null,
  };
  late BirthGender? _gender = widget.initialDraft.gender;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dialog = widget.dialogBuilder;
    final genders = [
      for (final (gender, label) in const [
        (BirthGender.female, '女'),
        (BirthGender.male, '男'),
      ])
        (
          label: context.uiLabel(label),
          selected: _gender == gender,
          onTap: widget.busy ? null : () => _update(() => _gender = gender),
        ),
    ];
    final fields = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _choice(
          icon: Icons.calendar_today_rounded,
          tone: PopupTone.blue,
          label: '出生日期',
          action: '选择出生日期',
          value: _date == null ? null : _dateLabel(context, _date!),
          hint: '选择出生年月日',
          pick: _pickDate,
        ),
        _choice(
          icon: Icons.schedule_rounded,
          tone: PopupTone.violet,
          label: '出生时间',
          action: '选择出生时间',
          value: _time == null
              ? null
              : (widget.timeLabel ?? birthTimeLabel)(context, _time!),
          hint: '选择出生时间',
          pick: _pickTime,
        ),
        FutureBuilder<List<BirthPlace>>(
          future: _places,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TextButton(
                onPressed: () => setState(() => _places = widget.loadPlaces()),
                child: const UiText('出生地目录加载失败，点击重试'),
              );
            }
            final places = snapshot.data;
            return _choice(
              icon: Icons.location_on_rounded,
              tone: PopupTone.mint,
              label: '出生地点',
              action: '选择出生地点',
              value: _place?.name,
              hint: '选择出生城市',
              pick: places == null ? null : () => _pickPlace(places),
            );
          },
        ),

        if (dialog == null)
          FormSegments(label: context.uiLabel('性别'), children: genders)
        else
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const PopupIcon(
                  Icons.person_rounded,
                  tone: PopupTone.pink,
                  size: 28,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: UiText('性别', style: theme.textTheme.bodyMedium),
                ),
                for (final option in genders)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: ChoiceChip(
                        selected: option.selected,
                        onSelected: option.onTap == null
                            ? null
                            : (_) => option.onTap!(),
                        label: Center(
                          child: Text(
                            option.label,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                        side: BorderSide.none,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (widget.showTimeHint)
          Padding(
            padding: EdgeInsets.only(top: dialog == null ? 16 : 8),
            child: UiText('请按出生地的当地时间填写', style: formNoteStyle(context)),
          ),
        if (dialog == null) const SizedBox(height: 22),
        if (_error case final error?)
          Semantics(
            liveRegion: true,
            child: UiText(
              error,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
    final submit = FilledButton(
      style: dialog == null ? formActionStyle(context) : null,
      onPressed: widget.busy ? null : _submit,
      child: UiText(widget.submitLabel),
    );
    if (dialog != null) return dialog(fields, submit);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.minimumHeight),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [fields, submit],
      ),
    );
  }

  Widget _choice({
    required IconData icon,
    required PopupTone tone,
    required String label,
    required String action,
    required String hint,
    required String? value,
    required VoidCallback? pick,
  }) => Tooltip(
    message: context.uiLabel(action),
    excludeFromSemantics: true,
    child: Semantics(
      label: context.uiLabel(action),
      child: widget.dialogBuilder != null
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: OutlinedButton(
                key: ValueKey(action),
                onPressed: widget.busy ? null : pick,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  minimumSize: const Size(48, 54),
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: .5),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Row(
                  children: [
                    PopupIcon(icon, tone: tone, size: 28),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UiText(
                            label,
                            style: formNoteStyle(
                              context,
                            ).copyWith(fontSize: 12),
                          ),
                          Text(
                            value ?? context.uiLabel(hint),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: formNoteStyle(context).color,
                    ),
                  ],
                ),
              ),
            )
          : FormChoiceRow(
              buttonKey: ValueKey(action),
              label: context.uiLabel(label),
              hint: context.uiLabel(hint),
              value: value,
              onPressed: widget.busy ? null : pick,
            ),
    ),
  );

  String _dateLabel(BuildContext context, BirthDate date) =>
      context.uiLanguage == InterfaceLanguage.chinese
      ? '${date.year} 年 ${date.month} 月 ${date.day} 日'
      : birthDateText(date);

  void _update(VoidCallback apply) => setState(() {
    apply();
    _error = null;
  });

  Future<void> _pickDate() async {
    final date = await pickBirthDate(context, _date);
    if (!mounted || date == null || widget.busy) return;
    _update(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time =
        await (widget.timePicker?.call(context, _time) ??
            pickBirthTime(
              context,
              _time,
              requireKnownTime: widget.requireKnownTime,
            ));
    if (!mounted || time == null || widget.busy) return;
    _update(() => _time = time);
  }

  Future<void> _pickPlace(List<BirthPlace> places) async {
    final place = await pickBirthPlace(
      context,
      places,
      _place,
      countryCode: widget.countryCode,
    );
    if (!mounted || place == null || widget.busy) return;
    _update(() => _place = place);
  }

  void _submit() {
    final date = _date;
    final time = _time ?? const BirthTime();
    final place = _place;
    final gender = _gender;
    if (date == null ||
        !date.isValid() ||
        !time.isValid ||
        place == null ||
        gender == null) {
      setState(() => _error = '请核对出生日期和时间，并选择出生地和性别。');
      return;
    }
    if (widget.requireKnownTime && !time.timeKnown) {
      setState(() => _error = '请填写并核对出生小时和分钟。');
      return;
    }
    setState(() => _error = null);
    widget.onSubmit(
      BirthProfile(date: date, time: time, place: place, gender: gender),
    );
  }
}
