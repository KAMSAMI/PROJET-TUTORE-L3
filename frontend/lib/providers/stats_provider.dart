import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';
import '../services/api_service.dart';
import '../services/hive_service.dart';

class StatsProvider with ChangeNotifier {
  Map<String, int> _clientStats = {};
  Map<String, int> _serverStats = {};
  int _totalUsers = 0;
  int _confirmedVisits = 0;
  int _alertsSent = 0;
  bool _isLoading = false;
  String? _error;

  Map<String, int> get clientStats => _clientStats;
  Map<String, int> get serverStats => _serverStats;
  int get totalUsers => _totalUsers;
  int get confirmedVisits => _confirmedVisits;
  int get alertsSent => _alertsSent;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchStats({String? period, String? type}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _clientStats = HiveService().getStats();
      final data = await ApiService(userId: '').fetchStats(period: period, type: type);
      _serverStats = data['stats'];
      _totalUsers = data['total_users'];
      _confirmedVisits = data['confirmed_visits'];
      _alertsSent = data['alerts_sent'];
    } catch (e) {
      _error = 'Erreur lors du chargement des statistiques: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String> exportStats() async {
    try {
      final combinedStats = {
        'client': _clientStats,
        'server': _serverStats,
        'total_users': _totalUsers,
        'confirmed_visits': _confirmedVisits,
        'alerts_sent': _alertsSent,
      };
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/stats.json');
      final jsonString = jsonEncode(combinedStats);
      await file.writeAsString(jsonString);
      return file.path;
    } catch (e) {
      _error = 'Erreur lors de l\'exportation des statistiques: $e';
      notifyListeners();
      rethrow;
    }
  }
}