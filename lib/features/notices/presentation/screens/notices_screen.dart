import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/measure_size.dart';
import '../../domain/entities/notice.dart';
import '../providers/notice_filter.dart';
import '../providers/notices_controller.dart';
import '../widgets/notice_card.dart';
import '../widgets/notices_header.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/state_views.dart';

/// The single screen of the app. [initialOpenId] comes from the deep link
/// `/notices/:id` and opens that notice once the list has loaded.
class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key, this.initialOpenId});

  final String? initialOpenId;

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final _search = TextEditingController();
  final _cardKeys = <String, GlobalKey>{};
  double _headerHeight = 0;
  Timer? _ticker;
  bool _deepLinkHandled = false;

  @override
  void initState() {
    super.initState();
    // Keep "x min ago" labels fresh while the screen is open.
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    _search.text = ref.read(noticeFilterControllerProvider).query;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _search.dispose();
    super.dispose();
  }

  NoticesController get _controller =>
      ref.read(noticesControllerProvider.notifier);

  // ---------------------------------------------------------------- actions

  Future<void> _onCardTap(Notice notice) async {
    final expanded = ref.read(expandedNoticeProvider);
    ref.read(expandedNoticeProvider.notifier).toggle(notice.id);
    if (expanded == notice.id) return; // collapsing

    ref.read(noticeFilterControllerProvider.notifier).keepVisible(notice.id);
    _scrollIntoView(notice.id);
    if (!notice.isRead) await _markRead(notice.id);
  }

  Future<void> _markRead(String id) async {
    final result = await _controller.markRead(id);
    if (result == ActionResult.failed && mounted) {
      _showRetry('snack.markReadFailed'.tr(), () => _markRead(id));
    }
  }

  Future<void> _markUnread(String id) async {
    final result = await _controller.markUnread(id);
    if (result == ActionResult.failed && mounted) {
      _showRetry('snack.markUnreadFailed'.tr(), () => _markUnread(id));
    }
  }

  Future<void> _toggleRead(Notice notice) =>
      notice.isRead ? _markUnread(notice.id) : _markRead(notice.id);

  /// Swipe (bonus): flip read state and offer Undo.
  Future<void> _onSwipe(Notice notice) async {
    unawaited(HapticFeedback.lightImpact());
    final wasRead = notice.isRead;
    final result = wasRead
        ? await _controller.markUnread(notice.id)
        : await _controller.markRead(notice.id);
    if (!mounted) return;
    switch (result) {
      case ActionResult.done:
        _snack(
          (wasRead ? 'snack.markedUnread' : 'snack.markedRead').tr(),
          actionLabel: 'snack.undo'.tr(),
          onAction: () =>
              wasRead ? _markRead(notice.id) : _markUnread(notice.id),
        );
      case ActionResult.failed:
        _showRetry(
          (wasRead ? 'snack.markUnreadFailed' : 'snack.markReadFailed').tr(),
          () => _onSwipe(notice.copyWith(isRead: wasRead)),
        );
      case ActionResult.skipped:
        break;
    }
  }

  Future<void> _markAllRead() async {
    unawaited(HapticFeedback.mediumImpact());
    final result = await _controller.markAllRead();
    if (!mounted) return;
    if (result == ActionResult.failed) {
      _showRetry('snack.markAllFailed'.tr(), _markAllRead);
    } else if (result == ActionResult.done) {
      _snack('snack.allMarked'.tr());
    }
  }

  Future<void> _onRefresh() async {
    final ok = await _controller.refresh();
    if (!ok && mounted && ref.read(noticesControllerProvider).hasValue) {
      _showRetry('snack.refreshFailed'.tr(), _onRefresh);
    }
  }

  Future<void> _openLink(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      opened = false;
    }
    if (!opened && mounted) _snack('snack.linkFailed'.tr());
  }

  void _clearFilters() {
    _search.clear();
    ref.read(noticeFilterControllerProvider.notifier).clear();
  }

  void _scrollIntoView(String id) {
    final duration = context.space.medium;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Wait for the expand animation so the whole card fits.
      Future<void>.delayed(duration, () {
        final ctx = _cardKeys[id]?.currentContext;
        if (ctx == null || !ctx.mounted) return;
        Scrollable.ensureVisible(
          ctx,
          duration: duration,
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    });
  }

  void _handleDeepLink(NoticesState data) {
    final id = widget.initialOpenId;
    if (_deepLinkHandled || id == null) return;
    _deepLinkHandled = true;
    final match = data.notices.where((n) => n.id == id);
    if (match.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _onCardTap(match.first),
    );
  }

  // ------------------------------------------------------------- snackbars

  void _showRetry(String message, VoidCallback onRetry) => _snack(
    message,
    actionLabel: 'snack.retry'.tr().toUpperCase(),
    onAction: onRetry,
    icon: Icons.error_outline_rounded,
  );

  void _snack(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
  }) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: context.colors.snackAction, size: 20),
              SizedBox(width: context.space.sm),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(noticesControllerProvider);
    final filter = ref.watch(noticeFilterControllerProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final lang = context.locale.languageCode;
    final space = context.space;
    // Riverpod keeps the previous value inside loading/error states. Only a
    // settled success counts as "data" here; pull-to-refresh never enters
    // loading/error (it keeps the list and shows a snackbar instead), so a
    // loading or error state always means skeletons or the error view.
    final data = async.isLoading || async.hasError ? null : async.value;

    if (data != null) _handleDeepLink(data);

    final allNotices = data?.notices ?? const <Notice>[];
    final compact = data == null || allNotices.isEmpty;
    final visible = applyNoticeFilter(allNotices, filter);
    final now = data?.nowFrom(ref.read(clockProvider)()) ?? DateTime.now();
    final listTop = _headerHeight + space.md;

    final Widget content;
    if (data != null) {
      if (allNotices.isEmpty) {
        content = _fill(const EmptyNoticesView(), listTop);
      } else if (visible.isEmpty) {
        content = _fill(
          filter.status == StatusFilter.unread &&
                  filter.category == null &&
                  filter.query.trim().isEmpty
              ? CaughtUpView(
                  onShowAll: () => ref
                      .read(noticeFilterControllerProvider.notifier)
                      .setStatus(StatusFilter.all),
                )
              : NoResultsView(onClear: _clearFilters),
          listTop,
        );
      } else {
        content = SliverPadding(
          padding: EdgeInsets.fromLTRB(
            space.lg,
            listTop,
            space.lg,
            space.xxxl + space.xxl,
          ),
          sliver: SliverList.separated(
            itemCount: visible.length,
            separatorBuilder: (_, _) => SizedBox(height: space.md),
            itemBuilder: (context, i) {
              final n = visible[i];
              final key = _cardKeys.putIfAbsent(n.id, GlobalKey.new);
              return KeyedSubtree(
                key: key,
                child: _SwipeToToggle(
                  notice: n,
                  onSwipe: () => _onSwipe(n),
                  child: NoticeCard(
                    key: ValueKey('notice-${n.id}'),
                    notice: n,
                    lang: lang,
                    now: now,
                    expanded: expandedId == n.id,
                    pending: data.pendingIds.contains(n.id),
                    onTap: () => _onCardTap(n),
                    onToggleRead: () => _toggleRead(n),
                    onOpenLink: _openLink,
                  ),
                ),
              );
            },
          ),
        );
      }
    } else if (async.isLoading) {
      content = SliverPadding(
        padding: EdgeInsets.fromLTRB(space.lg, listTop, space.lg, space.lg),
        sliver: const SliverToBoxAdapter(child: NoticeListSkeleton()),
      );
    } else {
      content = _fill(NoticesErrorView(onRetry: _controller.retry), listTop);
    }

    return Scaffold(
      body: AmbientBackground(
        child: Stack(
          children: [
            Positioned.fill(
              child: RefreshIndicator(
                key: const ValueKey('refresh-indicator'),
                edgeOffset: _headerHeight,
                onRefresh: _onRefresh,
                child: CustomScrollView(
                  key: const ValueKey('notice-list'),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [content],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MeasureSize(
                onChange: (size) {
                  if (mounted && size.height != _headerHeight) {
                    setState(() => _headerHeight = size.height);
                  }
                },
                child: NoticesHeader(
                  compact: compact,
                  lang: lang,
                  unreadCount: data?.unreadCount ?? 0,
                  totalCount: allNotices.length,
                  markingAll: data?.markingAll ?? false,
                  filter: filter,
                  categories: availableCategories(allNotices),
                  searchController: _search,
                  onMarkAllRead: _markAllRead,
                  onStatus: ref
                      .read(noticeFilterControllerProvider.notifier)
                      .setStatus,
                  onCategory: ref
                      .read(noticeFilterControllerProvider.notifier)
                      .toggleCategory,
                  onQuery: ref
                      .read(noticeFilterControllerProvider.notifier)
                      .setQuery,
                  onOpenSettings: () => showSettingsSheet(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fill(Widget child, double top) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: EdgeInsets.only(top: top),
      child: child,
    ),
  );
}

/// Bonus: swipe either way to flip read/unread. The card springs back into
/// place (it is never removed), and the screen shows an Undo snackbar.
class _SwipeToToggle extends StatelessWidget {
  const _SwipeToToggle({
    required this.notice,
    required this.onSwipe,
    required this.child,
  });

  final Notice notice;
  final VoidCallback onSwipe;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final toRead = !notice.isRead;
    final color = toRead ? colors.swipeRead : colors.swipeUnread;
    final label = (toRead ? 'swipe.read' : 'swipe.unread').tr();
    final icon = toRead
        ? Icons.done_all_rounded
        : Icons.mark_email_unread_rounded;

    Widget bg(AlignmentGeometry align) => Container(
      alignment: align,
      padding: EdgeInsets.symmetric(horizontal: space.xl),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(space.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.scheme.onPrimary),
          SizedBox(width: space.sm),
          Text(
            label,
            style: context.text.labelLarge?.copyWith(
              color: context.scheme.onPrimary,
            ),
          ),
        ],
      ),
    );

    return Dismissible(
      key: ValueKey('swipe-${notice.id}'),
      background: bg(AlignmentDirectional.centerStart),
      secondaryBackground: bg(AlignmentDirectional.centerEnd),
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.3,
      },
      confirmDismiss: (_) async {
        onSwipe();
        return false; // keep the card; only its read state changes
      },
      child: child,
    );
  }
}
