import 'package:flutter/material.dart';
import 'log_controller.dart';
import 'models/log_model.dart';
import '../../auth/login_view.dart';
import 'widgets/log_item_widget.dart'; // File ke-2 kita

class LogView extends StatefulWidget {
  final String username;
  const LogView({super.key, required this.username});

  @override
  State<LogView> createState() => _LogViewState();
}

class _LogViewState extends State<LogView> {
  late LogController _controller;
  
  // Controller Text tetap di sini karena Dialog ada di file ini
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  // Warna Vintage
  final Color _bgCream = const Color(0xFFFDF5E6);
  final Color _darkCard = const Color(0xFF3E2723);
  final Color _accentGold = const Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    _controller = LogController(widget.username);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // --- 1. DIALOG INPUT (TAMBAH/EDIT) ---
  void _showLogDialog({LogModel? log, int? index}) {
    bool isEdit = log != null;
    if (isEdit) {
      _titleController.text = log.title;
      _descController.text = log.description;
    } else {
      _titleController.clear();
      _descController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _bgCream,
        title: Text(
          isEdit ? "Edit Catatan" : "Catatan Baru",
          style: TextStyle(color: _darkCard, fontFamily: 'serif', fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Judul"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: "Isi Catatan"),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _darkCard, foregroundColor: _accentGold),
            onPressed: () {
              if (_titleController.text.isNotEmpty && _descController.text.isNotEmpty) {
                if (isEdit) {
                  _controller.updateLog(index!, _titleController.text, _descController.text);
                  _showSnackBar("Berhasil memperbarui data!");
                } else {
                  _controller.addLog(_titleController.text, _descController.text);
                  _showSnackBar("Catatan baru disimpan!");
                }
                Navigator.pop(context);
              }
            },
            child: Text(isEdit ? "Update" : "Simpan"),
          ),
        ],
      ),
    );
  }

  // --- 2. DIALOG KONFIRMASI HAPUS ---
  void _showDeleteConfirmation(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _bgCream,
        title: Text(
          "Hapus Catatan?",
          style: TextStyle(color: _darkCard, fontFamily: 'serif', fontWeight: FontWeight.bold),
        ),
        content: const Text("Data yang dihapus tidak dapat dikembalikan.", style: TextStyle(fontFamily: 'serif')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () {
              _controller.deleteLog(index);
              Navigator.pop(context);
              _showSnackBar("Catatan berhasil dihapus");
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  // --- 3. DIALOG KONFIRMASI LOGOUT ---
  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _bgCream,
        title: Text(
          "Konfirmasi Logout",
          style: TextStyle(color: _darkCard, fontFamily: 'serif', fontWeight: FontWeight.bold),
        ),
        content: const Text("Apakah Anda yakin ingin keluar aplikasi?", style: TextStyle(fontFamily: 'serif')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _darkCard, foregroundColor: _accentGold),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginView()));
            },
            child: const Text("Ya, Keluar"),
          ),
        ],
      ),
    );
  }

  // --- FUNGSI BANTUAN ---
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // --- TAMPILAN UTAMA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgCream,
      appBar: AppBar(
        title: Text("LogBook: ${widget.username}", 
          style: TextStyle(color: _darkCard, fontWeight: FontWeight.bold, fontFamily: 'serif')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.brown),
            onPressed: _showLogoutConfirmation,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _darkCard,
        child: Icon(Icons.add, color: _accentGold),
        onPressed: () => _showLogDialog(),
      ),
      body: ValueListenableBuilder<List<LogModel>>(
        valueListenable: _controller.logsNotifier,
        builder: (context, logs, child) {
          if (logs.isEmpty) {
            return Center(
              child: Text("Belum ada catatan.\nAyo tulis sesuatu!", 
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.brown.withValues(alpha: 0.5), fontFamily: 'serif')),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              // Memanggil Widget Terpisah (File ke-2)
              return LogItemWidget(
                log: logs[index],
                onEdit: () => _showLogDialog(log: logs[index], index: index),
                onDelete: () => _showDeleteConfirmation(index),
              );
            },
          );
        },
      ),
    );
  }
}