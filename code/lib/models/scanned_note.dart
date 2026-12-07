// A scanned note: one PDF (made from one or more photos) linked to a course.
class ScannedNote {
  // Creates a scanned note with its details and associated file names.
  ScannedNote({
    required this.id,
    required this.title,
    required this.course,
    required this.createdAt,
    required this.pdfFileName,
    required this.thumbFileName,
    required this.pageCount,
    this.text = '',
  });

  final String id;
  final String title;

  // The full course label, like "CSCI3101U - Mobile Devices".
  final String course;
  final DateTime createdAt;

  // Only the file names are stored, not the full paths. The folder that the
  // app uses can change, so the folder is looked up again when needed.
  final String pdfFileName;
  final String thumbFileName;

  final int pageCount;

  // Text read from the pages. Empty if text reading was turned off.
  final String text;

  // Turns the note into data that can be saved.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'course': course,
      'createdAt': createdAt.toIso8601String(),
      'pdfFileName': pdfFileName,
      'thumbFileName': thumbFileName,
      'pageCount': pageCount,
      'text': text,
    };
  }

  // Rebuilds a note from saved data.
  factory ScannedNote.fromJson(Map<String, dynamic> json) {
    return ScannedNote(
      id: json['id'] as String,
      title: json['title'] as String,
      course: json['course'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      pdfFileName: json['pdfFileName'] as String,
      thumbFileName: json['thumbFileName'] as String,
      pageCount: json['pageCount'] as int,
      text: json['text'] as String? ?? '',
    );
  }
}