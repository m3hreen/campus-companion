import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/scanned_note.dart';

import 'package:flutter/foundation.dart';

// Returns the folder where scanned PDFs and thumbnails are stored.
Future<String> notesFolderPath() async {
  final Directory folder = await getApplicationDocumentsDirectory();
  return folder.path;
}

// Deletes note files that no saved note uses any more, for example after
// a delete that was not undone. It only touches files whose names start
// with "note_", and it runs once when the app loads.
Future<void> removeUnusedNoteFiles(List<ScannedNote> notes) async {
  try {
    final String folderPath = await notesFolderPath();

    // Collect the file names that saved notes still need.
    final Set<String> inUse = {};
    for (final ScannedNote note in notes) {
      inUse.add(note.pdfFileName);
      inUse.add(note.thumbFileName);
    }

    final List<FileSystemEntity> entries = await Directory(
      folderPath,
    ).list().toList();

    for (final FileSystemEntity entry in entries) {
      if (entry is! File) continue;

      final String name = entry.path.split('/').last;

      if (name.startsWith('note_') && !inUse.contains(name)) {
        await entry.delete();
      }
    }
  } catch (_) {
    // Cleaning up is not important enough to show an error.
    debugPrint('Could not clean up unused note files');
  }
}