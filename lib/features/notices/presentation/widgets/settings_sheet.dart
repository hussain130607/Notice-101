import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/debug_settings.dart';
import '../../../../core/settings/theme_mode_controller.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/localized_digits.dart';
import '../providers/notices_controller.dart';
import 'state_views.dart';

Future<void> showSettingsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SettingsSheet(),
    );

/// Language, theme and the brief's "small debug switch" (Demo controls).
class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  static const _latencies = [
    Duration(milliseconds: 500),
    Duration(seconds: 2),
    Duration(seconds: 5),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;
    final themeMode = ref.watch(themeModeControllerProvider);
    final debug = ref.watch(debugSettingsControllerProvider);
    final debugCtrl = ref.read(debugSettingsControllerProvider.notifier);
    final lang = context.locale.languageCode;

    return GlassSheet(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          key: const ValueKey('settings-sheet'),
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(space.xl, space.md, space.xl, space.xl),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colors.mutedText.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(space.radiusPill),
                ),
              ),
            ),
            SizedBox(height: space.lg),
            Text(
              'settings.title'.tr(),
              style: context.text.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: space.lg),
            _Label('settings.language'.tr()),
            SegmentedButton<String>(
              key: const ValueKey('language-toggle'),
              segments: [
                ButtonSegment(value: 'en', label: Text('settings.langEn'.tr())),
                ButtonSegment(value: 'bn', label: Text('settings.langBn'.tr())),
              ],
              selected: {lang},
              onSelectionChanged: (v) => context.setLocale(Locale(v.first)),
            ),
            SizedBox(height: space.lg),
            _Label('settings.theme'.tr()),
            SegmentedButton<ThemeMode>(
              key: const ValueKey('theme-toggle'),
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_rounded),
                  label: Text('settings.themeSystem'.tr()),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_rounded),
                  label: Text('settings.themeLight'.tr()),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_rounded),
                  label: Text('settings.themeDark'.tr()),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (v) =>
                  ref.read(themeModeControllerProvider.notifier).set(v.first),
            ),
            SizedBox(height: space.xl),
            Divider(color: context.colors.glassBorder),
            SizedBox(height: space.sm),
            Row(
              children: [
                Icon(Icons.science_outlined, color: context.scheme.primary),
                SizedBox(width: space.sm),
                Expanded(
                  child: Text(
                    'debug.title'.tr(),
                    style: context.text.titleMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: space.xs),
            Text(
              'debug.subtitle'.tr(),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.mutedText,
              ),
            ),
            _DebugSwitch(
              keyName: 'debug-fail-load',
              label: 'debug.failNextLoad'.tr(),
              value: debug.failNextLoad,
              onChanged: debugCtrl.setFailNextLoad,
            ),
            _DebugSwitch(
              keyName: 'debug-fail-save',
              label: 'debug.failNextSave'.tr(),
              value: debug.failNextSave,
              onChanged: debugCtrl.setFailNextSave,
            ),
            _DebugSwitch(
              keyName: 'debug-empty',
              label: 'debug.empty'.tr(),
              value: debug.emptyResponse,
              onChanged: debugCtrl.setEmptyResponse,
            ),
            _DebugSwitch(
              keyName: 'debug-offline',
              label: 'debug.offline'.tr(),
              value: debug.simulateOffline,
              onChanged: debugCtrl.setSimulateOffline,
            ),
            _DebugSwitch(
              keyName: 'debug-real-network',
              label: 'debug.realNetwork'.tr(),
              value: debug.checkRealConnection,
              onChanged: debugCtrl.setCheckRealConnection,
            ),
            SizedBox(height: space.sm),
            _Label('debug.latency'.tr()),
            SegmentedButton<Duration>(
              key: const ValueKey('latency-toggle'),
              segments: [
                for (final d in _latencies)
                  ButtonSegment(
                    value: d,
                    label: Text(
                      'debug.seconds'.tr(
                        args: [
                          localizeDigits(
                            d.inMilliseconds % 1000 == 0
                                ? '${d.inSeconds}'
                                : (d.inMilliseconds / 1000).toStringAsFixed(1),
                            lang,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              selected: {debug.latency},
              onSelectionChanged: (v) => debugCtrl.setLatency(v.first),
            ),
            SizedBox(height: space.lg),
            OutlinedButton.icon(
              key: const ValueKey('debug-reset'),
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text('debug.reset'.tr()),
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(context).pop();
                ref.read(noticesControllerProvider.notifier).resetDemoData();
                messenger.showSnackBar(
                  SnackBar(content: Text('debug.resetDone'.tr())),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: context.space.sm),
    child: Text(
      text,
      style: context.text.labelLarge?.copyWith(color: context.colors.mutedText),
    ),
  );
}

class _DebugSwitch extends StatelessWidget {
  const _DebugSwitch({
    required this.keyName,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String keyName;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    key: ValueKey(keyName),
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: context.text.bodyMedium),
    value: value,
    onChanged: onChanged,
  );
}
