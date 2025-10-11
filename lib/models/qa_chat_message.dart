import 'package:cloud_firestore/cloud_firestore.dart';

class QAChatMessage {
  final String id;
  final String subjectId;
  final String senderId;
  final String message;
  final DateTime timestamp;

  QAChatMessage({
    required this.id,
    required this.subjectId,
    required this.senderId,
    required this.message,
    required this.timestamp,
  });

  factory QAChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QAChatMessage(
      id: doc.id,
      subjectId: data['subjectId'] ?? '',
      senderId: data['senderId'] ?? '',
      message: data['message'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'subjectId': subjectId,
      'senderId': senderId,
      'message': message,
      'timestamp': timestamp,
    };
  }
}
