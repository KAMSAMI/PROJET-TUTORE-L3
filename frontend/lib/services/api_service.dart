import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../models/medical_facility.dart';
import '../models/first_aid_instruction.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5000'; // Remplace par ton URL Cloud Functions
  final String userId;

  ApiService({required this.userId});

  Future<List<MedicalFacility>> fetchMedicalFacilities() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/facilities')).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MedicalFacility.fromMap(json)).toList();
      } else {
        throw Exception('Failed to load facilities');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<FirstAidInstruction>> fetchFirstAidInstructions() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/firstaid')).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => FirstAidInstruction.fromMap(json)).toList();
      } else {
        throw Exception('Failed to load instructions');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> submitFeedback(String message, String? category) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/feedback'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': message, 'category': category}),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode != 201) {
        throw Exception('Failed to submit feedback');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> logInteraction(String type, {String? resourceId, required String resourceType}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/interactions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'type': type,
          'user_id': userId,
          'resource_id': resourceId,
          'resource_type': resourceType,
        }),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode != 201) {
        throw Exception('Failed to log');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> confirmVisit(String facilityId, double latitude, double longitude) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/visit-confirmations'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'facility_id': facilityId,
          'latitude': latitude,
          'longitude': longitude,
        }),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode != 201) {
        throw Exception('Failed to confirm');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<String> sendAlert(String type, double latitude, double longitude) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/alerts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'type': type,
          'latitude': latitude,
          'longitude': longitude,
        }),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 201) {
        return jsonDecode(response.body)['id'];
      } else {
        throw Exception('Failed to send alert');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> fetchStats({String? period, String? type}) async {
    try {
      final params = <String, String>{};
      if (period != null && period != 'all') params['period'] = period;
      if (type != null && type != 'all') params['type'] = type;

      final uri = Uri.parse('$baseUrl/stats').replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'stats': Map<String, int>.from(data['stats']),
          'total_users': data['total_users'],
          'confirmed_visits': data['confirmed_visits'],
          'alerts_sent': data['alerts_sent'],
        };
      } else {
        throw Exception('Failed to load stats');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}