// File: lib/features/logbook/widgets/log_item_widget.dart
// Nama : Qlio Amanda Febriany | Nim : 241511087 | Kelas : 2C

import 'package:flutter/material.dart';
import '../models/log_model.dart';

class LogItemWidget extends StatelessWidget {
  final LogModel log;
  final VoidCallback onTap; // Untuk Mode Baca
  final VoidCallback onEdit; // Untuk Mode Edit (Pensil)
  final VoidCallback onDelete;

  // --- WARNA DINAMIS ---
  Color get _categoryColor {
    switch (log.category) {
      case 'Pribadi': return const Color(0xFFAB47BC); // Ungu
      case 'Urgent': return const Color(0xFFEF5350);  // Merah
      case 'Pekerjaan': 
      default: return const Color(0xFF1565C0);        // Biru
    }
  }
  
  IconData get _categoryIcon {
    switch (log.category) {
      case 'Pribadi': return Icons.favorite_rounded;
      case 'Urgent': return Icons.warning_rounded;
      case 'Pekerjaan': 
      default: return Icons.work_rounded;
    }
  }

  const LogItemWidget({
    super.key,
    required this.log,
    required this.onTap, // Pass parameter ini
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color themeColor = _categoryColor;

    return Dismissible(
      key: ValueKey(log.date + log.title),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) async => await _showConfirmDialog(context),
      onDismissed: (direction) => onDelete(),

      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: themeColor, width: 6)),
          boxShadow: [
            BoxShadow(
              color: Colors.blueGrey.withValues(alpha: 0.1),
              blurRadius: 10, offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap, // KLIK KARTU = BACA (READ MODE)
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // 1. IKON
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_categoryIcon, color: themeColor, size: 24),
                  ),
                  
                  const SizedBox(width: 16),

                  // 2. KONTEN
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: themeColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            log.category.toUpperCase(),
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: themeColor),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          log.title,
                          style: const TextStyle(color: Color(0xFF37474F), fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          log.description,
                          style: const TextStyle(color: Color(0xFF757575), fontSize: 13),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // 3. TOMBOL AKSI
                  Row(
                    children: [
                      // Tombol Edit (Hanya di sini bisa edit)
                      _buildActionButton(Icons.edit_rounded, themeColor, onEdit, "Edit"),
                      const SizedBox(width: 8),
                      // Tombol Hapus
                      _buildActionButton(Icons.delete_outline_rounded, const Color(0xFFE57373), () async {
                        if (await _showConfirmDialog(context) == true) onDelete();
                      }, "Hapus"),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onTap, String tooltip) {
    return Container(
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
      child: IconButton(
        icon: Icon(icon, color: color, size: 20),
        onPressed: onTap,
        tooltip: tooltip,
        constraints: const BoxConstraints(),
        padding: const EdgeInsets.all(8),
      ),
    );
  }

  Future<bool?> _showConfirmDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("Hapus Catatan?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Yakin ingin menghapus catatan ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600, foregroundColor: Colors.white),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }
}