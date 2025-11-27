import 'package:flutter/material.dart';
import '../models/medical_facility.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';

class FacilityProvider with ChangeNotifier {
  List<MedicalFacility> _facilities = [];
  bool _isLoading = false;
  String? _error;
  String? _filterType;
  final ApiService _apiService;

  FacilityProvider({required ApiService apiService}) : _apiService = apiService;

  List<MedicalFacility> get facilities {
    if (_filterType == null) return _facilities;
    return _facilities.where((fac) => fac.type == _filterType).toList();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchFacilities() async {
    _isLoading = true;
    notifyListeners();

    try {
      final places = await _apiService.fetchMedicalFacilities();
      _facilities = places;
      await HiveService().cacheFacilities(places);
      _error = null;
    } catch (e) {
      _facilities = HiveService().getCachedFacilities();
      _error = _facilities.isEmpty ? 'Erreur lors du chargement des établissements: $e' : null;
    }

    _isLoading = false;
    notifyListeners();
  }

  void filterByType(String? type) {
    _filterType = type;
    notifyListeners();
  }

  Future<void> logInteraction(String? resourceId) async {
    try {
      await _apiService.logInteraction('facility_view', resourceId: resourceId, resourceType: 'facility');
      await HiveService().logInteraction('facility_view');
    } catch (e) {
      await HiveService().logInteraction('facility_view');
    }
  }

  Future<void> confirmVisit(String facilityId, double latitude, double longitude) async {
    try {
      await _apiService.confirmVisit(facilityId, latitude, longitude);
      notifyListeners();
    } catch (e) {
      _error = 'Erreur lors de la confirmation de la visite: $e';
      notifyListeners();
    }
  }
}