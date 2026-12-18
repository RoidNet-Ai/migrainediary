import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes the file beside the app and hands it to the system share sheet. The
/// file never leaves the phone unless the person picks a destination.
Future<void> shareBytes({
  required Uint8List bytes,
  required String fileName,
  required String mime,
  String? subject,
}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mime)],
      subject: subject,
      text: subject,
    ),
  );
}
