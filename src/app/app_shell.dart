import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/account.dart';
import '../ui/swipe_back.dart';
import '../ui/tab_destinations.dart';
import '../ui/tab_dock.dart';

export '../ui/tab_destinations.dart' show JovianTab;

class JovianShell extends StatefulWidget {
  const JovianShell({
    super.key,
    required this.initialTab,
    required this.buildPage,
    this.onTabSelected,
    this.showDock = true,
    this.allowPageSwipe = true,
    this.dockTheme,
  });

  final JovianTab initialTab;
  final ValueChanged<JovianTab>? onTabSelected;
  final bool showDock;
  final bool allowPageSwipe;
  final ValueListenable<ThemeData?>? dockTheme;
  final Widget Function(
    BuildContext context,
    JovianTab tab,
    bool active,
    ValueChanged<JovianTab> selectTab,
  )
  buildPage;

  @override
  State<JovianShell> createState() => _JovianShellState();
}

class _JovianShellState extends State<JovianShell> {
  late JovianTab _active = widget.initialTab;
  late final _pages = PageController(
    initialPage: _active.index,
    keepPage: false,
  );
  final _dockCollapse = ValueNotifier(0.0);
  final _bodyPage = ValueNotifier<double?>(null);
  final _dockTarget = ValueNotifier<JovianTab?>(null);
  double _nextCollapse = 0;
  double _scrollDelta = 0;
  int? _dockFrame;
  bool _pageDragged = false;
  JovianTab? _bodySwipeSelection;
  double? _dockPreview;
  bool _dockSettling = false;
  int _dockTransition = 0;

  bool get _canSwipe =>
      widget.showDock &&
      widget.allowPageSwipe &&
      MediaQuery.viewInsetsOf(context).bottom == 0;

  @override
  void didUpdateWidget(covariant JovianShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab &&
        _active != widget.initialTab) {
      if (_bodySwipeSelection != widget.initialTab) _bodySwipeSelection = null;
      _cancelDockSettle();
      _activate(widget.initialTab);
    }
  }

  void _select(JovianTab next, {bool fromBodySwipe = false}) {
    if (next != _active) _bodySwipeSelection = fromBodySwipe ? next : null;
    if (_dockPreview != null) {
      _dockTarget.value = next;
      return;
    }
    final wasSettling = _dockSettling;
    _cancelDockSettle();
    if (wasSettling && next == _active && _pages.hasClients) {
      _pages.jumpToPage(next.index);
    }
    _commitSelection(next);
  }

  void _commitSelection(JovianTab next) {
    if (next == _active) return;
    final onTabSelected = widget.onTabSelected;
    if (onTabSelected != null) {
      onTabSelected(next);
    } else {
      setState(() => _activate(next));
    }
  }

  void _activate(JovianTab next) {
    FocusManager.instance.primaryFocus?.unfocus();
    _scrollDelta = 0;
    _queueDockCollapse(0);
    _active = next;
    _pageDragged = false;
    _bodyPage.value = null;
    if (_pages.hasClients &&
        _dockPreview == null &&
        !_dockSettling &&
        _pages.page != next.index) {
      _pages.jumpToPage(next.index);
    }
  }

  bool _trackPageSwipe(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics is! PageMetrics) return false;
    if (notification is ScrollUpdateNotification) {
      if (notification.dragDetails != null) _cancelDockSettle();
      _pageDragged |= notification.dragDetails != null;
      if (_pageDragged) _bodyPage.value = metrics.page;
    }
    if (notification is ScrollEndNotification && _pageDragged) {
      _pageDragged = false;
      _bodyPage.value = null;
      final page = metrics.page;
      if (_canSwipe && _dockPreview == null && page != null) {
        final index = page.round().clamp(0, JovianTab.values.length - 1);
        _select(JovianTab.values[index], fromBodySwipe: true);
      }
    }
    return false;
  }

  void _previewDockPage(double? page) {
    if (page != null) {
      if (!_pages.hasClients || !_canSwipe || _pageDragged) return;
      _cancelDockSettle();
      _dockPreview = page;
      _pages.jumpTo(page * _pages.position.viewportDimension);
      // Keep the fractional page in place until the dock drag ends.
      _pages.position.hold(() {});
      return;
    }
    if (_dockPreview == null) return;
    _dockPreview = null;
    _dockSettling = true;
    final target = _dockTarget.value ?? _active;
    final transition = ++_dockTransition;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_isCurrentDockSettle(transition)) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _pages.jumpToPage(target.index);
      } else {
        await Future.wait<void>([
          _pages.animateToPage(
            target.index,
            duration: tabDockSnapDuration,
            curve: Curves.easeOutCubic,
          ),
          // The lens still settles when the page is already centered.
          Future<void>.delayed(tabDockSnapDuration),
        ]);
      }
      // Paint the last snap frame before routing or activating a destination.
      if (!_isCurrentDockSettle(transition)) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isCurrentDockSettle(transition)) return;
        if (_pages.page != target.index) _pages.jumpToPage(target.index);
        _commitSelection(target);
        _dockSettling = false;
        _dockTarget.value = null;
      });
      SchedulerBinding.instance.ensureVisualUpdate();
    });
  }

  bool _isCurrentDockSettle(int transition) =>
      mounted && transition == _dockTransition && _pages.hasClients;

  void _cancelDockSettle() {
    if (!_dockSettling) return;
    _dockTransition++;
    _dockSettling = false;
    _dockTarget.value = null;
  }

  bool _trackDockScroll(ScrollUpdateNotification notification) {
    final metrics = notification.metrics;
    final source = notification.context;
    if (notification.depth != 0 ||
        metrics.axis != Axis.vertical ||
        (source != null && Scaffold.maybeOf(source)?.isDrawerOpen == true) ||
        metrics.viewportDimension < MediaQuery.sizeOf(context).height * .35 ||
        metrics.maxScrollExtent - metrics.minScrollExtent < 2)
      return false;
    if (metrics.pixels <= metrics.minScrollExtent + 2) {
      _scrollDelta = 0;
      _queueDockCollapse(0);
    } else if (!metrics.outOfRange) {
      _scrollDelta += notification.scrollDelta ?? 0;
      if (_scrollDelta.abs() >= 2) {
        _queueDockCollapse((_nextCollapse + _scrollDelta / 66).clamp(0.0, 1.0));
        _scrollDelta = 0;
      }
    }
    return false;
  }

  void _queueDockCollapse(double value) {
    if (_nextCollapse == value) return;
    _nextCollapse = value;
    _dockFrame ??= SchedulerBinding.instance.scheduleFrameCallback((_) {
      _dockFrame = null;
      _dockCollapse.value = _nextCollapse;
    });
  }

  @override
  void dispose() {
    if (_dockFrame case final frame?)
      SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
    _pages.dispose();
    _dockCollapse.dispose();
    _bodyPage.dispose();
    _dockTarget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final behavior = ScrollConfiguration.of(context);
    return Scaffold(
      extendBody: !keyboardVisible,
      resizeToAvoidBottomInset: false,
      body: NotificationListener<ScrollNotification>(
        onNotification: _trackPageSwipe,
        child: PageView.builder(
          controller: _pages,
          physics: _canSwipe ? null : const NeverScrollableScrollPhysics(),
          scrollBehavior: behavior.copyWith(
            dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
          ),
          itemCount: JovianTab.values.length,
          itemBuilder: (context, index) {
            final tab = JovianTab.values[index];
            final active = tab == _active;
            return _KeptTab(
              child: TickerMode(
                enabled: active,
                child: ExcludeFocus(
                  excluding: !active,
                  child: ExcludeSemantics(
                    excluding: !active,
                    child: IgnorePointer(
                      ignoring: !active,
                      child: NotificationListener<ScrollUpdateNotification>(
                        onNotification: (event) =>
                            widget.showDock &&
                            active &&
                            _trackDockScroll(event),
                        child: widget.buildPage(context, tab, active, _select),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: keyboardVisible || !widget.showDock
          ? null
          : AnimatedBuilder(
              animation: Listenable.merge([
                _dockCollapse,
                _dockTarget,
                widget.dockTheme,
              ]),
              builder: (context, _) => Theme(
                data: widget.dockTheme?.value ?? Theme.of(context),
                child: JovianTabDock(
                  softBackdrop: _active == JovianTab.divination,
                  collapse: _dockCollapse.value,
                  selected: (_dockTarget.value ?? _active).index,
                  selectionFromBodySwipe:
                      _dockTarget.value == null &&
                      _bodySwipeSelection == _active,
                  bodyPage: _bodyPage,
                  previewPage: _previewDockPage,
                  select: (index) => _select(JovianTab.values[index]),
                  destinations: jovianTabDestinations(context),
                ),
              ),
            ),
    );
  }
}

class _KeptTab extends StatefulWidget {
  const _KeptTab({required this.child});

  final Widget child;

  @override
  State<_KeptTab> createState() => _KeptTabState();
}

class _KeptTabState extends State<_KeptTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class JovianViewport extends StatelessWidget {
  const JovianViewport({
    super.key,
    required this.child,
    this.fullWidth = false,
  });

  final Widget child;
  final bool fullWidth;

  static const _maxContentWidth = 720.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return ColoredBox(
      color: dark
          ? theme.colorScheme.surfaceContainerHighest
          : theme.scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = fullWidth
                ? constraints.maxWidth
                : math.min(_maxContentWidth, constraints.maxWidth);
            final size = Size(width, constraints.maxHeight);
            return Center(
              child: SizedBox.fromSize(
                size: size,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    boxShadow: dark && constraints.maxWidth > width
                        ? const [
                            BoxShadow(color: Color(0x24190f20), blurRadius: 34),
                          ]
                        : null,
                  ),
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(size: size),
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class JovianTabNavigator extends StatefulWidget {
  const JovianTabNavigator({
    super.key,
    required this.active,
    required this.child,
    this.sections = const [],
    this.buildSection,
    this.onSectionPopped,
  });

  final bool active;
  final Widget child;
  final List<AccountDestination> sections;
  final Widget Function(AccountDestination)? buildSection;
  final ValueChanged<AccountDestination>? onSectionPopped;

  @override
  State<JovianTabNavigator> createState() => _JovianTabNavigatorState();
}

class _JovianTabNavigatorState extends State<JovianTabNavigator> {
  final _navigation = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => NavigatorPopHandler<void>(
    enabled: widget.active,
    onPopWithResult: (_) {
      if (widget.active) _navigation.currentState?.maybePop();
    },
    child: NavigatorSwipeBack(
      navigator: _navigation,
      enabled: widget.active,
      child: Navigator(
        key: _navigation,
        pages: [
          MaterialPage<void>(key: const ValueKey('root'), child: widget.child),
          for (final section in widget.sections)
            if (section.section == AccountSection.reports)
              _PersonalReportSheetPage(
                key: ValueKey(section),
                child: widget.buildSection!(section),
              )
            else
              MaterialPage<void>(
                key: ValueKey(section),
                child: widget.buildSection!(section),
              ),
        ],
        onDidRemovePage: (page) {
          if (page.key case ValueKey<AccountDestination>(
            value: final section,
          )) {
            widget.onSectionPopped?.call(section);
          }
        },
      ),
    ),
  );
}

class _PersonalReportSheetPage extends Page<void> {
  const _PersonalReportSheetPage({super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) =>
      personalReportRoute(context, child, settings: this);
}
