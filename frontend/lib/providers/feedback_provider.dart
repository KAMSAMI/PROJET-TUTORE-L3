import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';

class FeedbackProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  final ApiService _apiService;

  FeedbackProvider({required ApiService apiService}) : _apiService = apiService;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> submitFeedback(String message, String? category) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.submitFeedback(message, category);
      await HiveService().saveFeedback(message, category);
    } catch (e) {
      _error = 'Erreur lors de l\'envoi du feedback: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}