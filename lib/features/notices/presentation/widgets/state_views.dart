import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/shimmer.dart';

/// Five skeleton rows, shaped like the real cards (wireframe: Loading).
class NoticeListSkeleton extends StatelessWidget {
  const NoticeListSkeleton({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    return Semantics(
      label: 'notices.title'.tr(),
      liveRegion: true,
      child: Shimmer(
        child: Column(
          key: const ValueKey('skeleton'),
          children: [
            for (var i = 0; i < count; i++)
              Padding(
                padding: EdgeInsets.only(bottom: space.md),
                child: Row(
                  children: [
                    SkeletonBox(
                      width: space.iconTile + space.md,
                      height: space.iconTile + space.md,
                      radius: space.radiusLg,
                    ),
                    SizedBox(width: space.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SkeletonBox(height: 16),
                          SizedBox(height: space.sm),
                          const FractionallySizedBox(
                            widthFactor: 0.55,
                            child: SkeletonBox(height: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shared layout for the empty, caught-up and error views.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.circleColor,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  final IconData icon;
  final Color iconColor;
  final Color circleColor;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: space.xxl,
            vertical: space.xxxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1),
                duration: space.slow,
                curve: Curves.easeOutBack,
                builder: (context, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 116,
                  height: 116,
                  decoration: BoxDecoration(
                    color: circleColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 52, color: iconColor),
                ),
              ),
              SizedBox(height: space.xl),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: space.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.mutedText,
                ),
              ),
              if (actionLabel != null) ...[
                SizedBox(height: space.xl),
                FilledButton(
                  key: actionKey,
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyNoticesView extends StatelessWidget {
  const EmptyNoticesView({super.key});

  @override
  Widget build(BuildContext context) => StateMessage(
    key: const ValueKey('empty-view'),
    icon: Icons.campaign_rounded,
    iconColor: context.scheme.primary,
    circleColor: context.colors.iconTileBg,
    title: 'empty.title'.tr(),
    message: 'empty.message'.tr(),
  );
}

class CaughtUpView extends StatelessWidget {
  const CaughtUpView({super.key, required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) => StateMessage(
    key: const ValueKey('caught-up-view'),
    icon: Icons.task_alt_rounded,
    iconColor: context.scheme.primary,
    circleColor: context.colors.iconTileBg,
    title: 'caughtUp.title'.tr(),
    message: 'caughtUp.message'.tr(),
    actionLabel: 'caughtUp.showAll'.tr(),
    onAction: onShowAll,
    actionKey: const ValueKey('show-all-button'),
  );
}

class NoResultsView extends StatelessWidget {
  const NoResultsView({super.key, required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => StateMessage(
    key: const ValueKey('no-results-view'),
    icon: Icons.search_off_rounded,
    iconColor: context.colors.mutedText,
    circleColor: context.colors.iconTileBg,
    title: 'noResults.title'.tr(),
    message: 'noResults.message'.tr(),
    actionLabel: 'noResults.clear'.tr(),
    onAction: onClear,
    actionKey: const ValueKey('clear-filters-button'),
  );
}

class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    key: const ValueKey('error-view'),
    icon: Icons.warning_amber_rounded,
    iconColor: context.colors.mutedText,
    circleColor: context.colors.dangerSoft,
    title: 'error.title'.tr(),
    message: 'error.message'.tr(),
    actionLabel: 'error.retry'.tr(),
    onAction: onRetry,
    actionKey: const ValueKey('retry-button'),
  );
}

/// Small helper so the bottom sheet and header share one glass style.
class GlassSheet extends StatelessWidget {
  const GlassSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final radius = BorderRadius.vertical(
      top: Radius.circular(space.radiusLg + space.sm),
    );
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: space.blur, sigmaY: space.blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.sheetFill,
            borderRadius: radius,
            border: Border.all(color: context.colors.glassBorder),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(top: false, child: child),
          ),
        ),
      ),
    );
  }
}
