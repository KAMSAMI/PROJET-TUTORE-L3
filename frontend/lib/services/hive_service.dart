import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';
import '../models/medical_facility.dart';
import '../models/first_aid_instruction.dart';
import '../models/emergency_alert.dart';

class HiveService {
  static const String facilitiesBox = 'medical_facilities';
  static const String firstAidBox = 'first_aid_instructions';
  static const String statsBox = 'stats';
  static const String feedbackBox = 'feedback';
  static const String alertsBox = 'alerts';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MedicalFacilityAdapter());
    Hive.registerAdapter(FirstAidInstructionAdapter());
    Hive.registerAdapter(EmergencyAlertAdapter());
    await Hive.openBox(facilitiesBox);
    await Hive.openBox(firstAidBox);
    await Hive.openBox(statsBox);
    await Hive.openBox(feedbackBox);
    await Hive.openBox(alertsBox);
  }

  Future<void> cacheFacilities(List<MedicalFacility> facilities) async {
    final box = Hive.box(facilitiesBox);
    await box.clear();
    await box.addAll(facilities);
  }

  List<MedicalFacility> getCachedFacilities() {
    final box = Hive.box(facilitiesBox);
    return box.values.cast<MedicalFacility>().toList();
  }

  Future<void> cacheFirstAidInstructions(List<FirstAidInstruction> insts) async {
    final box = Hive.box(firstAidBox);
    await box.clear();
    await box.addAll(insts);
  }

  List<FirstAidInstruction> getCachedFirstAidInstructions() {
    final box = Hive.box(firstAidBox);
    return box.values.cast<FirstAidInstruction>().toList();
  }

  Future<void> logInteraction(String type) async {
    final box = Hive.box(statsBox);
    int count = box.get(type, defaultValue: 0);
    await box.put(type, count + 1);
  }

  Map<String, int> getStats() {
    final box = Hive.box(statsBox);
    return {
      'facility_view': box.get('facility_view', defaultValue: 0),
      'first_aid_view': box.get('first_aid_view', defaultValue: 0),
      'alert_sent': box.get('alert_sent', defaultValue: 0),
    };
  }

  Future<void> saveFeedback(String message, String? category) async {
    final box = Hive.box(feedbackBox);
    await box.add({
      'message': message,
      'category': category,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> saveAlert(EmergencyAlert alert) async {
    final box = Hive.box(alertsBox);
    await box.put(alert.id, alert);
  }

  Future<String> exportStatsToJson() async {
    final stats = getStats();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/stats.json');
    final jsonString = jsonEncode(stats);
    await file.writeAsString(jsonString);
    return file.path;
  }
}

// Adapters
class MedicalFacilityAdapter extends TypeAdapter<MedicalFacility> {
  @override
  final int typeId = 0;

  @override
  MedicalFacility read(BinaryReader reader) {
    return MedicalFacility(
      id: reader.readString(),
      name: reader.readString(),
      type: reader.readString(),
      address: reader.readString(),
      phone: reader.readString(),
      hours: reader.readString(),
      latitude: reader.readDouble(),
      longitude: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, MedicalFacility obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.type);
    writer.writeString(obj.address);
    writer.writeString(obj.phone);
    writer.writeString(obj.hours);
    writer.writeDouble(obj.latitude);
    writer.writeDouble(obj.longitude);
  }
}

class FirstAidInstructionAdapter extends TypeAdapter<FirstAidInstruction> {
  @override
  final int typeId = 1;

  @override
  FirstAidInstruction read(BinaryReader reader) {
    return FirstAidInstruction(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      category: reader.readString(),
      imageUrl: reader.read() as String?, // accepte null
    );
  }

  @override
  void write(BinaryWriter writer, FirstAidInstruction obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeString(obj.category);
    writer.write(obj.imageUrl); // accepte null
  }
}

class EmergencyAlertAdapter extends TypeAdapter<EmergencyAlert> {
  @override
  final int typeId = 2;

  @override
  EmergencyAlert read(BinaryReader reader) {
    return EmergencyAlert(
      id: reader.readString(),
      userId: reader.readString(),
      type: reader.readString(),
      latitude: reader.readDouble(),
      longitude: reader.readDouble(),
      status: reader.readString(),
      timestamp: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, EmergencyAlert obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.userId);
    writer.writeString(obj.type);
    writer.writeDouble(obj.latitude);
    writer.writeDouble(obj.longitude);
    writer.writeString(obj.status);
    writer.writeString(obj.timestamp);
  }
}