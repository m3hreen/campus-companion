import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/scanned_note.dart';
import '../utils/app_feedback.dart';
import '../utils/note_files.dart';

// Captures one or more pages with a live camera, then saves them as a
// single PDF note linked to a course. Returns the new ScannedNote
// (or null if the user leaves without saving).
class NotesScannerScreen extends StatefulWidget {
  // Creates the scanner screen with the available course choices.
  const NotesScannerScreen({super.key, required this.courses});

  // The course choices shown when saving.
  final List<String> courses;

  // Creates the state object for the notes scanner screen.
  @override
  State<NotesScannerScreen> createState() => _NotesScannerScreenState();
}

class _NotesScannerScreenState extends State<NotesScannerScreen> {
  // --------------------------------------------------
  // STATE
  // --------------------------------------------------

  // Controls the live camera. Null until the camera is ready.
  CameraController? _camera;

  // Opens the gallery (used as an alternative to the camera).
  final ImagePicker _picker = ImagePicker();

  // The ML Kit object that reads text from an image (Latin alphabet).
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  // The note title, also shown inside the PDF.
  final TextEditingController _titleController = TextEditingController(
    text: 'Scanned notes',
  );

  // Every page captured so far, in order.
  final List<File> _pages = [];

  // false = live camera, true = review the pages and save.
  bool _reviewing = false;

  // true = also read the text from every page (works best on printed text).
  bool _extractText = false;

  bool _saving = false;

  // Error shown if the camera cannot start.
  String? _cameraError;

  // The course the note will be saved under.
  String? _selectedCourse;

  // Initializes the screen, selects the first course, and starts the camera.
  @override
  void initState() {
    super.initState();

    // Start with the first course selected.
    _selectedCourse = widget.courses.isEmpty ? null : widget.courses.first;

    _startCamera();
  }

  // Releases the camera, text recognizer, and title controller when leaving.
  @override
  void dispose() {
    // Release everything this screen was using.
    _camera?.dispose();
    _recognizer.close();
    _titleController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // CAMERA
  // --------------------------------------------------

  // Finds an available camera, initializes it, and displays any startup errors.
  Future<void> _startCamera() async {
    try {
      final List<CameraDescription> cameras = await availableCameras();

      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _cameraError = 'No camera found on this device.';
        });
        return;
      }

      // Prefer the back camera, otherwise use the first one.
      CameraDescription chosen = cameras.first;
      for (final CameraDescription camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.back) {
          chosen = camera;
          break;
        }
      }

      final CameraController controller = CameraController(
        chosen,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();

      // The screen may have closed while the camera was starting.
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _camera = controller;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cameraError = 'Could not open the camera. Check camera permission.';
      });
    }
  }

  // Takes a photo from the live preview and adds it as a page.
  Future<void> _capture() async {
    final CameraController? camera = _camera;

    // Ignore taps while the camera is missing or already taking a photo.
    if (camera == null || camera.value.isTakingPicture) return;

    try {
      final XFile photo = await camera.takePicture();

      if (!mounted) return;

      setState(() {
        _pages.add(File(photo.path));
      });
    } catch (_) {
      if (!mounted) return;
      showAppFeedback(context, 'Could not take the photo. Please try again.');
    }
  }

  // Adds an existing photo from the gallery as a page.
  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      // The user closed the gallery without choosing.
      if (picked == null) return;

      if (!mounted) return;

      setState(() {
        _pages.add(File(picked.path));
      });
    } catch (_) {
      if (!mounted) return;
      showAppFeedback(context, 'Could not open that image.');
    }
  }

  // Removes one page. Goes back to the camera if no pages are left.
  void _removePage(int index) {
    setState(() {
      _pages.removeAt(index);

      if (_pages.isEmpty) {
        _reviewing = false;
      }
    });
  }

  // Moves a page one place earlier (delta -1) or later (delta 1).
  void _movePage(int index, int delta) {
    final int target = index + delta;

    // Stop if the page is already first or last.
    if (target < 0 || target >= _pages.length) return;

    setState(() {
      final File page = _pages.removeAt(index);
      _pages.insert(target, page);
    });
  }

  // --------------------------------------------------
  // CREATE THE PDF AND THE NOTE
  // --------------------------------------------------

  // Creates a PDF from the captured pages and saves the associated scanned note.
  Future<void> _save() async {
    if (_pages.isEmpty || _saving) return;

    final String? course = _selectedCourse;

    if (course == null) {
      showAppFeedback(context, 'Choose a course first');
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final String title = _titleController.text.trim().isEmpty
          ? 'Scanned notes'
          : _titleController.text.trim();

      // Read the text from every page, if the switch is on.
      final List<String> pageTexts = [];

      if (_extractText) {
        for (final File page in _pages) {
          final InputImage input = InputImage.fromFilePath(page.path);
          final RecognizedText result = await _recognizer.processImage(input);
          pageTexts.add(result.text.trim());
        }
      }

      // Join the pages' text, skipping pages where nothing was found.
      final String text = pageTexts
          .where((pageText) => pageText.isNotEmpty)
          .join('\n\n');

      // Build the PDF in memory: one page per photo.
      final pw.Document pdf = pw.Document();

      for (final File page in _pages) {
        final pw.MemoryImage image = pw.MemoryImage(await page.readAsBytes());

        pdf.addPage(
          pw.Page(
            build: (pw.Context context) {
              return pw.Center(child: pw.Image(image));
            },
          ),
        );
      }

      // Extra pages at the end with the scanned text (if there is any).
      if (text.isNotEmpty) {
        pdf.addPage(
          pw.MultiPage(
            build: (pw.Context context) {
              return [
                pw.Header(level: 0, child: pw.Text(title)),
                pw.Paragraph(text: text),
              ];
            },
          ),
        );
      }

      // Save the PDF and a thumbnail (a copy of the first photo).
      final String folder = await notesFolderPath();
      final String id = DateTime.now().millisecondsSinceEpoch.toString();
      final String pdfFileName = 'note_$id.pdf';
      final String thumbFileName = 'note_$id.jpg';

      await File('$folder/$pdfFileName').writeAsBytes(await pdf.save());
      await _pages.first.copy('$folder/$thumbFileName');

      final ScannedNote note = ScannedNote(
        id: id,
        title: title,
        course: course,
        createdAt: DateTime.now(),
        pdfFileName: pdfFileName,
        thumbFileName: thumbFileName,
        pageCount: _pages.length,
        text: text,
      );

      if (!mounted) return;

      // Send the note back to the Notes screen.
      Navigator.pop(context, note);
    } catch (_) {
      if (!mounted) return;
      showAppFeedback(context, 'Could not save the note. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // BUILD: LIVE CAMERA VIEW
  // --------------------------------------------------

  // Builds the live camera preview, captured page thumbnails, and camera controls.
  Widget _buildCameraView() {
    final CameraController? camera = _camera;

    return Column(
      children: [
        // The live preview, a spinner while loading, or an error message.
        Expanded(
          child: camera == null
              ? Center(
                  child: _cameraError == null
                      ? const CircularProgressIndicator()
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _cameraError!,
                            textAlign: TextAlign.center,
                          ),
                        ),
                )
              : Center(child: CameraPreview(camera)),
        ),

        // Small thumbnails of the pages captured so far.
        if (_pages.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final File page in _pages)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Image.file(
                        page,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        cacheWidth: 150,
                      ),
                    ),
                ],
              ),
            ),
          ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: 'Add from gallery',
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library_outlined),
              ),
              FilledButton.icon(
                onPressed: camera == null ? null : _capture,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Capture'),
              ),

              // Moves to the review page once at least one page exists.
              OutlinedButton(
                onPressed: _pages.isEmpty
                    ? null
                    : () {
                        setState(() {
                          _reviewing = true;
                        });
                      },
                child: Text('Done (${_pages.length})'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // BUILD: ONE PAGE TILE IN THE REVIEW GRID
  // --------------------------------------------------

  // Builds an individual page tile with options to reorder or remove it.
  Widget _buildPageTile(int index) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Image.file(
              _pages[index],
              width: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 300,
            ),
          ),
          Text('Page ${index + 1}'),

          // Move earlier, move later and remove. Compact so all three fit.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: 'Move earlier',
                visualDensity: VisualDensity.compact,
                onPressed: _saving || index == 0
                    ? null
                    : () => _movePage(index, -1),
                icon: const Icon(Icons.arrow_back),
              ),
              IconButton(
                tooltip: 'Move later',
                visualDensity: VisualDensity.compact,
                onPressed: _saving || index == _pages.length - 1
                    ? null
                    : () => _movePage(index, 1),
                icon: const Icon(Icons.arrow_forward),
              ),
              IconButton(
                tooltip: 'Remove page',
                visualDensity: VisualDensity.compact,
                onPressed: _saving ? null : () => _removePage(index),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // BUILD: REVIEW VIEW (PAGES, TITLE, COURSE, SAVE)
  // --------------------------------------------------

  // Builds the review screen where pages can be organized and the note saved.
  Widget _buildReviewView() {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Pages (${_pages.length})', style: textTheme.titleMedium),
        const SizedBox(height: 8),

        // A grid of the captured pages, three per row.
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.62,
          children: [
            for (int i = 0; i < _pages.length; i++) _buildPageTile(i),
          ],
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Title',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),

        Text('Course', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String course in widget.courses)
              ChoiceChip(
                label: Text(course),
                selected: _selectedCourse == course,
                onSelected: (_) {
                  setState(() {
                    _selectedCourse = course;
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Optional text reading. Handwriting is read badly, so it is off
        // by default. When on, the text is saved so the note can be searched.
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Also read the text'),
          subtitle: const Text(
            'Makes the note searchable. Works best on printed text.',
          ),
          value: _extractText,
          onChanged: _saving
              ? null
              : (value) {
                  setState(() {
                    _extractText = value;
                  });
                },
        ),

        if (_saving) const LinearProgressIndicator(),
        const SizedBox(height: 16),

        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(_saving ? 'Saving...' : 'Save note'),
            ),

            // Goes back to the camera to capture more pages.
            OutlinedButton.icon(
              onPressed: _saving
                  ? null
                  : () {
                      setState(() {
                        _reviewing = false;
                      });
                    },
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Add more pages'),
            ),
          ],
        ),
      ],
    );
  }

  // Builds the main scaffold and switches between the camera and review views.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan notes')),

      // Capture pages first, then review and save them.
      body: _reviewing ? _buildReviewView() : _buildCameraView(),
    );
  }
}