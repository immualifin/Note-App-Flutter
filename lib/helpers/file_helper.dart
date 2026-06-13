import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../models/note.dart';

class FileHelper {
  static final FileHelper _instance = FileHelper._internal();
  FileHelper._internal();
  factory FileHelper() => _instance;

  Future<Directory> _getNotesDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final notesDir = Directory(join(docsDir.path, 'notes'));
    if (!await notesDir.exists()) {
      await notesDir.create(recursive: true);
    }
    return notesDir;
  }

  String generateNoteId() {
    return 'note_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> saveNote(String noteId, String title, String content) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final noteDir = Directory(join(docsDir.path, 'notes', noteId));
    if (!await noteDir.exists()) {
      await noteDir.create(recursive: true);
    }
    
    final file = File(join(noteDir.path, 'content.txt'));
    final lastModified = DateTime.now().toIso8601String(); 
    
    await file.writeAsString('$title\n$lastModified\n$content');
  }

  Future<Note?> readNote(String noteId) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final file = File(join(docsDir.path, 'notes', noteId, 'content.txt'));
    if (!await file.exists()) return null;

    final rawContent = await file.readAsString();
    final lines = rawContent.split('\n');
    
    final title = lines.isNotEmpty ? lines.first : '';
    final lastModified = lines.length > 1 ? lines[1] : ''; 
    final content = lines.length > 2 ? lines.sublist(2).join('\n') : '';

    final noteDir = Directory(join(docsDir.path, 'notes', noteId));
    int imgCount = 0;
    for (int i = 1; i <= 3; i++) {
       if (await File(join(noteDir.path, 'image_$i.jpg')).exists()) imgCount++;
    }

    return Note(
      id: noteId,
      title: title,
      lastModified: lastModified,
      content: content,
      imageCount: imgCount,
    );
  }

  Future<List<Note>> getAllNotes() async {
    final notesDir = await _getNotesDirectory();
    final List<String> noteIds = [];

    await for (final entity in notesDir.list()) {
      if (entity is Directory) {
        noteIds.add(entity.path.split(Platform.pathSeparator).last);
      }
    }

    noteIds.sort((a, b) => b.compareTo(a));

    final List<Note> notes = [];
    for (final id in noteIds) {
      final note = await readNote(id);
      if (note != null) notes.add(note);
    }
    return notes;
  }

  Future<void> deleteNote(String noteId) async {
    final notesDir = await _getNotesDirectory();
    final noteDir = Directory(join(notesDir.path, noteId));
    if (await noteDir.exists()) {
      await noteDir.delete(recursive: true);
    }
  }

  Future<void> saveNoteImage(String noteId, int index, String sourcePath) async {
    if (index < 1 || index > 3) return;
    
    final docsDir = await getApplicationDocumentsDirectory();
    final noteDir = Directory(join(docsDir.path, 'notes', noteId));
    if (!await noteDir.exists()) await noteDir.create(recursive: true);
    
    final imageFile = File(join(noteDir.path, 'image_$index.jpg'));
    final originalFile = File(sourcePath);

    try {
      // Coba kompresi (Berhasil di Android/iOS/MacOS)
      final originalBytes = await originalFile.readAsBytes();
      final compressedBytes = await FlutterImageCompress.compressWithList(
        originalBytes,
        quality: 70,
        minWidth: 1080,
        minHeight: 1080,
        format: CompressFormat.jpeg,
      );
      
      if (compressedBytes != null) {
        await imageFile.writeAsBytes(compressedBytes);
        return;
      }
    } catch (e) {
      // Fallback untuk platform yang tidak didukung (Linux/Windows)
      debugPrint('Compression not supported on this platform, saving original file.');
    }
    
    // Jika kompresi gagal atau tidak didukung, salin file asli
    await originalFile.copy(imageFile.path);
  }

  Future<void> deleteNoteImage(String noteId, int index) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final imageFile = File(join(docsDir.path, 'notes', noteId, 'image_$index.jpg'));
    if (await imageFile.exists()) {
      await imageFile.delete();
    }
  }

  Future<File?> getNoteImageFile(String noteId, int index) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final imageFile = File(join(docsDir.path, 'notes', noteId, 'image_$index.jpg'));
    if (await imageFile.exists()) return imageFile;
    return null;
  }

  Future<String?> exportNote(String noteId) async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final originalFile = File(join(docsDir.path, 'notes', noteId, 'content.txt'));
      
      if (!await originalFile.exists()) return null;
      
      final tempDir = await getTemporaryDirectory();
      final exportPath = join(tempDir.path, 'export_$noteId.txt');
      final exportFile = File(exportPath);
      
      await originalFile.copy(exportFile.path);
      return exportFile.path;
    } catch (e) {
      return null;
    }
  }
}
