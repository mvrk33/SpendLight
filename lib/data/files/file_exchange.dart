import 'dart:typed_data';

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
      // The phone may have made a readable copy to open it.
      try {
        await FilePicker.clearTemporaryFiles();
      } on Object {
        // Not every phone keeps one.
      }
    }
  }
}
