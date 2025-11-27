class MedicalFacility {
  final String id;
  final String name;
  final String type; // hospital, clinic, pharmacy
  final String address;
  final String phone;
  final String hours; // e.g., "Mon-Fri 8-20"
  final double latitude;
  final double longitude;
  final double distance;

  MedicalFacility({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.phone,
    required this.hours,
    required this.latitude,
    required this.longitude,
    this.distance = 0.0,
  });

  factory MedicalFacility.fromMap(Map<String, dynamic> map) {
    return MedicalFacility(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      address: map['address'],
      phone: map['phone'],
      hours: map['hours'],
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'address': address,
      'phone': phone,
      'hours': hours,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}