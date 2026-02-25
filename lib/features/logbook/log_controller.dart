// Nama : Qlio Amanda Febriany | Nim : 241511087 | Kelas : 2C

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/log_model.dart';

class LogController {
  // Reactive State
  final ValueNotifier<List<LogModel>> logsNotifier = ValueNotifier([]);
  final ValueNotifier<List<LogModel>> filteredLogsNotifier = ValueNotifier([]);
  
  final String username;
  String _currentQuery = ""; 
  String _currentCategoryFilter = "Semua"; // Filter Kategori
  
  LogController(this.username) {
    loadData(); 
  }

  String get _storageKey => 'logbook_data_$username';

  // --- LOGIKA PENCARIAN & FILTER (REVISI) ---
  void searchLog({String? query, String? category}) {
    if (query != null) _currentQuery = query;
    if (category != null) _currentCategoryFilter = category;
    
    _refreshFilter();
  }

  void resetFilter() {
    _currentQuery = "";
    _currentCategoryFilter = "Semua";
    _refreshFilter();
  }

  void _refreshFilter() {
    List<LogModel> results = logsNotifier.value;

    // 1. Filter Kategori dulu
    if (_currentCategoryFilter != "Semua") {
      results = results.where((log) => log.category == _currentCategoryFilter).toList();
    }

    // 2. Filter Text (Query)
    if (_currentQuery.isNotEmpty) {
      final queryLower = _currentQuery.toLowerCase();
      results = results.where((log) {
        final titleMatch = log.title.toLowerCase().contains(queryLower);
        final descMatch = log.description.toLowerCase().contains(queryLower);
        return titleMatch || descMatch;
      }).toList();
    }

    filteredLogsNotifier.value = results;
  }

  // --- CRUD LOGIC ---

  void addLog(String title, String description, String category) {
    final newLog = LogModel(
      title: title,
      description: description,
      date: DateTime.now().toString(),
      category: category,
    );
    logsNotifier.value = [newLog, ...logsNotifier.value];
    _refreshFilter(); 
    saveToDisk();
  }

  void updateLog(int index, String newTitle, String newDesc, String newCategory) {
    // Cari object asli berdasarkan object yang ada di filtered list
    LogModel targetLog = filteredLogsNotifier.value[index];
    List<LogModel> currentLogs = List.from(logsNotifier.value);
    
    int realIndex = currentLogs.indexOf(targetLog);

    if (realIndex != -1) {
      currentLogs[realIndex] = LogModel(
        title: newTitle,
        description: newDesc,
        date: targetLog.date, 
        category: newCategory,
      );
      logsNotifier.value = currentLogs;
      _refreshFilter(); 
      saveToDisk();
    }
  }

  void deleteLog(int index) {
    LogModel targetLog = filteredLogsNotifier.value[index];
    List<LogModel> currentLogs = List.from(logsNotifier.value);
    currentLogs.remove(targetLog); 
    logsNotifier.value = currentLogs;
    _refreshFilter();
    saveToDisk();
  }

  // --- PERSISTENCE LOGIC ---
  Future<void> saveToDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> mapList = logsNotifier.value.map((e) => e.toMap()).toList();
      await prefs.setString(_storageKey, jsonEncode(mapList));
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
      _refreshFilter();
    } catch (e) {
      debugPrint("Error loading data: $e");
    }
  }
}