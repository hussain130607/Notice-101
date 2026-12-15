import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/localized_digits.dart';
import '../../../../core/widgets/glass.dart';
import '../../domain/entities/notice.dart';
import '../providers/notice_filter.dart';
import 'notice_formatting.dart';

/// Frosted header pinned over the list: title + unread badge + "Mark all read",
/// a reading-progress line, search, and the filter chips.
///
/// In [compact] mode (loading / empty / error) it shows only the title and the
/// settings button, as in the wireframes.
class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    super.key,
    required this.compact,
    required this.lang,
    required this.unreadCount,
    required this.totalCount,
    required this.markingAll,
    required this.filter,
    required this.categories,
    required this.searchController,
    required this.onMarkAllRead,
    required this.onStatus,
    required this.onCategory,
    required this.onQuery,
    required this.onOpenSettings,
  });

  final bool compact;
  final String lang;
  final int unreadCount;
  final int totalCount;
  final bool markingAll;
  final NoticeFilter filter;
  final List<NoticeCategory> categories;
  final TextEditingController searchController;
  final VoidCallback onMarkAllRead;
  final ValueChanged<StatusFilter> onStatus;
  final ValueChanged<NoticeCategory> onCategory;
  final ValueChanged<String> onQuery;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final canMarkAll = unreadCount > 0 && !markingAll;

    return GlassSurface(
      blur: true,
      strong: true,
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(space.radiusLg + space.xs),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(space.lg, space.sm, space.lg, space.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                'notices.title'.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.headlineSmall,
                              ),
                            ),
                          ),
                          if (!compact) ...[
                            SizedBox(width: space.sm),
                            UnreadBadge(count: unreadCount, lang: lang),
                          ],
                        ],
                      ),
                    ),
                    // Natural width, but never more than half the row: on a
                    // tiny phone with large text it scales down, not off-screen.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth / 2,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: compact
                            ? _SettingsButton(onPressed: onOpenSettings)
                            : markingAll
                            ? Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: space.lg,
                                ),
                                child: const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : TextButton(
                                key: const ValueKey('mark-all-read'),
                                onPressed: canMarkAll ? onMarkAllRead : null,
                                child: Text('notices.markAllRead'.tr()),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact) ...[
                SizedBox(height: space.xs),
                _ReadingProgress(
                  read: totalCount - unreadCount,
                  total: totalCount,
                  lang: lang,
                ),
                SizedBox(height: space.md),
                Row(
                  children: [
                    Expanded(
                      child: _SearchField(
                        controller: searchController,
                        onChanged: onQuery,
                      ),
                    ),
                    SizedBox(width: space.sm),
                    _SettingsButton(onPressed: onOpenSettings),
                  ],
                ),
                SizedBox(height: space.md),
                Wrap(
                  spacing: space.sm,
                  runSpacing: space.sm,
                  children: [
                    FilterPill(
                      key: const ValueKey('chip-all'),
                      label: 'filters.all'.tr(),
                      selected: filter.status == StatusFilter.all,
                      onTap: () => onStatus(StatusFilter.all),
                    ),
                    FilterPill(
                      key: const ValueKey('chip-unread'),
                      label: 'filters.unread'.tr(),
                      count: unreadCount,
                      lang: lang,
                      selected: filter.status == StatusFilter.unread,
                      onTap: () => onStatus(StatusFilter.unread),
                    ),
                    for (final c in categories)
                      FilterPill(
                        key: ValueKey('chip-${c.name}'),
                        label: c.label,
                        icon: c.icon,
                        selected: filter.category == c,
                        onTap: () => onCategory(c),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated pill with the unread count; counts down the moment a notice opens.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count, required this.lang});

  final int count;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final scheme = context.scheme;
    final visible = count > 0;
    return Semantics(
      label: 'notices.unreadBadgeA11y'.tr(args: [localizeDigits(count, lang)]),
      excludeSemantics: true,
      child: AnimatedScale(
        scale: visible ? 1 : 0,
        duration: space.medium,
        curve: Curves.easeOutBack,
        child: Container(
          key: const ValueKey('unread-badge'),
          constraints: const BoxConstraints(minWidth: 28),
          padding: EdgeInsets.symmetric(
            horizontal: space.sm,
            vertical: space.xxs,
          ),
          decoration: BoxDecoration(
            color: scheme.error,
            borderRadius: BorderRadius.circular(space.radiusPill),
          ),
          child: AnimatedSwitcher(
            duration: space.medium,
            transitionBuilder: (child, a) => SlideTransition(
              position: Tween(
                begin: const Offset(0, -0.6),
                end: Offset.zero,
              ).animate(a),
              child: FadeTransition(opacity: a, child: child),
            ),
            child: Text(
              localizeDigits(count, lang),
              key: ValueKey(count),
              textAlign: TextAlign.center,
              style: context.text.labelLarge?.copyWith(color: scheme.onError),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadingProgress extends StatelessWidget {
  const _ReadingProgress({
    required this.read,
    required this.total,
    required this.lang,
  });

  final int read;
  final int total;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final value = total == 0 ? 0.0 : read / total;
    final label = read == total
        ? 'notices.allRead'.tr()
        : 'notices.progress'.tr(
            namedArgs: {
              'read': localizeDigits(read, lang),
              'total': localizeDigits(total, lang),
            },
          );
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: space.slow,
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(space.radiusPill),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 6,
                backgroundColor: colors.skeleton,
              ),
            ),
          ),
        ),
        SizedBox(width: space.sm),
        Flexible(
          child: Text(
            label,
            key: const ValueKey('reading-progress'),
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: colors.mutedText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(space.radiusPill),
      borderSide: BorderSide(color: colors.glassBorder),
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: const ValueKey('search-field'),
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: context.text.bodyMedium,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: colors.glassFill,
          hintText: 'notices.searchHint'.tr(),
          hintStyle: context.text.bodyMedium?.copyWith(color: colors.mutedText),
          prefixIcon: Icon(Icons.search_rounded, color: colors.mutedText),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'notices.clearSearch'.tr(),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: space.lg,
            vertical: space.md,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: context.scheme.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IconButton(
      key: const ValueKey('settings-button'),
      tooltip: 'notices.settings'.tr(),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: colors.glassFill,
        side: BorderSide(color: colors.glassBorder),
      ),
      icon: Icon(Icons.tune_rounded, color: context.scheme.onSurface),
    );
  }
}

/// Outlined pill like the wireframe chips; filled with the brand colour when
/// selected. Selection also changes weight and adds a check, not colour alone.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.lang = 'en',
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final String lang;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final scheme = context.scheme;
    final colors = context.colors;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: space.fast,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : colors.glassFill,
          borderRadius: BorderRadius.circular(space.radiusPill),
          border: Border.all(
            color: selected
                ? scheme.primary
                : colors.mutedText.withValues(alpha: 0.6),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(space.radiusPill),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: space.lg,
                  vertical: space.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      Icon(Icons.check_rounded, size: 16, color: fg),
                      SizedBox(width: space.xs),
                    ] else if (icon != null) ...[
                      Icon(icon, size: 16, color: colors.mutedText),
                      SizedBox(width: space.xs),
                    ],
                    Text(
                      label,
                      style: context.text.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                    if (count != null && count! > 0) ...[
                      SizedBox(width: space.xs + space.xxs),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: space.xs + space.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? scheme.onPrimary.withValues(alpha: 0.25)
                              : scheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(space.radiusPill),
                        ),
                        child: Text(
                          localizeDigits(count!, lang),
                          style: context.text.labelMedium?.copyWith(
                            color: selected ? scheme.onPrimary : scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
