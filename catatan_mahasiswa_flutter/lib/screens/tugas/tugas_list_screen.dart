import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tugas_provider.dart';
import 'tugas_add_screen.dart';
import 'tugas_detail_screen.dart';

class TugasListScreen extends StatefulWidget {
  const TugasListScreen({super.key});

  @override
  State<TugasListScreen> createState() => _TugasListScreenState();
}

class _TugasListScreenState extends State<TugasListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TugasProvider>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TugasProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas Kuliah'),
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
            MaterialPageRoute(builder: (context) => const TugasAddScreen()),
          );
          if (result == true) provider.loadData();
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
          Icon(Icons.assignment, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Belum ada tugas',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan dengan tombol +',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildList(TugasProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.list.length,
      itemBuilder: (context, index) {
        final tugas = provider.list[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: Colors.orange.shade100,
              child: Icon(Icons.assignment, color: Colors.orange.shade700),
            ),
            title: Text(
              tugas.judulTugas,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tugas.namaMatakuliah != null)
                  Text('Mata Kuliah: ${tugas.namaMatakuliah}'),
                Text('Deadline: ${tugas.deadline}'),
                Text(
                  tugas.catatan.length > 50
                      ? '${tugas.catatan.substring(0, 50)}...'
                      : tugas.catatan,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TugasDetailScreen(tugas: tugas),
                ),
              );
              if (result == true) provider.loadData();
            },
          ),
        );
      },
    );
  }
}
