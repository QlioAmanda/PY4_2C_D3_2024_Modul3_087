import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/log_model.dart';

class LogController {
  // 1. Reactive State: Menggunakan ValueNotifier agar UI otomatis update
  // Kita tidak pakai setState() manual lagi di View nanti.
  final ValueNotifier<List<LogModel>> logsNotifier = ValueNotifier([]);

  // Identitas user agar data tidak tertukar antar pengguna
  final String username;
  
  // Constructor: Langsung memuat data saat Controller dibuat
  LogController(this.username) {
    //loadData();
  }

  // Key untuk penyimpanan lokal (unik per user)
  String get _storageKey => 'logbook_data_$username';

  // --- CRUD LOGIC (Task 2) ---

  // Menambah catatan baru
  void addLog(String title, String description) {
    final newLog = LogModel(
      title: title,
      description: description,
      date: DateTime.now().toString(), // Timestamp otomatis
    );

    // Update List di RAM
    // Kita buat list baru (...) agar ValueNotifier mendeteksi perubahan
    logsNotifier.value = [newLog, ...logsNotifier.value];
    
    // Simpan ke Memori HP
    //saveToDisk();
  }

  // Mengedit catatan berdasarkan index
  void updateLog(int index, String newTitle, String newDesc) {
    final currentLogs = List<LogModel>.from(logsNotifier.value);
    
    // Update data di index tertentu (pertahankan tanggal asli)
    final oldLog = currentLogs[index];
    currentLogs[index] = LogModel(
      title: newTitle,
      description: newDesc,
      date: oldLog.date, 
    );

    logsNotifier.value = currentLogs;
    //saveToDisk();
  }

  // Menghapus catatan
  void deleteLog(int index) {
    final currentLogs = List<LogModel>.from(logsNotifier.value);
    currentLogs.removeAt(index);
    logsNotifier.value = currentLogs;
    //saveToDisk();
  }

  // --- PERSISTENCE LOGIC (Task 4) ---

  // Menyimpan data List<Object> ke format JSON String
  Future<void> saveToDisk() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Ubah List<LogModel> menjadi List<Map>
    final List<Map<String, dynamic>> mapList = 
        logsNotifier.value.map((e) => e.toMap()).toList();
    
    // 2. Ubah List<Map> menjadi String JSON
    final String jsonString = jsonEncode(mapList);

    // 3. Simpan ke HP
    await prefs.setString(_storageKey, jsonString);
  }

  // Memuat data dari HP saat aplikasi dibuka
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);

    if (jsonString != null) {
      // 1. Decode String JSON menjadi List Dynamic
      final List<dynamic> decodedList = jsonDecode(jsonString);

      // 2. Ubah kembali menjadi List<LogModel>
      logsNotifier.value = decodedList.map((e) => LogModel.fromMap(e)).toList();
    }
  }
}