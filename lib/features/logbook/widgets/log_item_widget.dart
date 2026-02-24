// File: lib/features/logbook/widgets/log_item_widget.dart

import 'package:flutter/material.dart';
import '../models/log_model.dart';

class LogItemWidget extends StatelessWidget {
  final LogModel log;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  // Warna Vintage (Hardcode di sini atau bisa dioper dari luar)
  final Color _darkCard = const Color(0xFF3E2723);
  final Color _accentGold = const Color(0xFFD4AF37);

  const LogItemWidget({
    super.key,
    required this.log,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _darkCard,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        // Menggunakan withValues sesuai update Flutter terbaru
        side: BorderSide(color: _accentGold.withValues(alpha: 0.5)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: _accentGold,
          child: const Icon(Icons.book, color: Colors.white),
        ),
        title: Text(
          log.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              log.description,
              style: const TextStyle(
                color: Colors.white70,
                fontFamily: 'serif',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              log.date,
              style: const TextStyle(color: Colors.white30, fontSize: 10),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueAccent),
              onPressed: onEdit, // Panggil fungsi dari luar
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: onDelete, // Panggil fungsi dari luar
            ),
          ],
        ),
      ),
    );
  }
}