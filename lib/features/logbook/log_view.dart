// Nama : Qlio Amanda Febriany | Nim : 241511087 | Kelas : 2C
import 'package:flutter/material.dart';
import 'log_controller.dart';
import 'models/log_model.dart';
import '../../auth/login_view.dart';
import 'widgets/log_item_widget.dart';

class LogView extends StatefulWidget {
  final String username;
  const LogView({super.key, required this.username});

  @override
  State<LogView> createState() => _LogViewState();
}

class _LogViewState extends State<LogView> {
  late LogController _controller;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  // --- PALET WARNA BARU (PASTEL MUDA) ---
  final Color _bgPastel = const Color(0xFFE1F5FE);     // Background Biru Muda
  // REVISI: Menggunakan Hijau Tosca Pastel yang lebih muda & lembut (Soft Mint)
  final Color _themeColor = const Color(0xFF4DB6AC);   
  final Color _textNavy = const Color(0xFF37474F);     // Teks Gelap

  @override
  void initState() {
    super.initState();
    _controller = LogController(widget.username);
    
    // INFO SEKALI LEWAT: Memberi tahu cara hapus tanpa mengotori tampilan
    // Muncul setelah 1 detik aplikasi dibuka
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Info: Geser kartu ke kiri untuk menghapus"),
            backgroundColor: _themeColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // --- 1. DIALOG INPUT ---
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
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(isEdit ? Icons.edit_note_rounded : Icons.note_add_rounded, color: _themeColor),
            const SizedBox(width: 10),
            Text(isEdit ? "Edit Catatan" : "Tulis Baru", style: TextStyle(color: _textNavy, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogTextField(_titleController, "Judul..."),
            const SizedBox(height: 12),
            _buildDialogTextField(_descController, "Isi catatan...", maxLines: 3),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal", style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _themeColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0, // Flat agar lebih clean
            ),
            onPressed: () {
              if (_titleController.text.isNotEmpty && _descController.text.isNotEmpty) {
                if (isEdit) {
                  _controller.updateLog(index!, _titleController.text, _descController.text);
                  _showSnackBar("Berhasil diupdate!", isError: false);
                } else {
                  _controller.addLog(_titleController.text, _descController.text);
                  _showSnackBar("Tersimpan!", isError: false);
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

  // --- 2. LOGOUT ---
  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Keluar?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Sesi Anda akan berakhir."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _themeColor, foregroundColor: Colors.white, elevation: 0),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginView()));
            },
            child: const Text("Keluar"),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: isError ? Colors.red.shade400 : _themeColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Widget _buildDialogTextField(TextEditingController ctrl, String hint, {int maxLines = 1}) {
    return TextField(
      controller: ctrl, maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint, filled: true, fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), 
          borderSide: BorderSide(color: _themeColor, width: 1.5)
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPastel, 
      
      // HEADER (APP BAR)
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("LOGBOOK", 
              style: TextStyle(fontSize: 14, letterSpacing: 2.0, color: Colors.white70, fontWeight: FontWeight.w500)),
            Text(widget.username, 
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
        backgroundColor: _themeColor, // Hijau Pastel Muda
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(25))),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new_rounded, color: Colors.white),
            onPressed: _showLogoutConfirmation,
          ),
          const SizedBox(width: 8),
        ],
      ),

      // TOMBOL TAMBAH (+)
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _themeColor, 
        foregroundColor: Colors.white,
        elevation: 2, // Bayangan lebih tipis (Pastel style)
        onPressed: () => _showLogDialog(),
        icon: const Icon(Icons.edit_outlined), 
        label: const Text("Tulis Baru", style: TextStyle(fontWeight: FontWeight.bold)),
      ),

      // LIST CATATAN
      body: ValueListenableBuilder<List<LogModel>>(
        valueListenable: _controller.logsNotifier,
        builder: (context, logs, child) {
          // KONDISI KOSONG (EMPTY STATE)
          if (logs.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.library_books_rounded, size: 100, color: _themeColor.withValues(alpha: 0.3)),
                    const SizedBox(height: 20),
                    Text("Halaman Kosong", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textNavy)),
                    const SizedBox(height: 8),
                    Text("Mulai tulis cerita harimu sekarang!", style: TextStyle(color: Colors.blueGrey.shade400)),
                  ],
                ),
              ),
            );
          }

          // KONDISI ADA DATA
          return ListView.builder(
            // Padding bawah besar agar item terakhir tidak ketutup tombol
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100), 
            itemCount: logs.length,
            itemBuilder: (context, index) {
              // Tidak ada lagi teks tips di sini (Clean)
              return LogItemWidget(
                log: logs[index],
                onEdit: () => _showLogDialog(log: logs[index], index: index),
                onDelete: () {
                  _controller.deleteLog(index);
                  _showSnackBar("Catatan dihapus.", isError: true);
                },
              );
            },
          );
        },
      ),
    );
  }
}