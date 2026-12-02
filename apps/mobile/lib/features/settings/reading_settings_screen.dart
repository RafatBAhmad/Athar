import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/shared/arabic.dart';
import '../../l10n/gen/app_localizations.dart';

/// Theme, text size, line spacing and diacritics, with a live preview.
class ReadingSettingsScreen extends ConsumerWidget {
  const ReadingSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final r = ref.watch(readingSettingsProvider);
    final notifier = ref.read(readingSettingsProvider.notifier);
    final preview = l.readingPreview;
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsAppearance)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Text(
              r.showTashkeel ? preview : withoutTashkeel(preview),
              textAlign: TextAlign.center,
              style: AppText.quran(r.fontSize, height: r.spacing.height),
            ),
          ),
          const SizedBox(height: 14),
          Panel(
            title: l.themeLabel,
            child: SegmentedButton<ThemeChoice>(
              segments: [
                ButtonSegment(value: ThemeChoice.system, label: Text(l.themeSystem), icon: const Icon(Icons.brightness_auto_rounded)),
                ButtonSegment(value: ThemeChoice.light, label: Text(l.themeLight), icon: const Icon(Icons.light_mode_rounded)),
                ButtonSegment(value: ThemeChoice.dark, label: Text(l.themeDark), icon: const Icon(Icons.dark_mode_rounded)),
              ],
              selected: {r.theme},
              showSelectedIcon: false,
              onSelectionChanged: (s) => notifier.update(r.copyWith(theme: s.single)),
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            title: l.fontSize,
            trailing: Text('${r.fontSize.round()}', style: AppText.muted(13)),
            child: Slider(
              value: r.fontSize,
              min: ReadingSettings.minSize,
              max: ReadingSettings.maxSize,
              divisions: (ReadingSettings.maxSize - ReadingSettings.minSize).round() ~/ 2,
              label: '${r.fontSize.round()}',
              onChanged: (v) => notifier.update(r.copyWith(fontSize: v)),
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            title: l.lineSpacing,
            child: SegmentedButton<LineSpacing>(
              segments: [
                ButtonSegment(value: LineSpacing.compact, label: Text(l.spacingCompact)),
                ButtonSegment(value: LineSpacing.medium, label: Text(l.spacingMedium)),
                ButtonSegment(value: LineSpacing.relaxed, label: Text(l.spacingRelaxed)),
              ],
              selected: {r.spacing},
              showSelectedIcon: false,
              onSelectionChanged: (s) => notifier.update(r.copyWith(spacing: s.single)),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.panel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: AppColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              value: r.showTashkeel,
              title: Text(l.showTashkeel, style: AppText.display(15)),
              subtitle: Text(l.showTashkeelHint, style: AppText.muted(12.5)),
              onChanged: (v) => notifier.update(r.copyWith(showTashkeel: v)),
            ),
          ),
        ],
      ),
    );
  }
}
