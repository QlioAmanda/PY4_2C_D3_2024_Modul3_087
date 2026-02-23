import 'package:flutter/material.dart';
import 'log_controller.dart';
import 'models/log_model.dart';
import '../../auth/login_view.dart'; // Untuk logout

class LogView extends StatefulWidget {
  final String username;
  const LogView({super.key, required this.username});

  @override
  State<LogView> createState() => _LogViewState();
}

class _LogViewState extends State<LogView> {
  late LogController _controller;
  
  // Controller untuk Text Input di Dialog
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  // Warna Vintage (Sesuai tema kamu sebelumnya)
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
    // _controller tidak perlu didispose manual karena dia bukan Widget,
    // tapi kalau mau bersih-bersih memory bisa ditambahkan method dispose di controller.
    super.dispose();
  }

  // --- FUNGSI DIALOG (Task 2) ---

  void _showLogDialog({LogModel? log, int? index}) {
    // Jika log ada isinya, berarti mode EDIT. Jika null, mode TAMBAH.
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
                } else {
                  _controller.addLog(_titleController.text, _descController.text);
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

  // --- TAMPILAN UTAMA (Task 3: Reactive UI) ---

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
            onPressed: () {
               Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginView()));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _darkCard,
        child: Icon(Icons.add, color: _accentGold),
        onPressed: () => _showLogDialog(),
      ),
      // Di sini letak REAKTIVITAS-nya.
      // Kita memantau logsNotifier dari Controller.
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
              final log = logs[index];
              return Card(
                color: _darkCard,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: _accentGold.withValues(alpha: 0.5))
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: _accentGold,
                    child: const Icon(Icons.book, color: Colors.white),
                  ),
                  title: Text(log.title, 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'serif')),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(log.description, style: const TextStyle(color: Colors.white70, fontFamily: 'serif')),
                      const SizedBox(height: 8),
                      Text(log.date, style: TextStyle(color: Colors.white30, fontSize: 10)),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blueAccent),
                        onPressed: () => _showLogDialog(log: log, index: index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _controller.deleteLog(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}