import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens a page in the browser. False when the phone has none.
final webPageProvider = Provider<Future<bool> Function(String url)>(
  (ref) => (url) async {
    try {
      return await const MethodChannel('spendlight/device')
              .invokeMethod<bool>('openPage', url) ??
          false;
    } on Object {
      return false;
    }
  },
);
