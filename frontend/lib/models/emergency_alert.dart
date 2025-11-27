class EmergencyAlert {
  final String id;
  final String userId;
  final String type; // e.g., "cardiac", "accident"
  final double latitude;
  final double longitude;
  final String status; // pending, in_progress, resolved
  final String timestamp;

  EmergencyAlert({
    required this.id,
    required this.userId,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.timestamp,
  });

  factory EmergencyAlert.fromMap(Map<String, dynamic> map) {
    return EmergencyAlert(
      id: map['id'],
      userId: map['userId'],
      type: map['type'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      status: map['status'],
      timestamp: map['timestamp'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'timestamp': timestamp,
    };
  }
}