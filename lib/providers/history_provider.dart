import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class HistoryProvider extends ChangeNotifier {
  List<String> history = [];

  HistoryProvider() {
    _load();
  }

  Future<void> _load() async {
    history = await StorageService.loadHistory();
    notifyListeners();
  }

  Future<void> add(String item) async {
    history.insert(0, item);
    if (history.length > 50) history = history.sublist(0,50);
    await StorageService.saveHistory(history);
    notifyListeners();
  }

  Future<void> clear() async {
    history.clear();
    await StorageService.saveHistory(history);
    notifyListeners();
  }
}
