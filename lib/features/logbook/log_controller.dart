import 'dart:convert';
import 'package:flutter/foundation.dart'; // Untuk debugPrint
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/log_model.dart';

class LogController {
  // 1. Reactive State
  final ValueNotifier<List<LogModel>> logsNotifier = ValueNotifier([]);
  final String username;
  
  // Constructor
  LogController(this.username) {
    loadData(); 
  }

  String get _storageKey => 'logbook_data_$username';

  // --- CRUD LOGIC ---

  void addLog(String title, String description) {
    final newLog = LogModel(
      title: title,
      description: description,
      date: DateTime.now().toString(),
    );

    logsNotifier.value = [newLog, ...logsNotifier.value];
    saveToDisk();
  }

  void updateLog(int index, String newTitle, String newDesc) {
    final currentLogs = List<LogModel>.from(logsNotifier.value);
    final oldLog = currentLogs[index];
    currentLogs[index] = LogModel(
      title: newTitle,
      description: newDesc,
      date: oldLog.date, 
    );
    logsNotifier.value = currentLogs;
    saveToDisk();
  }

  void deleteLog(int index) {
    final currentLogs = List<LogModel>.from(logsNotifier.value);
    currentLogs.removeAt(index);
    logsNotifier.value = currentLogs;
    saveToDisk();
  }

  // --- PERSISTENCE LOGIC (CLEAN VERSION) ---

  Future<void> saveToDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> mapList = 
          logsNotifier.value.map((e) => e.toMap()).toList();
      final String jsonString = jsonEncode(mapList);
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      debugPrint("Error saving data: $e");
    }
  }

  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_storageKey);

      if (jsonString != null) {
        final List<dynamic> decodedList = jsonDecode(jsonString);
        logsNotifier.value = decodedList.map((e) => LogModel.fromMap(e)).toList();
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
    }
  }
}