import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../../auth/control/account_controller.dart';
import '../../auth/model/session.dart';
import '../../auth/view/account_page.dart';
import '../control/report_history_controller.dart';
import '../model/guest_report_selection.dart';
import '../model/report_history.dart';

/// Entry point for report pages that display a saved result.
class GuestReportRetentionButton extends StatelessWidget {
  const GuestReportRetentionButton({super.key, required this.account});

  final AccountController? account;

  @override
  Widget build(BuildContext context) {
    final controller = account;
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final guest = controller.authorizedSession;
        if (guest?.kind != AccountKind.guest ||
            controller.capabilities?.guestReportRetentionAvailable != true ||
            controller.sessionChanging) {
          return const SizedBox.shrink();
        }
        return OutlinedButton(
          onPressed: controller.busy
              ? null
              : () => _choose(context, controller, guest!),
          child: const UiText('注册并保留'),
        );
      },
    );
  }

  Future<void> _choose(
    BuildContext context,
    AccountController account,
    AccountSession guest,
  ) async {
    final selection = await showDialog<GuestReportSelection>(
      context: context,
      builder: (_) => _GuestReportPicker(account: account, guest: guest),
    );
    if (!context.mounted ||
        selection == null ||
        account.sessionChanging ||
        account.authorizedSession?.scope != guest.scope) {
      return;
    }

    final navigator = Navigator.of(context);
    late final MaterialPageRoute<void> route;
    route = MaterialPageRoute(
      builder: (_) => AccountPage(
        account: account,
        guestReports: selection,
        onWelcomeExit: () {
          if (route.isCurrent) navigator.pop();
        },
      ),
    );
    await navigator.push(route);
  }
}

class _GuestReportPicker extends StatefulWidget {
  const _GuestReportPicker({required this.account, required this.guest});

  final AccountController account;
  final AccountSession guest;

  @override
  State<_GuestReportPicker> createState() => _GuestReportPickerState();
}

class _GuestReportPickerState extends State<_GuestReportPicker> {
  final _selected = <GuestReportReference>{};
  late final _histories = [
    for (final kind in ReportKind.values)
      ReportHistoryController(
        widget.account.reports,
        widget.guest.id,
        kind,
        widget.account.initialize,
      ),
  ];
  late final _changes = Listenable.merge([widget.account, ..._histories]);

  @override
  void dispose() {
    for (final history in _histories) {
      history.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _changes,
    builder: (context, _) {
      final current =
          !widget.account.sessionChanging &&
          widget.account.authorizedSession?.scope == widget.guest.scope &&
          !_histories.any((history) => history.locked);
      final hasReports = _histories.any(
        (history) => history.page?.entries.isNotEmpty == true,
      );
      return AlertDialog(
        title: const UiText('选择要保留的报告'),
        scrollable: true,
        content: !current
            ? const UiText('游客会话已变化，请返回后重新打开。')
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const UiText('勾选后的报告将保存到本次注册或登录的账户。未勾选的报告会随游客会话结束。'),
                  for (final history in _histories)
                    ..._category(context, history),
                  if (!hasReports &&
                      _histories.every(
                        (h) => !h.loading && h.listError == null,
                      ))
                    const UiText('当前游客会话没有已保存的报告。'),
                  if (_selected.length == GuestReportSelection.maximum)
                    const UiText('一次最多保留 100 份报告。'),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const UiText('取消'),
          ),
          FilledButton(
            onPressed: !current || _selected.isEmpty
                ? null
                : () => Navigator.of(
                    context,
                  ).pop(GuestReportSelection(widget.guest.id, _selected)),
            child: const UiText('继续登录或注册'),
          ),
        ],
      );
    },
  );

  List<Widget> _category(
    BuildContext context,
    ReportHistoryController history,
  ) {
    final page = history.page;
    final kind = history.kind;
    if (page?.entries.isEmpty == true && history.listError == null)
      return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: UiText(
          kind.label,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      for (final entry in page?.entries ?? const <ReportEntry>[])
        _option(context, kind, entry),
      if (history.loading)
        const LinearProgressIndicator()
      else if (history.listError != null || page?.nextCursor != null)
        TextButton(
          onPressed: page == null ? history.refresh : history.more,
          child: UiText(history.listError == null ? '加载更多报告' : '重试读取报告'),
        ),
    ];
  }

  Widget _option(BuildContext context, ReportKind kind, ReportEntry entry) {
    final reference = (kind: kind, id: entry.id);
    final checked = _selected.contains(reference);
    final saved = entry.savedAt.toLocal();
    final format = MaterialLocalizations.of(context);
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(entry.title),
      subtitle: Text(
        '${format.formatMediumDate(saved)} ${format.formatTimeOfDay(TimeOfDay.fromDateTime(saved))}',
      ),
      value: checked,
      onChanged: !checked && _selected.length == GuestReportSelection.maximum
          ? null
          : (value) => setState(() {
              // Start with no selections. A report is retained only after opt-in.
              if (value == true) {
                _selected.add(reference);
              } else {
                _selected.remove(reference);
              }
            }),
    );
  }
}
