import 'package:jovian_destiny/jovian_destiny.dart' show BirthPlace;
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/interface_language.dart';

Future<BirthPlace?> pickBirthPlace(
  BuildContext context,
  List<BirthPlace> places,
  BirthPlace? current, {
  String? countryCode,
  String title = '选择出生地点',
}) {
  final available = places
      .where(
        (place) =>
            place.district == null &&
            (countryCode == null || place.countryCode == countryCode),
      )
      .toList();
  return showDialog<BirthPlace>(
    barrierColor: popupBarrierColor,
    context: context,
    builder: (_) => _BirthPlacePicker(
      title: title,
      places: available,
      current: countryCode == null || current?.countryCode == countryCode
          ? current
          : null,
      country: countryCode == null ? null : available.firstOrNull?.country,
    ),
  );
}

String birthPlaceSearchKey(String value) =>
    value.replaceAll(RegExp(r'[\s·・/／,，]+'), '').toLowerCase();

bool birthPlaceMatches(BirthPlace place, String query) =>
    birthPlaceSearchKey(place.name).contains(query) ||
    place.adminCode?.toLowerCase() == query;

class _BirthPlacePicker extends StatefulWidget {
  const _BirthPlacePicker({
    required this.title,
    required this.places,
    required this.current,
    this.country,
  });

  final String title;
  final List<BirthPlace> places;
  final BirthPlace? current;
  final String? country;

  @override
  State<_BirthPlacePicker> createState() => _BirthPlacePickerState();
}

class _BirthPlacePickerState extends State<_BirthPlacePicker> {
  static const _labels = ['选择国家或地区', '选择省或州', '选择城市'];
  final _scroll = ScrollController();
  late final List<String> _path = [
    if (widget.current case final current?) ...[
      current.country,
      current.region,
    ] else if (widget.country case final country?)
      country,
  ];
  late BirthPlace? _selected = switch (widget.current) {
    final current? =>
      widget.places
          .where(
            (place) =>
                place.countryCode == current.countryCode &&
                place.region == current.region &&
                place.city == current.city,
          )
          .firstOrNull,
    null => null,
  };
  String _query = '';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _browse(String? next) {
    setState(() {
      if (next == null) {
        _path.removeLast();
      } else {
        _path.add(next);
      }
      _selected = null;
    });
    _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final search = birthPlaceSearchKey(_query);
    final depth = _path.length;
    final searching = search.isNotEmpty;
    final canBrowseBack =
        !searching && depth > (widget.country == null ? 0 : 1);
    final places = searching
        ? widget.places
              .where((place) => birthPlaceMatches(place, search))
              .take(40)
              .toList()
        : widget.places.where((place) {
            final divisions = _divisions(place);
            for (var level = 0; level < depth; level++) {
              if (divisions[level] != _path[level]) return false;
            }
            return true;
          }).toList();
    final browseOptions = !searching && depth < _labels.length - 1
        ? places.map((place) => _divisions(place)[depth]).toSet().toList()
        : const <String>[];
    final list = browseOptions.isNotEmpty
        ? [
            for (final name in browseOptions)
              ListTile(
                title: Text(name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _browse(name),
              ),
          ]
        : [
            for (final place in places)
              ListTile(
                title: Text(switch (place) {
                  _ when searching => place.name,
                  _ when place.region == '${place.city}市' => place.region,
                  _ => place.city,
                }),
                selected: _selected?.id == place.id,
                trailing: _selected?.id == place.id
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => setState(() => _selected = place),
              ),
          ];
    final actions = Wrap(
      alignment: WrapAlignment.end,
      spacing: popupButtonGap,
      runSpacing: popupButtonGap,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const UiText('取消'),
        ),
        FilledButton(
          onPressed: _selected == null
              ? null
              : () => Navigator.pop(context, _selected),
          child: const UiText('确认'),
        ),
      ],
    );
    return PopScope<BirthPlace>(
      canPop: !canBrowseBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && canBrowseBack) _browse(null);
      },
      child: GlassDialog(
        alignment: Alignment.bottomCenter,
        insetPadding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SizedBox(
            height: 480,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final rowHeight = MediaQuery.textScalerOf(
                    context,
                  ).scale(kMinInteractiveDimension);
                  final pinActions =
                      constraints.maxHeight >=
                      rowHeight + kMinInteractiveDimension + popupButtonGap;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ListView(
                          controller: _scroll,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          children: [
                            Semantics(
                              header: true,
                              child: PopupHeading(
                                Icons.location_on_rounded,
                                UiText(
                                  widget.title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                tone: PopupTone.mint,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              decoration: InputDecoration(
                                labelText: context.uiLabel('搜索城市'),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Color(0xff4979d7),
                                ),
                              ),
                              onChanged: (value) =>
                                  setState(() => _query = value),
                            ),
                            const SizedBox(height: popupButtonGap),
                            if (canBrowseBack)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.arrow_back),
                                  label: Text(_path.join(' · ')),
                                  onPressed: () => _browse(null),
                                ),
                              ),
                            if (canBrowseBack)
                              const SizedBox(height: popupButtonGap),
                            if (!searching) UiText(_labels[depth]),
                            if (list.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(child: UiText('目录中没有匹配的地点。')),
                              )
                            else
                              ...list,
                            if (_selected case final selected?)
                              Text(selected.name),
                            if (!pinActions) ...[
                              const SizedBox(height: popupButtonGap),
                              actions,
                            ],
                          ],
                        ),
                      ),
                      if (pinActions) ...[
                        const SizedBox(height: popupButtonGap),
                        actions,
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  static List<String> _divisions(BirthPlace place) => [
    place.country,
    place.region,
  ];
}
