import 'package:flutter/material.dart';
import '../models/scan_history.dart';
import '../services/firebase_service.dart';

class HistoryProvider extends ChangeNotifier {
  final _service = FirebaseService();
  List<ScanHistory> _history = [];
  bool _loading = false;

  List<ScanHistory> get history => _history;
  bool get loading => _loading;

  Future<void> loadHistory() async {
    _loading = true;
    notifyListeners();
    try {
      _history = await _service.getHistory();
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<void> saveScan(ScanHistory scan) async {
    await _service.saveScan(scan);
    await loadHistory();
  }

  Future<void> deleteScan(String id) async {
    await _service.deleteScan(id);
    _history.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}