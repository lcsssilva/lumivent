import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// A picked file held in memory. Only the parts the app reads are provided.
final class MemoryPlatformFile extends PlatformFile {
  MemoryPlatformFile(this.bytes);

  final List<int> bytes;

  @override
  String get name => 'picked.json';

  @override
  Stream<Uint8List> readAsByteStream() =>
      Stream.value(Uint8List.fromList(bytes));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
