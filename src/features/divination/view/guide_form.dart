import 'dart:async';

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/reading_glass.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/chat_time_label.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/report_body.dart';
import '../../../ui/swipe_back.dart';
import '../../../ui/theme.dart'
    show jovianTabToolbarActionMetrics, jovianTabToolbarHeight;

import 'composer_attachment.dart';
import 'composer_attachment_view.dart';
import 'daily_entry_icon.dart';
import 'guide_composer.dart';
import 'guide_conversation.dart';
import 'guide_landing.dart';
import 'guide_weather.dart';
import 'guide_report_delivery.dart';
import 'jelly_wardrobe.dart';
import 'legacy_reading_archive_view.dart';
import 'liuyao_form.dart';
import 'offline_report_sample.dart';
import 'reading_report_dialog.dart';
import 'ritual/guide_ritual_dialog.dart';
import 'ritual/local_tarot.dart';

class GuideForm extends StatefulWidget {
  const GuideForm({
    super.key,
    this.online,
    this.sunSign,
    this.openSynastry,
    this.openAiPermissions,
    this.active = true,
    this.returnFromHistory,
    this.onHistoryVisibilityChanged,
    this.attachmentPicker,
    this.previewOfflineRitual =
        const bool.fromEnvironment('JOVIAN_OFFLINE_PROFILE') &&
        const bool.fromEnvironment('JOVIAN_TAROT_PREVIEW'),
  });

  final OnlineGuideController? online;
  final String? sunSign;
  final VoidCallback? openSynastry;
  final VoidCallback? openAiPermissions;
  final bool active;
  final VoidCallback? returnFromHistory;
  final ValueChanged<bool>? onHistoryVisibilityChanged;
  final ComposerAttachmentPicker? attachmentPicker;
  final bool previewOfflineRitual;

  @override
  State<GuideForm> createState() => _GuideFormState();
}

class _GuideFormState extends State<GuideForm>
    with AutomaticKeepAliveClientMixin {
  final _form = GlobalKey<FormState>();
  final _scaffold = GlobalKey<ScaffoldState>();
  final _historyButton = GlobalKey();
  final _historyHighlight = ValueNotifier(0.0);
  final _localHistory = <String, GuideHistoryEntry>{};
  bool _historyEntryOpened = false;
  final _question = TextEditingController();
  final _questionFocus = FocusNode();
  final _ritualChanges = ValueNotifier(0);
  StreamSubscription<void>? _onlineChanges;
  DialogRoute<void>? _ritualRoute;
  DialogRoute<void>? _reportRoute;
  DialogRoute<void>? _historyPreviewRoute;
  GuideRitualPresentation? _presentation;
  LocalRitualSession? _localRitual;
  LegacyGuideConversation? _openLegacyConversation;
  String? _legacyResumeError;
  final _messageFiles = <String, List<ComposerAttachment>>{};
  ({String text, TextEditingValue draft, List<ComposerAttachment> attachments})?
  _pendingQuestion;
  final _ownedAttachments = <ComposerAttachment>{};
  final _draftAttachments = <ComposerAttachment>[];
  final _offlineAttachments = <List<ComposerAttachment>>[];
  Object? _attachmentSelection;
  String? _attachmentError;

  @override
  bool get wantKeepAlive => true;

  bool get _canPreview => widget.online == null && widget.previewOfflineRitual;
  GuideRitualSnapshot? get _snapshot =>
      _localRitual?.ritual.snapshot ?? widget.online?.reading?.snapshot;

  @override
  void initState() {
    super.initState();
    _attachOnline();
    _openProfileHistory();
  }

  @override
  void didUpdateWidget(GuideForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.returnFromHistory == null) _openProfileHistory();
    if (oldWidget.online != widget.online ||
        oldWidget.previewOfflineRitual != widget.previewOfflineRitual) {
      unawaited(_onlineChanges?.cancel());
      _onlineChanges = null;
      _localHistory.clear();
      _clearDraft();
      _attachOnline();
    }
    if (oldWidget.active && !widget.active) {
      _removeReportRoute();
    }
    if ((!oldWidget.active && widget.active) ||
        (oldWidget.returnFromHistory != null &&
            widget.returnFromHistory == null)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openFinishedReport();
      });
    }
    if ((oldWidget.active && !widget.active) ||
        (oldWidget.returnFromHistory != null &&
            widget.returnFromHistory == null)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (!widget.active || widget.returnFromHistory == null)) {
          _scaffold.currentState?.closeDrawer();
        }
      });
    }
  }

  void _openProfileHistory() {
    if (widget.returnFromHistory == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.active && widget.returnFromHistory != null) {
        _openHistory();
      }
    });
  }

  void _attachOnline() {
    final online = widget.online;
    if (online == null) return;
    _onlineChanges = online.changes.listen((_) {
      if (!mounted) return;
      setState(() {});
      _ritualChanges.value++;
      _openFinishedReport();
    });
    unawaited(online.restore());
  }

  @override
  void dispose() {
    unawaited(_onlineChanges?.cancel());
    _removeRitualRoute();
    _removeReportRoute();
    _historyHighlight.dispose();
    _ritualChanges.dispose();
    _question.dispose();
    _questionFocus.dispose();
    _releaseAttachments();
    super.dispose();
  }

  void _sendQuestion() {
    if (_attachmentSelection != null ||
        widget.online?.busy == true ||
        _ritualRoute != null)
      return;
    final question = _question.text.trim();
    if (question.isEmpty && _draftAttachments.isNotEmpty) {
      unawaited(_sendAttachments());
      return;
    }
    final online = widget.online;
    if (_form.currentState?.validate() != true) return;
    if (online == null) {
      if (!_canPreview || !widget.active) return;
      FocusScope.of(context).unfocus();
      setState(() {
        _localRitual = LocalRitualSession.forQuestion(question);
        _question.clear();
      });
      _openRitual();
      return;
    }
    FocusScope.of(context).unfocus();
    _presentation = null;
    setState(() {
      _pendingQuestion = (
        text: question,
        draft: _question.value,
        attachments: _takeDraftAttachments(),
      );
      _question.clear();
    });
    unawaited(_startOnline(online, question));
  }

  Future<void> _startOnline(
    OnlineGuideController online,
    String question,
  ) async {
    await online.start(
      question,
      automatic: false,
      tarotFirst: true,
      attachmentNames: _attachmentNames(_pendingQuestion!.attachments),
    );
    _finishQuestion(online);
  }

  void _finishQuestion(OnlineGuideController online) {
    final pending = _pendingQuestion;
    if (!mounted || widget.online != online || pending == null) return;
    final turn = online.activeTranscript.lastOrNull;
    if (online.reading != null) {
      setState(() {
        final files = _acceptQuestion();
        if (turn != null) _messageFiles[turn.id] = files;
      });
      if (_snapshot?.stage case GuideStage.cast || GuideStage.draw) {
        _openRitual();
      }
    } else if (online.canRetry || online.questionStopped) {
      setState(() {
        if (_question.text.isEmpty) _question.value = pending.draft;
        for (final attachment in pending.attachments) {
          if (!_draftAttachments.contains(attachment)) {
            _draftAttachments.add(attachment);
          }
        }
        if (online.questionStopped) _pendingQuestion = null;
      });
    } else if (turn != null &&
        turn.reply != null &&
        turn.question == pending.text) {
      setState(() => _messageFiles[turn.id] = _acceptQuestion());
    }
  }

  List<ComposerAttachment> _takeDraftAttachments() {
    final attachments = List.of(_draftAttachments);
    _draftAttachments.clear();
    _attachmentError = null;
    return attachments;
  }

  List<ComposerAttachment> _acceptQuestion() {
    final pending = _pendingQuestion!;
    _draftAttachments.removeWhere(pending.attachments.contains);
    if (_question.text == pending.draft.text) _question.clear();
    _pendingQuestion = null;
    return pending.attachments;
  }

  List<String> _attachmentNames(List<ComposerAttachment> attachments) => [
    for (final attachment in attachments) attachment.name,
  ];

  Future<void> _sendAttachments() async {
    final online = widget.online;
    FocusScope.of(context).unfocus();
    final attachments = _takeDraftAttachments();
    setState(() {
      if (online == null) _offlineAttachments.add(attachments);
    });
    if (online == null) return;
    final id = await online.addAttachments(_attachmentNames(attachments));
    if (id != null &&
        mounted &&
        widget.online == online &&
        attachments.every(_ownedAttachments.contains)) {
      setState(() => _messageFiles[id] = attachments);
    }
  }

  Future<void> _addAttachment(ComposerAttachmentKind kind) async {
    final picker = widget.attachmentPicker;
    if (picker == null ||
        _attachmentSelection != null ||
        widget.online?.busy == true)
      return;
    final attempt = Object();
    setState(() {
      _attachmentSelection = attempt;
      _attachmentError = null;
    });
    try {
      final files = await picker(kind);
      if (!mounted || _attachmentSelection != attempt) {
        for (final file in files) {
          file.release();
        }
        return;
      }
      setState(() {
        _ownedAttachments.addAll(files);
        _draftAttachments.addAll(files);
      });
    } catch (_) {
      if (mounted && _attachmentSelection == attempt) {
        setState(() => _attachmentError = '未能读取所选附件，请重新选择。');
      }
    } finally {
      if (mounted && _attachmentSelection == attempt) {
        setState(() => _attachmentSelection = null);
      }
    }
  }

  void _removeAttachment(ComposerAttachment attachment) {
    setState(() {
      _draftAttachments.remove(attachment);
      _attachmentError = null;
      if (_pendingQuestion?.attachments.contains(attachment) != true) {
        _ownedAttachments.remove(attachment);
        attachment.release();
      }
    });
  }

  void _releaseAttachments() {
    for (final attachment in _ownedAttachments) {
      attachment.release();
    }
    _ownedAttachments.clear();
    _attachmentSelection = null;
  }

  void _openRitual() {
    final online = widget.online;
    if (!widget.active ||
        _ritualRoute != null ||
        _reportRoute != null ||
        _snapshot == null)
      return;
    if (_localRitual case final preview?) {
      _presentRitual(
        (route, navigator) => GuideRitualDialog(
          presentation: preview.presentation,
          changes: _ritualChanges,
          snapshot: () => preview.ritual.snapshot,
          busy: () => false,
          error: () => null,
          retry: () => null,
          choose: (slot) {
            if (!mounted || !route.isCurrent) return;
            preview.pick(slot);
            _ritualChanges.value++;
          },
          toss: () {
            if (!mounted || !route.isCurrent) return;
            preview.toss();
            _ritualChanges.value++;
          },
          pause: () {
            if (route.isCurrent) navigator.pop();
          },
        ),
      );
      return;
    }
    if (online == null || !online.canContinue) return;
    final historyId = online.activeHistoryId;
    final presentation = _presentation ??= GuideRitualPresentation(
      readingId: historyId,
    );
    _presentRitual(
      (route, navigator) => GuideRitualDialog(
        presentation: presentation,
        changes: _ritualChanges,
        snapshot: () => mounted ? _snapshot : null,
        preparedTarot: () => mounted ? online.preparedTarotSlots : null,
        busy: () => mounted && (widget.online?.busy ?? false),
        error: () => mounted ? widget.online?.message : null,
        openAiPermissions: () {
          final open = widget.openAiPermissions;
          if (!mounted || !online.needsAiPermission || open == null) {
            return null;
          }
          return () {
            if (!route.isCurrent) return;
            navigator.pop();
            open();
          };
        },
        retry: () {
          final online = mounted ? widget.online : null;
          return online?.canRetry == true ? online!.retry : null;
        },
        toss: () => unawaited(online.toss()),
        choose: (slot) => unawaited(online.pick(slot)),
        pause: () {
          if (route.isCurrent) navigator.pop();
        },
      ),
    );
  }

  void _presentRitual(
    Widget Function(DialogRoute<void>, NavigatorState) buildDialog,
  ) {
    final navigator = Navigator.of(context, rootNavigator: true);
    final motionOff = MediaQuery.disableAnimationsOf(context);
    late final DialogRoute<void> route;
    route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      animationStyle: motionOff ? AnimationStyle.noAnimation : null,
      builder: (_) => buildDialog(route, navigator),
    );
    _ritualRoute = route;
    unawaited(
      navigator.push(route).then((_) async {
        await route.completed;
        if (!mounted || _ritualRoute != route) return;
        final preview = _localRitual?.ritual.snapshot;
        final finished = preview != null && preview.stage == GuideStage.reading;
        setState(() {
          _ritualRoute = null;
          if (finished) {
            _question.text = preview.question;
            _localRitual = null;
          }
        });
        if (finished) {
          _openReport(OnlineReading(preview), sample: true);
        } else {
          _openFinishedReport();
        }
      }),
    );
  }

  void _removeRitualRoute() {
    final route = _ritualRoute;
    _ritualRoute = null;
    _removeDialogRoute(route);
  }

  void _openFinishedReport() {
    final online = widget.online;
    final reading = online?.reading;
    if (!widget.active ||
        widget.returnFromHistory != null ||
        _openLegacyConversation != null ||
        _historyPreviewRoute != null ||
        _reportRoute != null ||
        _ritualRoute != null ||
        _scaffold.currentState?.isDrawerOpen == true ||
        online == null ||
        online.busy ||
        reading == null ||
        reading.snapshot.stage != GuideStage.reading ||
        reading.report == null ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    _openReport(reading);
  }

  void _saveTarot(GuideHistoryEntry entry) {
    final online = widget.online;
    if (online != null) {
      unawaited(online.saveLocalTarot(entry));
    } else {
      setState(() => _localHistory[entry.id] = entry);
    }
    _openReport(entry.reading, freshTarot: entry);
  }

  void _openReport(
    OnlineReading reading, {
    GuideHistoryEntry? archived,
    GuideHistoryEntry? freshTarot,
    bool sample = false,
  }) {
    if (!widget.active || _reportRoute != null || _ritualRoute != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final navigator = Navigator.of(context, rootNavigator: true);
    final owner = widget.online;
    final isCurrent =
        archived == null &&
        reading.report != null &&
        identical(owner?.reading, reading);
    late final DialogRoute<void> route;
    route = readingReportRoute(
      context,
      reading,
      revealTarotOnOpen: archived != null,
      localDraw: sample && reading.report == null,
      onCardRevealed: isCurrent && owner != null && !reading.snapshot.tarotFirst
          ? (slot) {
              if (_reportRoute == route && identical(owner.reading, reading)) {
                unawaited(owner.revealTarotSlots({slot}));
              }
            }
          : null,
      history:
          archived ??
          freshTarot ??
          owner?.history
              .where((entry) => identical(entry.reading, reading))
              .firstOrNull ??
          (isCurrent ? owner?.activeHistoryEntry : null),
      archiveTarget: sample || archived != null ? null : _historyButtonCenter,
      onArchiveHighlight: sample || archived != null
          ? null
          : (value) {
              if (mounted && _reportRoute == route) {
                _historyHighlight.value = value;
              }
            },
    );
    _reportRoute = route;
    unawaited(
      navigator.push(route).then((_) async {
        if (!mounted || _reportRoute != route) return;
        bool showingCurrentReport() =>
            isCurrent &&
            widget.online == owner &&
            identical(owner?.reading, reading);

        // Reveal the question page as the report shrinks, while keeping the
        // route alive long enough to finish the flight to the history button.
        if (showingCurrentReport() && owner?.busy == false) {
          await _restart(preserveClosingReport: true);
        }
        await route.completed;
        if (!mounted || _reportRoute != route) return;
        _reportRoute = null;
        if (showingCurrentReport()) await _restart();
      }),
    );
  }

  Offset? _historyButtonCenter() {
    final anchor = _historyButton.currentContext?.findRenderObject();
    if (anchor is! RenderBox || !anchor.attached || !anchor.hasSize)
      return null;
    return anchor.localToGlobal(anchor.size.center(Offset.zero));
  }

  void _removeReportRoute() {
    final route = _reportRoute;
    final preview = _historyPreviewRoute;
    _reportRoute = null;
    _historyPreviewRoute = null;
    _historyHighlight.value = 0;
    _removeDialogRoute(route);
    _removeDialogRoute(preview);
  }

  void _removeDialogRoute(DialogRoute<void>? route) {
    if (route == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route.isActive) route.navigator?.removeRoute(route);
    });
  }

  Future<void> _restart({
    bool newConversation = false,
    bool preserveClosingReport = false,
  }) async {
    FocusScope.of(context).unfocus();
    setState(() => _clearDraft(preserveClosingReport: preserveClosingReport));
    await widget.online?.nextQuestion(
      carryContext: false,
      newConversation: newConversation,
    );
  }

  void _selectHistory(String id) {
    final online = widget.online;
    if (online?.busy == true) return;
    final entry = online?.archivedHistoryEntry(id) ?? _localHistory[id];
    if (entry == null || _openArchivedReport(entry) || online == null) return;
    _previewUnfinished(
      question: entry.reading.snapshot.question,
      resume: () => _resumeHistory(id),
    );
  }

  void _resumeHistory(String id) {
    final online = widget.online;
    if (online == null || online.busy) return;
    _closeHistory(selecting: true);
    if (online.activeHistoryId == id) {
      setState(() {
        _openLegacyConversation = null;
      });
      return;
    }
    setState(() {
      _clearDraft();
    });
    unawaited(online.openHistory(id));
  }

  bool _openArchivedReport(GuideHistoryEntry? entry) {
    if (entry == null || (entry.reading.report == null && !entry.tarotOnly))
      return false;
    _openReport(entry.reading, archived: entry);
    return true;
  }

  void _selectConversation(GuideTranscript conversation) {
    final online = widget.online;
    if (online == null || online.busy) return;
    final turn = conversation.turns.last;
    final latestReading = turn.readingId;
    if (latestReading != null &&
        _openArchivedReport(online.archivedHistoryEntry(latestReading))) {
      return;
    }
    _previewUnfinished(
      question: turn.question.isEmpty
          ? turn.attachmentNames.join('、')
          : turn.question,
      detail: turn.reply ?? turn.clarificationQuestion,
      resume: () => _resumeConversation(conversation.id),
    );
  }

  void _resumeConversation(String id) {
    final online = widget.online;
    if (online == null || online.busy) return;
    _closeHistory(selecting: true);
    if (online.activeConversationId == id) {
      setState(() {
        _openLegacyConversation = null;
      });
      return;
    }
    setState(() {
      _clearDraft();
    });
    unawaited(online.openConversation(id));
  }

  void _selectLegacyConversation(LegacyGuideConversation conversation) {
    final readings = conversation.messages
        .where((message) => message.archive != null || message.reading != null)
        .toList();
    final canResume =
        widget.online?.supportsLegacyRecovery == true &&
        readings.any(legacyReadingNeedsResume);
    if (!canResume) {
      if (_openArchivedReport(readings.singleOrNull?.reading)) return;
      _openLegacyArchive(conversation);
      return;
    }
    _previewUnfinished(
      question: conversation.title,
      resume: () => _resumeLegacyConversation(conversation),
    );
  }

  void _resumeLegacyConversation(LegacyGuideConversation conversation) {
    _closeHistory(selecting: true);
    setState(() {
      _openLegacyConversation = conversation;
      _legacyResumeError = null;
    });
  }

  void _previewUnfinished({
    required String question,
    required VoidCallback resume,
    String? detail,
  }) {
    _showHistoryDialog(
      (context) => GlassAlert(
        icon: Icons.forum_rounded,
        title: question.isEmpty ? const UiText('会话历史') : Text(question),
        content: detail == null || detail.isEmpty
            ? const UiText('这条记录没有可查看的报告。')
            : Text(detail),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const UiText('关闭'),
          ),
          FilledButton(
            onPressed: () {
              final route = _historyPreviewRoute;
              if (route == null || !route.isCurrent) return;
              final owner = widget.online;
              Navigator.of(context).pop();
              unawaited(
                route.completed.then((_) {
                  if (mounted &&
                      widget.active &&
                      identical(widget.online, owner)) {
                    resume();
                  }
                }),
              );
            },
            child: const UiText('继续对话'),
          ),
        ],
      ),
    );
  }

  void _openLegacyArchive(LegacyGuideConversation conversation) {
    _showHistoryDialog(
      (context) => GlassDialog(
        insetPadding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 900),
        child: LegacyReadingArchiveView(
          conversation: conversation,
          close: () => Navigator.of(context).pop(),
          backLabel: '关闭报告',
          expandSavedReport: true,
          openReport: (reading) => _openReport(
            reading,
            archived: conversation.messages
                .map((message) => message.reading)
                .whereType<GuideHistoryEntry>()
                .firstWhere((entry) => identical(entry.reading, reading)),
          ),
        ),
      ),
    );
  }

  void _showHistoryDialog(WidgetBuilder builder) {
    if (!widget.active ||
        _historyPreviewRoute != null ||
        _reportRoute != null ||
        _ritualRoute != null) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<void>(
      context: context,
      barrierColor: popupBarrierColor,
      builder: builder,
    );
    _historyPreviewRoute = route;
    unawaited(
      navigator.push(route).then((_) async {
        await route.completed;
        if (_historyPreviewRoute == route) _historyPreviewRoute = null;
      }),
    );
  }

  Future<void> _resumeLegacyReading(LegacyGuideMessage message) async {
    final online = widget.online;
    final conversation = _openLegacyConversation;
    if (online == null || conversation == null || online.busy) return;
    setState(() => _legacyResumeError = null);
    final failure = await online.resumeLegacyReading(conversation, message);
    if (!mounted ||
        widget.online != online ||
        _openLegacyConversation != conversation)
      return;
    if (failure != null) {
      setState(() => _legacyResumeError = failure);
      return;
    }
    setState(_clearDraft);
    if (_snapshot?.stage != GuideStage.reading) {
      _openRitual();
    } else {
      _openFinishedReport();
    }
  }

  void _openHistory() {
    FocusScope.of(context).unfocus();
    _scaffold.currentState?.openDrawer();
  }

  void _historyDrawerChanged(bool isOpen) {
    widget.onHistoryVisibilityChanged?.call(isOpen);
    if (isOpen) {
      _historyEntryOpened = false;
    } else if (mounted && widget.active) {
      if (!_historyEntryOpened) widget.returnFromHistory?.call();
      _openFinishedReport();
    }
  }

  void _closeHistory({bool selecting = false}) {
    _historyEntryOpened = selecting;
    FocusManager.instance.primaryFocus?.unfocus();
    _scaffold.currentState?.closeDrawer();
  }

  void _clearDraft({bool preserveClosingReport = false}) {
    _removeRitualRoute();
    _localRitual = null;
    if (!preserveClosingReport) _removeReportRoute();
    _presentation = null;
    _question.clear();
    _pendingQuestion = null;
    _openLegacyConversation = null;
    _messageFiles.clear();
    _releaseAttachments();
    _draftAttachments.clear();
    _offlineAttachments.clear();
    _attachmentError = null;
  }

  void _setSuggestedQuestion(String question) {
    _fillQuestion(_question, _questionFocus, question);
  }

  void _fillQuestion(
    TextEditingController text,
    FocusNode focus,
    String question,
  ) {
    text.value = TextEditingValue(
      text: question,
      selection: TextSelection.collapsed(offset: question.length),
    );
    focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final online = widget.online;
    final returnFromHistory = widget.returnFromHistory;
    final (width: actionWidth, :edge, :iconSize) =
        jovianTabToolbarActionMetrics(context);
    final deliveringReport =
        widget.active &&
        _ritualRoute == null &&
        _snapshot?.stage == GuideStage.reading &&
        online?.busy == true &&
        online?.reading?.report == null;
    final page = Scaffold(
      key: _scaffold,
      resizeToAvoidBottomInset: false,
      drawerEnableOpenDragGesture: false,
      onDrawerChanged: _historyDrawerChanged,
      drawer: SwipeBack(
        onBack: returnFromHistory == null ? null : _closeHistory,
        child: GuideConversationHistory(
          entries: online?.history ?? _localHistory.values.toList(),
          transcripts: online?.transcripts ?? const [],
          legacyConversations: online?.legacyConversations ?? const [],
          activeId:
              _openLegacyConversation?.id ??
              online?.activeConversationId ??
              online?.activeHistoryId,
          open: online?.busy == true ? null : _selectHistory,
          openConversation: online?.busy == true ? null : _selectConversation,
          openLegacyConversation: online?.busy == true
              ? null
              : _selectLegacyConversation,
          back: _closeHistory,
        ),
      ),
      appBar: _openLegacyConversation == null
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              forceMaterialTransparency: true,
              toolbarHeight: jovianTabToolbarHeight(context),
              leadingWidth: edge + actionWidth,
              leading: Padding(
                padding: EdgeInsetsDirectional.only(start: edge),
                child: _historyAction(context, iconSize),
              ),
              actionsPadding: EdgeInsetsDirectional.only(end: edge),
              actions: [
                SizedBox(
                  width: actionWidth,
                  child: IconButton(
                    style: bareIconStyle,
                    tooltip: context.uiLabel('新对话'),
                    icon: JovianIcon(
                      Icons.add_comment_outlined,
                      size: iconSize,
                    ),
                    onPressed: online?.busy == true
                        ? null
                        : () => _restart(newConversation: true),
                  ),
                ),
              ],
            ),
      body: SizedBox.expand(
        child: deliveringReport
            ? const GuideReportDelivery()
            : _openLegacyConversation == null
            ? _pageBody()
            : SafeArea(top: false, bottom: false, child: _pageBody()),
      ),
    );
    return SwipeBack(
      onBack: returnFromHistory == null && _openLegacyConversation == null
          ? null
          : () {
              if (_scaffold.currentState?.isDrawerOpen == true) {
                _closeHistory();
              } else {
                _closeLegacyPage();
              }
            },
      child: JellyWardrobe(sunSign: widget.sunSign, child: page),
    );
  }

  void _closeLegacyPage() {
    if (widget.returnFromHistory case final returnFromHistory?) {
      returnFromHistory();
    } else {
      setState(() => _openLegacyConversation = null);
    }
  }

  Widget _historyAction(BuildContext context, double iconSize) => IconButton(
    key: _historyButton,
    style: bareIconStyle,
    tooltip: context.uiLabel('会话历史'),
    icon: ValueListenableBuilder<double>(
      valueListenable: _historyHighlight,
      child: JovianIcon(Icons.menu_rounded, size: iconSize),
      builder: (context, highlight, icon) {
        if (highlight == 0) return icon!;
        final theme = Theme.of(context);
        final ink = IconTheme.of(context).color ?? theme.colorScheme.onSurface;
        final tint = theme.brightness == Brightness.dark
            ? const Color(0xffefe5ff)
            : const Color(0xffa395d6);
        return JovianIcon(
          Icons.menu_rounded,
          size: iconSize,
          color: Color.lerp(ink, tint, highlight * .38),
          shadows: [
            Shadow(
              color: tint.withValues(alpha: highlight * .38),
              blurRadius: 7,
            ),
          ],
        );
      },
    ),
    onPressed: _openHistory,
  );

  Widget _pageBody() {
    if (_openLegacyConversation case final conversation?) {
      final returnFromHistory = widget.returnFromHistory;
      return LegacyReadingArchiveView(
        key: ValueKey(conversation.id),
        conversation: conversation,
        backLabel: returnFromHistory == null ? '返回算事' : '返回个人中心',
        close: _closeLegacyPage,
        resume: widget.online?.supportsLegacyRecovery == true
            ? _resumeLegacyReading
            : null,
        busy: widget.online?.busy ?? false,
        resumeError: _legacyResumeError,
        openReport: _openReport,
      );
    }
    final ritual = _snapshot;
    if (ritual != null &&
        (_localRitual != null || ritual.stage != GuideStage.reading)) {
      return _buildRitualPrompt(ritual);
    }
    return _buildQuestionPage();
  }

  Widget _buildQuestionPage() {
    final online = widget.online;
    final busy = online?.busy ?? false;
    final reading = online?.reading;
    final previousQuestion = online?.previousQuestion;
    final transcript =
        online?.activeTranscript ?? const <GuideTranscriptTurn>[];
    final lastTurn = transcript.lastOrNull;
    final composerBusy = busy || _attachmentSelection != null;
    return GuideLanding(
      active: widget.active,
      formKey: _form,
      controller: _question,
      focusNode: _questionFocus,
      historyButton: _historyAction(
        context,
        jovianTabToolbarActionMetrics(context).iconSize,
      ),
      backButton: widget.returnFromHistory == null
          ? null
          : BackButton(onPressed: widget.returnFromHistory),
      onNewQuestion: busy ? null : () => _restart(newConversation: true),
      hintText: busy && _pendingQuestion != null
          ? _pendingQuestion!.text
          : previousQuestion == null
          ? '输入你想测算的问题…'
          : '接着上一题问',
      isSending: composerBusy,
      canSendText: online != null || _canPreview,
      hasAttachments: _draftAttachments.isNotEmpty,
      onSubmit: (_) => _sendQuestion(),
      onStop: online?.canStopUnderstanding == true
          ? online!.stopUnderstanding
          : null,
      actionButton: GuideComposerMenu(
        busy: composerBusy,
        suggest: _setSuggestedQuestion,
        startQuestion: _questionFocus.requestFocus,
        openSynastry: widget.openSynastry,
        addAttachment: widget.attachmentPicker == null ? null : _addAttachment,
      ),
      draftDetails: [
        if (_attachmentError case final message?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        if (_draftAttachments.isNotEmpty)
          ComposerAttachmentTray(
            attachments: _draftAttachments,
            remove: composerBusy ? null : _removeAttachment,
          ),
      ],
      details: [
        if (_canPreview ||
            (!busy && previousQuestion == null && reading == null))
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              LocalTarotEntry(key: ObjectKey(online), onReading: _saveTarot),
              OutlinedButton.icon(
                key: const ValueKey('try-liuyao'),
                style: dailyEntryButtonStyle,
                icon: const DailyEntryIcon.liuyao(),
                label: const UiText('每日六爻'),
                onPressed: () {
                  _questionFocus.unfocus();
                  showDialog<void>(
                    context: context,
                    barrierDismissible: false,
                    useSafeArea: false,
                    builder: (_) => const LiuYaoForm.daily(),
                  );
                },
              ),
              if (_canPreview)
                OutlinedButton.icon(
                  key: const ValueKey('preview-reading-report'),
                  icon: const JovianIcon(Icons.auto_stories_outlined, size: 18),
                  label: const UiText('预览报告'),
                  onPressed: () =>
                      _openReport(offlineReportSample(), sample: true),
                ),
            ],
          ),
        if (_canPreview)
          Builder(
            builder: (context) {
              final sky = context
                  .dependOnInheritedWidgetOfExactType<GuideSkySource>()
                  ?.sky;
              final style = Theme.of(context).textTheme.bodySmall;
              return UiText(
                '离线预览 · 报告为示例，不保存记录',
                style: sky?.usesLightInk == true
                    ? style?.copyWith(
                        color: Colors.white,
                        shadows: const [
                          Shadow(color: Color(0x990e122c), blurRadius: 4),
                        ],
                      )
                    : style,
              );
            },
          )
        else if (online == null)
          const UiText('算事服务当前未连接，暂时无法发送问题。'),
        if (!busy && reading?.report == null) ...[
          if (previousQuestion != null) _guideParagraph(previousQuestion),
          if (lastTurn?.reply != null &&
              lastTurn?.readingId == null &&
              online?.canRetry != true) ...[
            ChatTimeLabel(sentAt: lastTurn!.sentAt),
            _guideParagraph(lastTurn.question),
            Semantics(
              liveRegion: true,
              child: _guideParagraph(lastTurn.reply!),
            ),
          ],
          for (final files in _offlineAttachments)
            GuideQuestionBubble('', attachments: files),
          for (final turn in transcript)
            if (turn.readingId == null && turn.attachmentNames.isNotEmpty)
              GuideQuestionBubble(
                '',
                attachmentNames: turn.attachmentNames,
                attachments: _messageFiles[turn.id] ?? const [],
              ),
          if (reading != null && online != null)
            ..._reportRecovery(online, reading),
          ..._feedback(),
        ],
      ],
    );
  }

  Widget _guideParagraph(String text) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, textAlign: TextAlign.start),
  );

  Widget _buildRitualPrompt(GuideRitualSnapshot ritual) {
    final online = widget.online;
    final activeId = online?.activeHistoryId;
    final turn = online?.activeTranscript.reversed
        .where((turn) => turn.readingId == activeId)
        .firstOrNull;
    final clarification = online?.activeTranscript.reversed
        .where((turn) => turn.clarificationQuestion != null)
        .firstOrNull
        ?.reply;
    final canContinue = online?.canContinue != false;
    return GuideLanding(
      active: widget.active,
      controller: _question,
      pausedQuestion: ritual.question,
      historyButton: _historyAction(
        context,
        jovianTabToolbarActionMetrics(context).iconSize,
      ),
      backButton: widget.returnFromHistory == null
          ? null
          : BackButton(onPressed: widget.returnFromHistory),
      onNewQuestion: online?.busy == true
          ? null
          : () => _restart(newConversation: true),
      resumeAction: canContinue
          ? TextButton(
              onPressed: _openRitual,
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                overlayColor: Colors.transparent,
                foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: const UiText('继续本次仪式', style: TextStyle(fontSize: 13)),
            )
          : null,
      details: [
        if (clarification != null) _guideParagraph(clarification),
        if (turn != null && turn.attachmentNames.isNotEmpty)
          GuideQuestionBubble(
            '',
            attachmentNames: turn.attachmentNames,
            attachments: _messageFiles[turn.id] ?? const [],
          ),
        if (!canContinue)
          TextButton(onPressed: _restart, child: const UiText('另问一件事')),
      ],
    );
  }

  List<Widget> _reportRecovery(
    OnlineGuideController online,
    OnlineReading reading,
  ) {
    final ritual = reading.snapshot;
    return [
      if (ritual.focus.trim().isNotEmpty &&
          ritual.focus != ritual.question) ...[
        const UiText('确认的关注点'),
        _guideParagraph(ritual.focus),
      ],
      if (online.canContinue && !online.canRetry)
        TextButton(
          onPressed: online.requestReport,
          child: const UiText('获取解读'),
        ),
      if (ritual.chart != null)
        TextButton(
          onPressed: () => _openReport(reading),
          child: const UiText('查看两套盘面'),
        ),
    ];
  }

  Future<void> _retryOnline(OnlineGuideController online) async {
    await online.retry();
    _finishQuestion(online);
  }

  Widget? _permissionAction(OnlineGuideController online) {
    final open = widget.openAiPermissions;
    if (!online.needsAiPermission || open == null || online.busy) return null;
    return OutlinedButton(onPressed: open, child: const UiText('前往 AI 授权'));
  }

  Widget _failedStartCard(OnlineGuideController online, String focus) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          container: true,
          header: true,
          child: const UiText('AI 辅助确认'),
        ),
        ReportBody(focus, chat: true),
        if (online.message case final message?)
          Semantics(liveRegion: true, child: UiText(message)),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ?_permissionAction(online),
            OutlinedButton(
              onPressed: _attachmentSelection != null
                  ? null
                  : () => _retryOnline(online),
              child: const UiText('重试算事'),
            ),
            TextButton(
              onPressed: _attachmentSelection != null
                  ? null
                  : () {
                      online.editFailedStart();
                      setState(() => _pendingQuestion = null);
                      _questionFocus.requestFocus();
                    },
              child: const UiText('修改问题'),
            ),
          ],
        ),
      ],
    );
    return content;
  }

  List<Widget> _feedback() {
    final online = widget.online;
    if (online == null) return const [];
    if (online.failedStartFocus case final focus?
        when _pendingQuestion != null) {
      return [_failedStartCard(online, focus)];
    }
    return [
      if (online.busy)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: online.canStopUnderstanding
              ? Semantics(liveRegion: true, child: const UiText('正在理解你的问题…'))
              : const LinearProgressIndicator(semanticsLabel: '正在处理算事请求'),
        ),
      if (online.message case final message?
          when online.canRetry ||
              online.activeTranscript.lastOrNull?.reply != message)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Semantics(
            liveRegion: true,
            child: _guideParagraph(context.uiLabel(message)),
          ),
        ),
      if (online.canRetry && !online.busy) ...[
        ?_permissionAction(online),
        OutlinedButton(
          onPressed: _attachmentSelection != null
              ? null
              : () => _retryOnline(online),
          child: const UiText('重试'),
        ),
      ],
    ];
  }
}
