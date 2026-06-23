import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/materi_provider.dart';
import 'materi_add_screen.dart';
import 'materi_detail_screen.dart';

class MateriListScreen extends StatefulWidget {
  const MateriListScreen({super.key});

  @override
  State<MateriListScreen> createState() => _MateriListScreenState();
}

class _MateriListScreenState extends State<MateriListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MateriProvider>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MateriProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Materi'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.loadData(),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.list.isEmpty
          ? _buildEmptyState()
          : _buildList(provider),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddMateriScreen(), // ← UBAH NAMA
            ),
          );
          if (result == true) {
            provider.loadData();
          }
        },
        backgroundColor: const Color(0xFF1A237E),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.video_library, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Belum ada materi',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan materi dengan tombol +',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildList(MateriProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.list.length,
      itemBuilder: (context, index) {
        final materi = provider.list[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: Colors.purple.shade100,
              child: Icon(Icons.picture_as_pdf, color: Colors.purple.shade700),
            ),
            title: Text(
              materi.judulMateri,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (materi.namaMatakuliah != null)
                  Text('Mata Kuliah: ${materi.namaMatakuliah}'),
                Text(
                  materi.catatan.length > 50
                      ? '${materi.catatan.substring(0, 50)}...'
                      : materi.catatan,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                if (materi.filePdf != null)
                  Text(
                    '📄 Ada file PDF',
                    style: TextStyle(fontSize: 12, color: Colors.green[700]),
                  ),
              ],
            ),
            trailing: materi.filePdf != null
                ? const Icon(Icons.attach_file, color: Colors.grey)
                : null,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      DetailMateriScreen(materi: materi), // ← UBAH NAMA
                ),
              );
              if (result == true) {
                provider.loadData();
              }
            },
          ),
        );
      },
    );
  }
}
