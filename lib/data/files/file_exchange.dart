import 'dart:typed_data';

import 'package:android_file_picker/android_file_picker.dart';
import 'package:file_picker/file_picker.dart';

/// The file is larger than anything this app makes.
final class FileTooLargeException implements Exception {
  const FileTooLargeException();
}

/// Lets the user choose where to save a file, or which one to open. The app
/// itself needs no permission to look at files.
abstract interface class FileExchange {
  /// False when the user went back without saving.
  Future<bool> save(String name, Uint8List bytes, String mimeType);

  /// Null when the user went back without choosing.
  Future<({String name, Uint8List bytes})?> pick();

  /// Removes readable copies that the phone made to open a file, also when the
  /// app was closed before it could read them.
  Future<void> clean();
}

class PlatformFileExchange implements FileExchange {
  const PlatformFileExchange();

  static const _largest = 32 * 1024 * 1024;

  @override
  Future<bool> save(String name, Uint8List bytes, String mimeType) async =>
      await FilePicker.saveFile(
        fileName: name,
        bytes: bytes,
        mimeType: mimeType,
      ) !=
      null;

  @override
  Future<({String name, Uint8List bytes})?> pick() async {
    try {
      final file = await FilePicker.pickFile();
      if (file == null) return null;
      if ((await file.length() ?? 0) > _largest) {
        throw const FileTooLargeException();
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > _largest) throw const FileTooLargeException();
      return (name: file.name, bytes: bytes);
    } finally {
      await _clear();
    }
  }

  @override
  Future<void> clean() async {
    try {
      final platform = FilePickerPlatform.instance;
      // Waits for a copy that is still being made, which can take for ever when
      // another file was picked meanwhile.
      if (platform is FilePickerAndroid) {
        await platform.retrieveLostData().timeout(const Duration(seconds: 5));
      }
    } on Object {
      // There was nothing, or it is still at it.
    }
    await _clear();
  }

  static Future<void> _clear() async {
    try {
      await FilePicker.clearTemporaryFiles();
    } on Object {
      // Not every phone keeps one.
    }
  }
}
