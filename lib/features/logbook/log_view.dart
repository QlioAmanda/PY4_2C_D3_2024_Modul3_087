// Nama : Qlio Amanda Febriany | Nim : 241511087 | Kelas : 2C
import 'package:flutter/material.dart';
import 'log_controller.dart';
import 'models/log_model.dart';
import '../../auth/login_view.dart';
import 'widgets/log_item_widget.dart';
import 'dart:math';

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
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'Pekerjaan';
  String _filterCategory = 'Semua'; 
  final List<String> _categories = ['Pekerjaan', 'Pribadi', 'Urgent'];
  final List<String> _filterCategories = ['Semua', 'Pekerjaan', 'Pribadi', 'Urgent'];

  int _currentPage = 0;
  final int _itemsPerPage = 10;

  final Color _bgPastel = const Color(0xFFE1F5FE);     
  final Color _themeColor = const Color(0xFF4DB6AC);   
  final Color _textNavy = const Color(0xFF37474F);     

  @override
  void initState() {
    super.initState();
    _controller = LogController(widget.username);
    
    _controller.filteredLogsNotifier.addListener(() {
      if (mounted) setState(() => _currentPage = 0);
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Tips: Klik kartu untuk membaca, klik pensil untuk mengedit."),
            backgroundColor: _themeColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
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
    _searchController.dispose();
    super.dispose();
  }

  // --- 1. DIALOG BACA (FIX OVERFLOW) ---
  void _showDetailDialog(LogModel log) {
    showDialog(
      context: context,
      builder: (context) => Dialog( // Pakai Dialog biasa agar lebih fleksibel
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Tinggi menyesuaikan konten
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEADER WARNA
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: _getCategoryColor(log.category).withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(_getCategoryIcon(log.category), color: _getCategoryColor(log.category)),
                  const SizedBox(width: 10),
                  Text(
                    log.category.toUpperCase(), 
                    style: TextStyle(color: _getCategoryColor(log.category), fontWeight: FontWeight.bold)
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                ],
              ),
            ),
            
            // KONTEN SCROLLABLE (FIXED)
            // Flexible memastikan konten bisa di-scroll jika panjang melebihi layar
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.title, 
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textNavy)
                    ),
                    const SizedBox(height: 8),
                    Text(
                      log.date.length > 16 ? log.date.substring(0, 16) : log.date, 
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12)
                    ),
                    const SizedBox(height: 20),
                    // Teks Deskripsi Panjang
                    Text(
                      log.description, 
                      style: TextStyle(fontSize: 16, color: Colors.blueGrey.shade700, height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 2. DIALOG INPUT/EDIT (VALIDASI & SIMPAN) ---
  void _showLogDialog({LogModel? log, int? index}) {
    bool isEdit = log != null;
    
    if (isEdit) {
      _titleController.text = log.title;
      _descController.text = log.description;
      _selectedCategory = log.category; 
    } else {
      _titleController.clear();
      _descController.clear();
      _selectedCategory = 'Pekerjaan'; 
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: SingleChildScrollView(
              child: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(isEdit ? Icons.edit_note_rounded : Icons.note_add_rounded, color: _themeColor),
                        const SizedBox(width: 10),
                        Text(isEdit ? "Edit Catatan" : "Tulis Baru", 
                             style: TextStyle(color: _textNavy, fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildDialogTextField(_titleController, "Judul..."),
                    const SizedBox(height: 12),
                    
                    // Dropdown Input
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200)
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCategory,
                          isExpanded: true,
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          icon: Icon(Icons.arrow_drop_down_circle_outlined, color: _themeColor),
                          items: _categories.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Row(children: [
                                Icon(_getCategoryIcon(value), size: 18, color: Colors.blueGrey),
                                const SizedBox(width: 10),
                                Text(value),
                              ]),
                            );
                          }).toList(),
                          onChanged: (newValue) => setStateDialog(() => _selectedCategory = newValue!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDialogTextField(_descController, "Isi catatan...", maxLines: 5, minLines: 3),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context), 
                child: Text("Batal", style: TextStyle(color: Colors.grey.shade600))
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _themeColor, 
                  foregroundColor: Colors.white, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                onPressed: () {
                  // --- VALIDASI PENYIMPANAN ---
                  if (_titleController.text.trim().isEmpty || _descController.text.trim().isEmpty) {
                    // Muncul Peringatan Merah jika kosong
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: const Text("Gagal! Judul dan Isi tidak boleh kosong."),
                      backgroundColor: Colors.red.shade400,
                      behavior: SnackBarBehavior.floating,
                      margin: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20, // Naik di atas keyboard
                        left: 20, right: 20
                      ),
                    ));
                  } else {
                    // Simpan jika valid
                    if (isEdit) {
                      _controller.updateLog(index!, _titleController.text, _descController.text, _selectedCategory);
                      _showSnackBar("Berhasil diupdate!", isError: false);
                    } else {
                      _controller.addLog(_titleController.text, _descController.text, _selectedCategory);
                      _showSnackBar("Tersimpan!", isError: false);
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(isEdit ? "Update" : "Simpan"),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("Keluar?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Sesi Anda akan berakhir."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _themeColor, foregroundColor: Colors.white),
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

  Widget _buildDialogTextField(TextEditingController ctrl, String hint, {int maxLines = 1, int minLines = 1}) {
    return TextField(
      controller: ctrl, maxLines: maxLines, minLines: minLines,
      decoration: InputDecoration(
        hintText: hint, filled: true, fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _themeColor, width: 1.5)),
      ),
    );
  }

  Color _getCategoryColor(String cat) {
    if (cat == 'Pribadi') return const Color(0xFFAB47BC);
    if (cat == 'Urgent') return const Color(0xFFEF5350);
    return const Color(0xFF1565C0);
  }

  IconData _getCategoryIcon(String cat) {
    if (cat == 'Pribadi') return Icons.favorite_border;
    if (cat == 'Urgent') return Icons.warning_amber_rounded;
    return Icons.work_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPastel, 
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("LOGBOOK", style: TextStyle(fontSize: 14, letterSpacing: 2.0, color: Colors.white70, fontWeight: FontWeight.w500)),
            Text(widget.username, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
        backgroundColor: _themeColor, elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(25))),
        actions: [
          IconButton(icon: const Icon(Icons.power_settings_new_rounded, color: Colors.white), onPressed: _showLogoutConfirmation),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _themeColor, foregroundColor: Colors.white, elevation: 2,
        onPressed: () => _showLogDialog(),
        icon: const Icon(Icons.edit_outlined), label: const Text("Tulis Baru", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // 1. AREA SEARCH DENGAN FILTER 
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              children: [
                // Search Field
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => _controller.searchLog(query: value), 
                    decoration: InputDecoration(
                      hintText: "Cari...",
                      prefixIcon: Icon(Icons.search, color: _themeColor),
                      filled: true, fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.white)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: _themeColor, width: 2)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                
                // Dropdown Filter 
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white, // Warna background putih bersih
                    borderRadius: BorderRadius.circular(30), // Bulat
                  ),
                  clipBehavior: Clip.antiAlias, 
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filterCategory,
                      icon: Icon(Icons.filter_list_rounded, color: _themeColor),
                      dropdownColor: Colors.white, // Popup menu putih
                      borderRadius: BorderRadius.circular(20),
                      items: _filterCategories.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value, style: TextStyle(fontSize: 13, color: _textNavy)),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() => _filterCategory = newValue!);
                        _controller.searchLog(category: newValue!);
                      },
                    ),
                  ),
                ),
                
                // Tombol Reset
                if (_searchController.text.isNotEmpty || _filterCategory != 'Semua') 
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: CircleAvatar(
                      backgroundColor: Colors.red.shade100,
                      radius: 24,
                      child: IconButton(
                        icon: const Icon(Icons.refresh_rounded, color: Colors.red, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _filterCategory = 'Semua');
                          _controller.resetFilter();
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 2. LIST DATA
          Expanded(
            child: ValueListenableBuilder<List<LogModel>>(
              valueListenable: _controller.filteredLogsNotifier, 
              builder: (context, allLogs, child) {
                if (allLogs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 80, color: _themeColor.withValues(alpha: 0.4)),
                        const SizedBox(height: 10),
                        Text("Tidak ditemukan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textNavy)),
                      ],
                    ),
                  );
                }

                // Pagination Logic
                final totalItems = allLogs.length;
                final startIndex = _currentPage * _itemsPerPage;
                final endIndex = min(startIndex + _itemsPerPage, totalItems);
                final paginatedLogs = allLogs.sublist(startIndex, endIndex);

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        itemCount: paginatedLogs.length,
                        itemBuilder: (context, index) {
                          final realIndex = startIndex + index; 
                          return LogItemWidget(
                            log: paginatedLogs[index],
                            onTap: () => _showDetailDialog(paginatedLogs[index]), 
                            onEdit: () => _showLogDialog(log: paginatedLogs[index], index: realIndex), 
                            onDelete: () {
                              _controller.deleteLog(realIndex);
                              _showSnackBar("Catatan dihapus.", isError: true);
                            },
                          );
                        },
                      ),
                    ),

                    // Kontrol Pagination
                    if (totalItems > _itemsPerPage) 
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(onPressed: _currentPage > 0 ? () => setState(() => _currentPage--) : null, icon: const Icon(Icons.chevron_left)),
                            Text("Halaman ${_currentPage + 1}", style: TextStyle(fontWeight: FontWeight.bold, color: _textNavy)),
                            IconButton(onPressed: endIndex < totalItems ? () => setState(() => _currentPage++) : null, icon: const Icon(Icons.chevron_right)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 80),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}