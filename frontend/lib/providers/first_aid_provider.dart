import 'package:flutter/material.dart';
import '../models/first_aid_instruction.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';

class FirstAidProvider with ChangeNotifier {
  List<FirstAidInstruction> _instructions = [];
  bool _isLoading = false;
  String? _error;
  String? _filterCategory;
  final ApiService _apiService;

  FirstAidProvider({required ApiService apiService}) : _apiService = apiService;

  List<FirstAidInstruction> get instructions {
    if (_filterCategory == null) return _instructions;
    return _instructions.where((inst) => inst.category == _filterCategory).toList();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchInstructions() async {
    _isLoading = true;
    notifyListeners();

    try {
      final insts = await _apiService.fetchFirstAidInstructions();
      _instructions = insts;
      await HiveService().cacheFirstAidInstructions(insts);
      _error = null;
    } catch (e) {
      _instructions = HiveService().getCachedFirstAidInstructions();
      _error = _instructions.isEmpty ? 'Erreur lors du chargement des instructions: $e' : null;
    }

    _isLoading = false;
    notifyListeners();
  }

  void filterByCategory(String? category) {
    _filterCategory = category;
    notifyListeners();
  }

  Future<void> logInteraction({String? resourceId}) async {
    try {
      await _apiService.logInteraction('first_aid_view', resourceId: resourceId, resourceType: 'first_aid');
      await HiveService().logInteraction('first_aid_view');
    } catch (e) {
      await HiveService().logInteraction('first_aid_view');
    }
  }
}