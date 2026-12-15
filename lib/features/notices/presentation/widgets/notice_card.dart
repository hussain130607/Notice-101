import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/notice.dart';
import 'notice_formatting.dart';

/// One notice. Collapsed it shows icon, title, time and category; tapping it
/// expands in place to the full text (there is no detail screen).
///
/// Unread is shown without relying on colour: a "New" label with a dot, a
/// bolder title, and full opacity. Read notices fade back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.lang,
    required this.now,
    required this.expanded,
    required this.pending,
    required this.onTap,
    required this.onToggleRead,
    required this.onOpenLink,
  });

  final Notice notice;
  final String lang;
  final DateTime now;
  final bool expanded;
  final bool pending;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final scheme = context.scheme;
    final unread = !notice.isRead;
    final time = formatRelativeTime(notice.publishedAt, now, lang);
    final meta = '$time · ${notice.category.label}';
    final radius = BorderRadius.circular(space.radiusLg);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final semanticsLabel = [
      unread ? 'card.unreadA11y'.tr() : 'card.readA11y'.tr(),
      notice.title(lang),
      meta,
      if (expanded) notice.body(lang),
    ].join('. ');

    return AnimatedOpacity(
      opacity: unread || expanded ? 1 : 0.62,
      duration: reduceMotion ? Duration.zero : space.medium,
      child: PressableLift(
        onTap: onTap,
        borderRadius: radius,
        semanticLabel: semanticsLabel,
        semanticHint: expanded ? 'card.tapToClose'.tr() : 'card.tapToOpen'.tr(),
        child: GlassSurface(
          strong: unread || expanded,
          borderRadius: radius,
          borderColor: unread
              ? colors.unreadAccent.withValues(alpha: 0.35)
              : null,
          padding: EdgeInsets.all(space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _CategoryTile(category: notice.category, dimmed: !unread),
                    SizedBox(width: space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notice.title(lang),
                            key: ValueKey('title-${notice.id}'),
                            maxLines: expanded ? null : 2,
                            overflow: expanded ? null : TextOverflow.ellipsis,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: space.xxs),
                          Text(
                            meta,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(
                              color: colors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: space.sm),
                    AnimatedSwitcher(
                      duration: reduceMotion ? Duration.zero : space.medium,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(scale: a, child: child),
                      ),
                      child: unread
                          ? const _NewTag(key: ValueKey('new'))
                          : const SizedBox(key: ValueKey('none'), width: 0),
                    ),
                  ],
                ),
              ),
              _MaybeAnimatedSize(
                animate: !reduceMotion,
                duration: space.medium,
                child: expanded
                    ? _ExpandedBody(
                        notice: notice,
                        lang: lang,
                        pending: pending,
                        onToggleRead: onToggleRead,
                        onOpenLink: onOpenLink,
                      )
                    : const SizedBox(width: double.infinity),
              ),
              if (pending && !expanded)
                Padding(
                  padding: EdgeInsets.only(top: space.sm),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(space.radiusPill),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({
    required this.notice,
    required this.lang,
    required this.pending,
    required this.onToggleRead,
    required this.onOpenLink,
  });

  final Notice notice;
  final String lang;
  final bool pending;
  final VoidCallback onToggleRead;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(top: space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: colors.glassBorder),
          SizedBox(height: space.md),
          Text(
            notice.body(lang),
            key: ValueKey('body-${notice.id}'),
            style: context.text.bodyMedium?.copyWith(fontSize: 15),
          ),
          if (notice.link != null) ...[
            SizedBox(height: space.md),
            AttachmentChip(uri: notice.link!, onOpen: onOpenLink),
          ],
          SizedBox(height: space.sm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: ValueKey('toggle-read-${notice.id}'),
              onPressed: pending ? null : onToggleRead,
              icon: Icon(
                notice.isRead
                    ? Icons.mark_email_unread_outlined
                    : Icons.done_all_rounded,
                size: 18,
              ),
              label: Text(
                notice.isRead ? 'card.markUnread'.tr() : 'card.markRead'.tr(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.dimmed});

  final NoticeCategory category;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    return Container(
      width: space.iconTile,
      height: space.iconTile,
      decoration: BoxDecoration(
        color: colors.iconTileBg,
        borderRadius: BorderRadius.circular(space.radiusMd),
      ),
      child: Icon(
        category.icon,
        color: dimmed ? colors.mutedText : context.scheme.primary,
        size: 24,
      ),
    );
  }
}

/// "● New" — text plus a shape, so it works for colour-blind readers too.
class _NewTag extends StatelessWidget {
  const _NewTag({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final accent = context.colors.unreadAccent;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
        ),
        SizedBox(width: space.xs),
        Text(
          'notices.new'.tr(),
          style: context.text.labelLarge?.copyWith(
            color: accent,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// Bonus: shown when a notice carries a link.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({super.key, required this.uri, required this.onOpen});

  final Uri uri;
  final ValueChanged<Uri> onOpen;

  String get _label {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty);
    return segments.isEmpty ? uri.host : segments.last;
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final scheme = context.scheme;
    return Semantics(
      link: true,
      label: '${'card.attachment'.tr()}: $_label',
      child: Material(
        color: scheme.primaryContainer,
        shape: const StadiumBorder(),
        child: InkWell(
          key: const ValueKey('attachment-chip'),
          customBorder: const StadiumBorder(),
          onTap: () => onOpen(uri),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.md,
              vertical: space.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.attach_file_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                SizedBox(width: space.xs),
                Flexible(
                  child: Text(
                    _label,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                SizedBox(width: space.xs),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: scheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// AnimatedSize, or a plain child when the user asked for reduced motion
/// (AnimatedSize asserts with a zero duration).
class _MaybeAnimatedSize extends StatelessWidget {
  const _MaybeAnimatedSize({
    required this.animate,
    required this.duration,
    required this.child,
  });

  final bool animate;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => animate
      ? AnimatedSize(
          duration: duration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: child,
        )
      : child;
}
