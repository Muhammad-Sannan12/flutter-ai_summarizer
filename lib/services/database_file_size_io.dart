import 'dart:io';

Future<int?> databaseFileSize(String path) async {
  final file = File(path);
  if (!await file.exists()) return null;
  return file.length();
}
