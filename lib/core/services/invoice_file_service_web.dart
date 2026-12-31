import 'dart:typed_data';

import 'package:universal_html/html.dart' as html;

Future<String> saveAndOpenInvoice(
  List<int> bytes,
  String fileName,
) async {
  final blob = html.Blob(
    [Uint8List.fromList(bytes)],
    'application/pdf',
  );

  final url = html.Url.createObjectUrlFromBlob(blob);

  html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();

  html.Url.revokeObjectUrl(url);

  return 'Invoice download started.';
}