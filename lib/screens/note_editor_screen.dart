import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/note.dart';
import '../helpers/file_helper.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final FileHelper _fileHelper = FileHelper();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  
  bool _isSaving = false;
  
  // Mengakomodasi 3 gambar, diisi dengan instance File atau null
  final List<File?> _images = [null, null, null];
  final List<bool> _isExistingImages = [false, false, false];

  bool get _isEditMode => widget.note != null;
  String get _noteId => widget.note?.id ?? _fileHelper.generateNoteId();
  late final String _resolvedNoteId;

  @override
  void initState() {
    super.initState();
    _resolvedNoteId = _noteId;
    if (_isEditMode) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _loadExistingImages();
    }
  }

  Future<void> _loadExistingImages() async {
    for (int i = 0; i < 3; i++) {
      final file = await _fileHelper.getNoteImageFile(_resolvedNoteId, i + 1);
      if (mounted && file != null) {
        setState(() {
          _images[i] = file;
          _isExistingImages[i] = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final int emptyIndex = _images.indexOf(null);
    if (emptyIndex == -1) return;

    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (xFile != null && mounted) {
      setState(() {
        _images[emptyIndex] = File(xFile.path);
        _isExistingImages[emptyIndex] = false; // Ini gambar baru, belum ada di disk penyimpan catatan
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images[index] = null;
      _isExistingImages[index] = false;
    });
  }

  Future<void> _saveNote() async {
    if (_titleController.text.trim().isEmpty && _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul atau isi catatan tidak boleh kosong.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _fileHelper.saveNote(
        _resolvedNoteId,
        _titleController.text.trim(),
        _contentController.text.trim(),
      );

      for (int i = 0; i < 3; i++) {
        final imageFile = _images[i];
        final isExisting = _isExistingImages[i];
        final imgIndex = i + 1;

        if (imageFile != null && !isExisting) {
          // Gambar baru dilampirkan, simpan & kompres
          await _fileHelper.saveNoteImage(_resolvedNoteId, imgIndex, imageFile.path);
        } else if (imageFile == null) {
          // Kosong, pastikan menghapus gambar lama jika ada
          await _fileHelper.deleteNoteImage(_resolvedNoteId, imgIndex);
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan catatan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildImageGallery() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (context, index) {
          if (_images[index] == null) return const SizedBox.shrink();
          
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    _images[index]!,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    backgroundColor: Colors.white70,
                    radius: 16,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                      onPressed: () => _removeImage(index),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImageSpace = _images.contains(null);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Catatan' : 'Catatan Baru'),
        actions: [
          _isSaving
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.save),
                  tooltip: 'Simpan',
                  onPressed: _saveNote,
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Judul catatan',
                border: InputBorder.none,
              ),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(
                hintText: 'Tulis catatanmu di sini...',
                border: InputBorder.none,
              ),
              maxLines: null,
              minLines: 8,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            _buildImageGallery(),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: hasImageSpace ? _pickImage : null,
              icon: const Icon(Icons.add_a_photo),
              label: Text(hasImageSpace ? 'Lampirkan Gambar' : 'Kuota Gambar Penuh'),
            ),
          ],
        ),
      ),
    );
  }
}
