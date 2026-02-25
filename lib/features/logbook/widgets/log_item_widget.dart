// File: lib/features/logbook/widgets/log_item_widget.dart
// Nama : Qlio Amanda Febriany | Nim : 241511087 | Kelas : 2C

import 'package:flutter/material.dart';
import '../models/log_model.dart';

class LogItemWidget extends StatelessWidget {
  final LogModel log;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  // --- PALET WARNA MODERN ---
  final Color _primaryBlue = const Color(0xFF1565C0); 
  final Color _lightBlueBg = const Color(0xFFE3F2FD); 
  final Color _textNavy = const Color(0xFF37474F);    
  final Color _textGrey = const Color(0xFF757575);    
  final Color _accentTosca = const Color(0xFF009688);

  const LogItemWidget({
    super.key,
    required this.log,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(log.date + log.title),
      direction: DismissDirection.endToStart, // Geser Kanan ke Kiri
      
      // BACKGROUND MERAH (TONG SAMPAH)
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: const [
            Text("Hapus", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            SizedBox(width: 8),
            Icon(Icons.delete_forever_rounded, color: Colors.white, size: 28),
          ],
        ),
      ),
      
      // KONFIRMASI HAPUS
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text("Hapus Catatan?", style: TextStyle(fontWeight: FontWeight.bold)),
            content: const Text("Yakin ingin menghapus catatan ini?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade600,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Hapus"),
              ),
            ],
          ),
        );
      },
      
      onDismissed: (direction) => onDelete(),

      // KARTU UTAMA
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
            onTap: onEdit,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // 1. IKON BUKU
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _lightBlueBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.menu_book_rounded, color: _primaryBlue, size: 24),
                  ),
                  
                  const SizedBox(width: 16),

                  // 2. TEKS KONTEN
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.title,
                          style: TextStyle(color: _textNavy, fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          log.description,
                          style: TextStyle(color: _textGrey, fontSize: 13),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatDate(log.date),
                          style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 11),
                        ),
                      ],
                    ),
                  ),

                  // 3. TOMBOL EDIT & PETUNJUK GESER
                  Row(
                    children: [
                      // Tombol Edit (Hijau)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: _accentTosca.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(Icons.edit_rounded, color: _accentTosca, size: 20),
                          onPressed: onEdit,
                          tooltip: "Edit Catatan",
                          constraints: const BoxConstraints(), // Memperkecil padding default
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                      
                      // PETUNJUK GESER (Visual Cue)
                      // Ikon panah kecil pudar yang memberitahu user "bisa geser ke sana"
                      Icon(
                        Icons.chevron_left_rounded, 
                        color: Colors.grey.shade300, 
                        size: 24
                      ),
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

  String _formatDate(String rawDate) {
    try {
      if (rawDate.length > 16) return rawDate.substring(0, 16);
      return rawDate;
    } catch (e) {
      return rawDate;
    }
  }
}