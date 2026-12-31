import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

Future<String> saveAndOpenInvoice(
  List<int> bytes,
  String fileName,
) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File('${directory.path}/$fileName');

  await file.writeAsBytes(bytes, flush: true);

  final result = await OpenFilex.open(file.path);

  if (result.type != ResultType.done) {
    throw Exception('Invoice saved, but could not be opened.');
  }

  return 'Invoice downloaded and opened successfully.';
}