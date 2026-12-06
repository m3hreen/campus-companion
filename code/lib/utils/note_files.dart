import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/scanned_note.dart';

// Returns the folder where scanned PDFs and thumbnails are stored.
Future<String> notesFolderPath() async {
  final Directory folder = await getApplicationDocumentsDirectory();
  return folder.path;
}

// Deletes the PDF and the thumbnail that belong to a note.
Future<void> deleteNoteFiles(ScannedNote note) async {
  final String folder = await notesFolderPath();

  for (final String name in [note.pdfFileName, note.thumbFileName]) {
    final File file = File('$folder/$name');

    if (await file.exists()) {
      await file.delete();
    }
  }
}