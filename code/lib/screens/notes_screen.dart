import 'dart:io';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/scanned_note.dart';
import '../utils/app_feedback.dart';
import '../utils/note_files.dart';
import 'notes_scanner_screen.dart';
import '../dialogs/edit_note_dialog.dart';

// Shows all scanned notes with search, course filters and list/grid views.
class NotesScreen extends StatefulWidget {
  // Creates the notes screen with its courses, notes, and note management callbacks.
  const NotesScreen({
    super.key,
    required this.courses,
    required this.notes,
    required this.onAddNote,
    required this.onDeleteNote,
    required this.onUpdateNote,
  });

  final List<String> courses;
  final List<ScannedNote> notes;

  // MainScreen owns the notes and their storage.
  final ValueChanged<ScannedNote> onAddNote;
  final ValueChanged<ScannedNote> onDeleteNote;
  final ValueChanged<ScannedNote> onUpdateNote;

  // Creates the state object for the notes screen.
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  // --------------------------------------------------
  // STATE
  // --------------------------------------------------

  final TextEditingController _searchController = TextEditingController();

  // Null means all courses.
  String? _selectedCourse;

  // false = list, true = grid.
  bool _gridView = true;

  // The folder holding the PDFs and thumbnails. Null until it is loaded.
  String? _folder;

  // Initializes the screen and loads the folder containing the note files.
  @override
  void initState() {
    super.initState();
    _loadFolder();
  }

  // Releases the search controller when the screen is disposed.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Retrieves the folder path where PDFs and thumbnails are stored.
  Future<void> _loadFolder() async {
    final String folder = await notesFolderPath();

    if (!mounted) return;

    setState(() {
      _folder = folder;
    });
  }

  // --------------------------------------------------
  // FILTERING
  // --------------------------------------------------

  // Filters notes by the selected course and search query, then sorts by date.
  List<ScannedNote> _getVisibleNotes() {
    final String query = _searchController.text.trim().toLowerCase();

    // Filter a separate list without changing the shared data.
    final List<ScannedNote> visible = widget.notes.where((note) {
      final bool matchesCourse =
          _selectedCourse == null || note.course == _selectedCourse;

      // Search the title, the course and any text read from the pages.
      final bool matchesSearch =
          query.isEmpty ||
          note.title.toLowerCase().contains(query) ||
          note.course.toLowerCase().contains(query) ||
          note.text.toLowerCase().contains(query);

      return matchesCourse && matchesSearch;
    }).toList();

    // Newest notes first.
    visible.sort((first, second) => second.createdAt.compareTo(first.createdAt));

    return visible;
  }

  // --------------------------------------------------
  // ACTIONS
  // --------------------------------------------------

  // Opens the scanner and adds the note returned by the scanner screen.
  Future<void> _scan() async {
    // A note needs a course, so stop if there are none.
    if (widget.courses.isEmpty) {
      showAppFeedback(context, 'Add a course first');
      return;
    }

    final ScannedNote? note = await Navigator.of(context).push<ScannedNote>(
      MaterialPageRoute<ScannedNote>(
        builder: (_) => NotesScannerScreen(courses: widget.courses),
      ),
    );

    if (!mounted || note == null) return;

    widget.onAddNote(note);

    // MainScreen changed the shared list, so rebuild this screen too.
    setState(() {});

    showAppFeedback(context, 'Note saved');
  }

  // Opens a selected note's PDF in a viewer where it can be shared or printed.
  void _openNote(ScannedNote note) {
    final String folder = _folder ?? '';

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _NoteViewerScreen(
          note: note,
          file: File('$folder/${note.pdfFileName}'),
        ),
      ),
    );
  }

  // Confirms deletion, removes a note, and provides an option to undo.
  Future<void> _deleteNote(ScannedNote note) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('Delete "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    // Remove only the note's details. Its PDF and thumbnail stay on the
    // device so Undo can bring the note back. Files that are still unused
    // are cleaned up the next time the app starts.
    widget.onDeleteNote(note);
    setState(() {});

    showAppFeedback(
      context,
      'Note deleted',

      // Runs only if the user taps Undo.
      onUndo: () {
        // Don't restore it twice.
        if (widget.notes.contains(note)) return;

        widget.onAddNote(note);

        // Rebuild this screen, but only if it is still open.
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  // Renames a note by creating a copy with the updated title.
  Future<void> _renameNote(ScannedNote note) async {
    final String? newTitle = await showDialog<String>(
      context: context,
      builder: (_) => EditNoteDialog(title: note.title),
    );

    // Stop if the screen is gone, the user cancelled, or nothing changed.
    if (!mounted || newTitle == null || newTitle == note.title) return;

    widget.onUpdateNote(
      ScannedNote(
        id: note.id,
        title: newTitle,
        course: note.course,
        createdAt: note.createdAt,
        pdfFileName: note.pdfFileName,
        thumbFileName: note.thumbFileName,
        pageCount: note.pageCount,
        text: note.text,
      ),
    );

    // MainScreen changed the shared list, so rebuild this screen too.
    setState(() {});

    showAppFeedback(context, 'Note renamed');
  }

  // --------------------------------------------------
  // NOTE TILE (USED BY BOTH LIST AND GRID)
  // --------------------------------------------------

  // Builds the thumbnail image for a note or a fallback PDF icon if missing.
  Widget _buildThumbnail(ScannedNote note) {
    return Image.file(
      File('${_folder ?? ''}/${note.thumbFileName}'),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: 300,

      // Show a PDF icon if the thumbnail file is missing.
      errorBuilder: (context, error, stackTrace) {
        return const Center(child: Icon(Icons.picture_as_pdf_outlined));
      },
    );
  }

  // Builds the Rename and Delete buttons used by both list and grid layouts.
  Widget _buildNoteActions(ScannedNote note) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Rename note',
          onPressed: () => _renameNote(note),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Delete note',
          onPressed: () => _deleteNote(note),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }

  // Builds a note tile using either the list layout or the grid layout.
  Widget _buildNoteTile(ScannedNote note, {required bool grid}) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final DateTime date = note.createdAt;
    final String dateText = '${date.day}/${date.month}/${date.year}';
    final String pagesText = '${note.pageCount} page(s) • $dateText';

    // LIST LAYOUT: thumbnail on the left, details in the middle.
    if (!grid) {
      return Card(
        child: ListTile(
          leading: SizedBox(
            width: 48,
            height: 48,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _buildThumbnail(note),
            ),
          ),
          title: Text(
            note.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note.course, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(pagesText),
            ],
          ),
          isThreeLine: true,
          trailing: _buildNoteActions(note),
          onTap: () => _openNote(note),
        ),
      );
    }

    // GRID LAYOUT: big thumbnail on top, details below.
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openNote(note),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildThumbnail(note)),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 0),
              child: Text(
                note.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                note.course,
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                pagesText,
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Rename and delete buttons, aligned to the right.
            Align(
              alignment: Alignment.centerRight,
              child: _buildNoteActions(note),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BUILD NOTES SCREEN
  // --------------------------------------------------

  // Builds the notes screen, including search, filters, view options, and results.
  @override
  Widget build(BuildContext context) {
    // Wait until the storage folder is known, so thumbnails can load.
    if (_folder == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Course notes')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<ScannedNote> visible = _getVisibleNotes();

    // Choose what to show: a message, a grid or a list.
    // The extra bottom padding keeps the last note clear of the Scan button.
    Widget results;

    if (visible.isEmpty) {
      results = const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No notes yet. Tap Scan to capture your first note.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else if (_gridView) {
      results = GridView.count(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,

        // Width divided by height. Lower = taller tiles.
        childAspectRatio: 0.7,
        children: [
          for (final ScannedNote note in visible)
            _buildNoteTile(note, grid: true),
        ],
      );
    } else {
      results = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
        itemCount: visible.length,
        itemBuilder: (context, index) {
          return _buildNoteTile(visible[index], grid: false);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Course notes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _scan,
        icon: const Icon(Icons.document_scanner_outlined),
        label: const Text('Scan'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rebuild the results whenever the search text changes.
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search titles, courses and note text...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Course filter. Scrolls sideways if there are many courses.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All courses'),
                          selected: _selectedCourse == null,
                          onSelected: (_) {
                            setState(() {
                              _selectedCourse = null;
                            });
                          },
                        ),
                      ),
                      for (final String course in widget.courses)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            // Show only the course code to keep chips short.
                            label: Text(course.split(' - ').first),
                            selected: _selectedCourse == course,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCourse = selected ? course : null;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Count on the left, List/Grid toggle on the right.
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Notes (${visible.length})',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(
                          value: false,
                          icon: Icon(Icons.view_list_outlined),
                          tooltip: 'List view',
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          icon: Icon(Icons.grid_view_outlined),
                          tooltip: 'Grid view',
                        ),
                      ],
                      selected: {_gridView},
                      onSelectionChanged: (selection) {
                        setState(() {
                          _gridView = selection.first;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Give the results the remaining space on the screen.
          Expanded(child: results),
        ],
      ),
    );
  }
}

// Shows one note's PDF. The viewer also has share and print buttons.
class _NoteViewerScreen extends StatelessWidget {
  // Creates the PDF viewer with the selected note and its saved file.
  const _NoteViewerScreen({required this.note, required this.file});

  final ScannedNote note;
  final File file;

  // Builds the PDF viewer with options to share or print the document.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(note.title)),
      body: PdfPreview(
        // Reads the saved PDF file when the viewer needs it.
        build: (format) => file.readAsBytes(),
        pdfFileName: note.pdfFileName,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      ),
    );
  }
}