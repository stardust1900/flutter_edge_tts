import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// MP3 保存与分享: 移动端保存到文档目录并分享, 桌面端支持另存为。
class FileService {
  Future<String> saveMp3(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}edge-tts-'
      '${DateTime.now().millisecondsSinceEpoch}.mp3',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String?> pickDesktopSavePath() async {
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) {
      return null;
    }
    return FilePicker.platform.saveFile(
      dialogTitle: 'Save Edge TTS MP3',
      fileName: 'edge-tts.mp3',
      type: FileType.custom,
      allowedExtensions: const <String>['mp3'],
    );
  }

  Future<void> saveToPath(Uint8List bytes, String path) async {
    await File(path).writeAsBytes(bytes, flush: true);
  }

  Future<void> shareMp3(String path, String subject) async {
    await SharePlus.instance.share(
      ShareParams(files: <XFile>[XFile(path)], subject: subject),
    );
  }
}
