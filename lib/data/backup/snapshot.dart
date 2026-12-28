import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/dart.dart';

import 'sealed_box.dart';

/// Every row of the database at one moment, independent of how the phone
/// stores it.
final class Snapshot {
  const Snapshot({
    required this.schema,
    required this.createdAt,
    required this.tables,
  });

  static const _format = 1;
  static const _app = 'spendlight';

  /// Far more than decades of entries. Stops a file made to fill the memory.
  static const _largest = 64 * 1024 * 1024;

  /// The same for rows, because empty ones take far more memory than room.
  static const _mostRows = 500000;

  /// The version of the tables.
  final int schema;
  final DateTime createdAt;
  final Map<String, List<Map<String, Object?>>> tables;

  int _count(String table, [bool Function(Map<String, Object?>)? where]) =>
      (tables[table] ?? const [])
          .where(
            (row) => row['deleted_at'] == null && (where?.call(row) ?? true),
          )
          .length;

  int get months => _count('budget_months');
  int get entries =>
      _count('entries') +
      // Not what is only kept of a bill for the month in which it comes again.
      _count('fixed_items', (row) => row['occurrence'] != 0);

  int get loans => _count('loans');

  /// With how many people there is something in Lent and borrowed.
  int get people => {
    for (final row in tables['debt_moves'] ?? const <Map<String, Object?>>[])
      if (row['deleted_at'] == null) row['person_id'],
  }.length;
  int get occasions => _count('occasions');

  /// How much there is in all, to notice when a lot of it is gone.
  int get size => months + entries + loans + _count('debt_moves') + occasions;

  // Years of entries take long enough to make a page freeze.
  Future<Uint8List> packed() => _apart(this, (it) => it.toBytes());

  static Future<Snapshot> unpacked(Uint8List bytes) =>
      _apart(bytes, Snapshot.fromBytes);

  /// The same for the same content, whenever it was read.
  Future<String> fingerprint() => _apart(this, (it) => it._fingerprint());

  static Future<R> _apart<T, R>(T input, R Function(T input) work) =>
      Isolate.run(() => work(input));

  String _fingerprint() {
    final sink = const DartSha256().newHashSink();
    for (final MapEntry(:key, :value) in tables.entries) {
      for (final row in value) {
        sink.add(utf8.encode(jsonEncode([key, row])));
      }
    }
    sink.close();
    return base64Encode(sink.hashSync().bytes);
  }

  /// Compressed and padded, so that the size says little about the content.
  Uint8List toBytes() {
    final text = StringBuffer()
      ..writeln(
        jsonEncode({
          'app': _app,
          'format': _format,
          'schema': schema,
          'created': createdAt.toUtc().toIso8601String(),
          'counts': {for (final t in tables.entries) t.key: t.value.length},
        }),
      );
    for (final MapEntry(:key, :value) in tables.entries) {
      for (final row in value) {
        text.writeln(jsonEncode([key, row]));
      }
    }
    final packed = gzip.encode(utf8.encode(text.toString()));
    const block = 4096;
    final size = ((packed.length + 4 + block - 1) ~/ block) * block;
    final bytes = Uint8List(size);
    ByteData.sublistView(bytes).setUint32(0, packed.length);
    bytes.setRange(4, 4 + packed.length, packed);
    return bytes;
  }

  /// Throws unless everything that was written is there.
  factory Snapshot.fromBytes(Uint8List bytes) {
    try {
      final length = ByteData.sublistView(bytes).getUint32(0);
      // One at a time, so that no more are made than are counted.
      final lines = LineSplitter.split(
        utf8.decode(_unpack(Uint8List.sublistView(bytes, 4, 4 + length))),
      );
      final header = jsonDecode(lines.first) as Map<String, Object?>;
      if (header['app'] != _app) throw const NotABackupException();
      if ((header['format']! as int) > _format) {
        throw const NewerBackupException();
      }
      final counts = (header['counts']! as Map).cast<String, int>();
      final total = counts.values.fold(0, (sum, count) => sum + count);
      if (total > _mostRows) throw const NotABackupException();
      final tables = {
        for (final name in counts.keys) name: <Map<String, Object?>>[],
      };
      var read = 0;
      for (final line in lines.skip(1)) {
        if (++read > total) throw const NotABackupException();
        final [name, row] = jsonDecode(line) as List;
        tables[name]!.add((row as Map).cast<String, Object?>());
      }
      for (final MapEntry(:key, :value) in counts.entries) {
        if (tables[key]!.length != value) throw const NotABackupException();
      }
      return Snapshot(
        schema: header['schema']! as int,
        createdAt: DateTime.parse(header['created']! as String),
        tables: tables,
      );
    } on NewerBackupException {
      rethrow;
    } on Object {
      throw const NotABackupException();
    }
  }

  static List<int> _unpack(Uint8List packed) {
    final out = BytesBuilder(copy: false);
    // In pieces, so that the limit is noticed before the memory is gone.
    var total = 0;
    final counting = _CountingSink((size) {
      total += size;
      if (total > _largest) throw const NotABackupException();
    }, out);
    final unpacking = gzip.decoder.startChunkedConversion(counting);
    const piece = 16 * 1024;
    for (var i = 0; i < packed.length; i += piece) {
      final end = i + piece < packed.length ? i + piece : packed.length;
      unpacking.add(Uint8List.sublistView(packed, i, end));
    }
    unpacking.close();
    return out.takeBytes();
  }
}

class _CountingSink implements Sink<List<int>> {
  _CountingSink(this.onSize, this.out);

  final void Function(int size) onSize;
  final BytesBuilder out;

  @override
  void add(List<int> data) {
    onSize(data.length);
    out.add(data);
  }

  @override
  void close() {}
}
