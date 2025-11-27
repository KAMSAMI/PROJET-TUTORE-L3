import 'package:cloud_firestore/cloud_firestore.dart';
class Feedback {
  final String message;
  final String? category;
  final DateTime timestamp;

  Feedback({
    required this.message,
    this.category,
    required this.timestamp,
  });

  factory Feedback.fromMap(Map<String, dynamic> map) {
    return Feedback(
      message: map['message'],
      category: map['category'],
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'category': category,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}