import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/account.dart';
import '../ui/interface_language.dart';
import '../ui/tab_dock.dart';
import '../ui/tab_glyph.dart';

enum JovianTab {
  destiny('命理', 'Chart', TabGlyphShape.chart, '/'),
  synastry('合盘', 'Match', TabGlyphShape.match, '/synastry'),
  divination('算事', 'Reading', TabGlyphShape.oracle, '/divination'),
  messages('消息', 'Messages', TabGlyphShape.message, '/messages'),
  account('个人中心', 'Profile', TabGlyphShape.profile, '/account');

  const JovianTab(this.label, this.englishCaption, this.glyph, this.path);

  final String label;
  final String englishCaption;
  final TabGlyphShape glyph;
  final String path;
}

class JovianShell extends StatefulWidget {
  const JovianShell({
    super.key,
    required this.initialTab,
    required this.buildPage,
    this.onTabSelected,
    this.showDock = true,
    this.allowPageSwipe = true,
  });

  final JovianTab initialTab;
  final ValueChanged<JovianTab>? onTabSelected;
  final bool showDock;
  final bool allowPageSwipe;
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
  double _nextCollapse = 0;
  double _scrollDelta = 0;
  int? _dockFrame;
  bool _pageDragged = false;
  double? _dockPreview;
  bool _dockSettling = false;

  bool get _canSwipe =>
      widget.showDock &&
      widget.allowPageSwipe &&
      MediaQuery.viewInsetsOf(context).bottom == 0;

  @override
  void didUpdateWidget(covariant JovianShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab &&
        _active != widget.initialTab) {
      _activate(widget.initialTab);
    }
  }

  void _select(JovianTab next) {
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
    if (_pages.hasClients && _dockPreview == null && !_dockSettling) {
      _pages.jumpToPage(next.index);
    }
  }

  bool _trackPageSwipe(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics is! PageMetrics) return false;
    if (notification is ScrollUpdateNotification) {
      _pageDragged |= notification.dragDetails != null;
      if (_pageDragged) _bodyPage.value = metrics.page;
    }
    if (notification is ScrollEndNotification && _pageDragged) {
      _pageDragged = false;
      _bodyPage.value = null;
      final page = metrics.page;
      if (_canSwipe && _dockPreview == null && page != null) {
        final index = page.round().clamp(0, JovianTab.values.length - 1);
        _select(JovianTab.values[index]);
      }
    }
    return false;
  }

  void _previewDockPage(double? page) {
    if (page != null) {
      if (!_pages.hasClients || !_canSwipe || _pageDragged) return;
      _dockPreview = page;
      _pages.jumpTo(page * _pages.position.viewportDimension);
      // Keep the fractional page in place until the dock drag ends.
      _pages.position.hold(() {});
      return;
    }
    if (_dockPreview == null) return;
    _dockPreview = null;
    _dockSettling = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _dockSettling = false;
      if (_dockPreview != null || _pageDragged || !_pages.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _pages.jumpToPage(_active.index);
      } else {
        unawaited(
          _pages.animateToPage(
            _active.index,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          ),
        );
      }
    });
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
          : ValueListenableBuilder(
              valueListenable: _dockCollapse,
              builder: (context, collapse, _) => JovianTabDock(
                collapse: collapse,
                selected: _active.index,
                bodyPage: _bodyPage,
                previewPage: _previewDockPage,
                select: (index) => _select(JovianTab.values[index]),
                destinations: [
                  for (final tab in JovianTab.values)
                    NavigationDestination(
                      key: ValueKey(tab),
                      label: context.uiLanguage == InterfaceLanguage.english
                          ? tab.englishCaption
                          : tab.label,
                      tooltip: context.uiLabel(tab.label),
                      icon: TabGlyph(tab.glyph),
                      selectedIcon: TabGlyph(tab.glyph, selected: true),
                    ),
                ],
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
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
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
                    boxShadow: constraints.maxWidth > width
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
    onPopWithResult: (_) => _navigation.currentState?.maybePop(),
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
        if (page.key case ValueKey<AccountDestination>(value: final section)) {
          widget.onSectionPopped?.call(section);
        }
      },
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
