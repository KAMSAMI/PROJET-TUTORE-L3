import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/emergency_alert.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';

class AlertProvider with ChangeNotifier {
  EmergencyAlert? _currentAlert;
  bool _isLoading = false;
  String? _error;
  final ApiService _apiService;

  AlertProvider({required ApiService apiService}) : _apiService = apiService;

  EmergencyAlert? get currentAlert => _currentAlert;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> sendAlert(String type, double latitude, double longitude) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final alertId = await _apiService.sendAlert(type, latitude, longitude);
      _currentAlert = EmergencyAlert(
        id: alertId,
        userId: _apiService.userId,
        type: type,
        latitude: latitude,
        longitude: longitude,
        status: 'pending',
        timestamp: DateTime.now().toIso8601String(),
      );
      await HiveService().saveAlert(_currentAlert!);
      await _apiService.logInteraction('alert_sent', resourceType: 'alert');
    } catch (e) {
      _error = 'Erreur lors de l\'envoi de l\'alerte: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Stream<EmergencyAlert> getAlertStatusStream(String alertId) {
    return FirebaseFirestore.instance
        .collection('alerts')
        .doc(alertId)
        .snapshots()
        .map((doc) => EmergencyAlert.fromMap(doc.data()!..['id'] = doc.id));
  }
}