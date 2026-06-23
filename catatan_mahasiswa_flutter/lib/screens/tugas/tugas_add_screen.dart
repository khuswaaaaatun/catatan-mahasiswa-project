import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tugas_provider.dart';
import '../../providers/matakuliah_provider.dart';

class TugasAddScreen extends StatefulWidget {
  const TugasAddScreen({super.key});

  @override
  State<TugasAddScreen> createState() => _TugasAddScreenState();
}

class _TugasAddScreenState extends State<TugasAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _catatanController = TextEditingController();
  final _deadlineController = TextEditingController();
  int? _selectedMatakuliahId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MatakuliahProvider>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final matakuliahProvider = Provider.of<MatakuliahProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tugas'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Pilih Mata Kuliah
                matakuliahProvider.isLoading
                    ? const CircularProgressIndicator()
                    : DropdownButtonFormField<int>(
                        value: _selectedMatakuliahId,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                          border: OutlineInputBorder(),
                        ),
                        items: matakuliahProvider.list.map((mk) {
                          return DropdownMenuItem<int>(
                            value: mk.id,
                            child: Text(mk.namaMatakuliah),
                          );
                        }).toList(),
                        validator: (value) =>
                            value == null ? 'Pilih mata kuliah' : null,
                        onChanged: (value) =>
                            setState(() => _selectedMatakuliahId = value),
                      ),
                const SizedBox(height: 16),

                // Judul Tugas
                TextFormField(
                  controller: _judulController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Tugas',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty ?? true
                      ? 'Judul tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 16),

                // Catatan
                TextFormField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty ?? true
                      ? 'Catatan tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 16),

                // Deadline
                TextFormField(
                  controller: _deadlineController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Deadline',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      _deadlineController.text = date
                          .toIso8601String()
                          .split('T')
                          .first;
                    }
                  },
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Pilih deadline' : null,
                ),
                const SizedBox(height: 24),

                // Tombol Simpan
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A237E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Simpan',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = {
      'matakuliah_id': _selectedMatakuliahId!,
      'judul_tugas': _judulController.text,
      'catatan': _catatanController.text,
      'deadline': _deadlineController.text,
    };

    final success = await context.read<TugasProvider>().create(data);
    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil ditambahkan'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
