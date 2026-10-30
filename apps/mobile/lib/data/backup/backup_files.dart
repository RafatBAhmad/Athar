import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Where backup files go and come from. Tests replace it.
abstract class BackupFiles {
  /// Hands the file to the system share sheet, so the user keeps it where
  /// they like: Drive, iCloud, Files, a message to themselves.
  Future<void> save(String name, String contents);

  /// Lets the user choose a backup file. Null when they cancel.
  Future<String?> pick();
}

class PlatformBackupFiles implements BackupFiles {
  @override
  Future<void> save(String name, String contents) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsString(contents, flush: true);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      subject: name,
    ));
  }

  @override
  Future<String?> pick() async {
    final f = await FilePicker.pickFile();
    if (f == null) return null;
    return utf8.decode(await f.readAsBytes());
  }
}
