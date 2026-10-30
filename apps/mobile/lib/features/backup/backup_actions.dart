import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/backup/backup.dart';
import '../../data/backup/backup_files.dart';
import '../../l10n/gen/app_localizations.dart';

final backupFilesProvider = Provider<BackupFiles>((ref) => PlatformBackupFiles());

final backupServiceProvider = Provider((ref) => BackupService(
      events: ref.watch(eventStoreProvider),
      awrad: ref.watch(awradRepositoryProvider),
      settings: ref.watch(settingsRepositoryProvider),
    ));

/// Saves a backup through the share sheet and remembers when.
Future<void> saveBackup(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final now = ref.read(clockProvider)();
  try {
    final backup = await ref.read(backupServiceProvider).create(now);
    await ref.read(backupFilesProvider).save(BackupService.fileName(now), backup.encode());
    await ref.read(settingsRepositoryProvider).setLastBackup(now);
    ref.invalidate(settingsRepositoryProvider);
    messenger.showSnackBar(SnackBar(content: Text(l.backupSaved)));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.backupFailed)));
  }
}

/// Picks a backup file, shows what it holds, and restores it once the user
/// confirms. Returns true when something was restored.
Future<bool> restoreBackup(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final raw = await ref.read(backupFilesProvider).pick();
  if (raw == null || !context.mounted) return false;

  final Backup backup;
  try {
    backup = Backup.decode(raw);
  } on BackupFormatException {
    messenger.showSnackBar(SnackBar(content: Text(l.backupInvalid)));
    return false;
  }

  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.restoreConfirmTitle),
      content: Text(
        l.restoreConfirmBody(
          MaterialLocalizations.of(c).formatMediumDate(backup.createdAt.toLocal()),
          backup.events.length,
        ),
        style: AppText.body(14),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.restore)),
      ],
    ),
  );
  if (ok != true) return false;

  final result = await ref.read(backupServiceProvider).restore(backup);
  // Settings live outside the database; reload everything read from them.
  ref
    ..invalidate(settingsRepositoryProvider)
    ..invalidate(prayerSettingsProvider)
    ..invalidate(memorizationSettingsProvider);
  messenger.showSnackBar(SnackBar(content: Text(l.restoreDone(result.newEvents))));
  return true;
}
