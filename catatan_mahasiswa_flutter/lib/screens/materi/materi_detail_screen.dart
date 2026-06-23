import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../models/materi_model.dart';
import '../../providers/materi_provider.dart';
import '../../utils/constants.dart';

class DetailMateriScreen extends StatefulWidget {
  // ← UBAH NAMA
  final Materi materi;
  const DetailMateriScreen({super.key, required this.materi});

  @override
  State<DetailMateriScreen> createState() => _DetailMateriScreenState();
}

class _DetailMateriScreenState extends State<DetailMateriScreen> {
  bool _isEditing = false;
  bool _isLoading = false;
  final _judulController = TextEditingController();
  final _catatanController = TextEditingController();
  String? _newPdfPath;
  String? _newPdfName;

  @override
  void initState() {
    super.initState();
    _judulController.text = widget.materi.judulMateri;
    _catatanController.text = widget.materi.catatan;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Materi' : 'Detail Materi'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : const Icon(Icons.save),
              onPressed: _isLoading ? null : _save,
            ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _delete,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing) ...[
                    TextFormField(
                      controller: _judulController,
                      decoration: const InputDecoration(
                        labelText: 'Judul Materi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _catatanController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Catatan',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: Icon(
                          Icons.picture_as_pdf,
                          color: Colors.red.shade700,
                          size: 30,
                        ),
                        title: Text(
                          _newPdfName ??
                              (widget.materi.filePdf != null
                                  ? 'Ganti PDF'
                                  : 'Upload PDF'),
                          style: TextStyle(
                            color: _newPdfName != null
                                ? Colors.black
                                : Colors.grey.shade600,
                          ),
                        ),
                        trailing: _newPdfPath != null
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _newPdfPath = null;
                                    _newPdfName = null;
                                  });
                                },
                              )
                            : null,
                        onTap: _pickPdf,
                      ),
                    ),
                    if (widget.materi.filePdf != null && _newPdfPath == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'PDF saat ini: ${widget.materi.filePdf!.split('/').last}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A237E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Update',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ] else ...[
                    _buildDetailItem(
                      'Mata Kuliah',
                      widget.materi.namaMatakuliah ?? '-',
                    ),
                    const SizedBox(height: 12),
                    _buildDetailItem('Judul Materi', widget.materi.judulMateri),
                    const SizedBox(height: 12),
                    _buildDetailItem('Catatan', widget.materi.catatan),
                    const SizedBox(height: 12),

                    if (widget.materi.filePdf != null) ...[
                      const Divider(),
                      const SizedBox(height: 8),
                      const Text(
                        'File PDF',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Icon(
                            Icons.picture_as_pdf,
                            color: Colors.red.shade700,
                            size: 40,
                          ),
                          title: Text(
                            widget.materi.filePdf!.split('/').last,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: const Text('Klik untuk membuka'),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () => _openPdf(widget.materi.filePdf!),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Tidak ada file PDF',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16)),
      ],
    );
  }

  Future<void> _pickPdf() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        setState(() {
          _newPdfPath = result.files.single.path;
          _newPdfName = result.files.single.name;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);

    final data = {
      'judul_materi': _judulController.text,
      'catatan': _catatanController.text,
    };

    final success = await context.read<MateriProvider>().updateWithPdf(
      widget.materi.id,
      data,
      _newPdfPath,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      setState(() {
        _isEditing = false;
        _newPdfPath = null;
        _newPdfName = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Materi berhasil diupdate'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<MateriProvider>().error ?? 'Gagal update'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Materi'),
        content: Text('Yakin ingin menghapus "${widget.materi.judulMateri}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final success = await context.read<MateriProvider>().delete(
        widget.materi.id,
      );
      setState(() => _isLoading = false);

      if (success && mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Materi berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _openPdf(String path) async {
    try {
      final fullUrl = '${Constants.baseUrl}/storage/$path';
      final response = await http.get(Uri.parse(fullUrl));

      if (response.statusCode == 200) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/${path.split('/').last}');
        await file.writeAsBytes(response.bodyBytes);

        await OpenFile.open(file.path);
      } else {
        throw Exception('Gagal download PDF');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
