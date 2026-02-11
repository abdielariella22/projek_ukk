import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String title;
  final String body;
  final String userId; // sesuai DBML: user_id
  final String status;
  final DateTime? createdAt;

  PostModel({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    this.status = 'published',
    this.createdAt,
  });

  // Factory constructor dari DBML schema
  factory PostModel.fromMap(Map<String, dynamic> map, String id) {
    Timestamp? ts = map['created_at'] as Timestamp?;
    return PostModel(
      id: id,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      userId: map['user_id'] ?? map['idSiswa'] ?? '', // backward compatibility
      status: map['status'] ?? 'published',
      createdAt: ts?.toDate(),
    );
  }

  // Convert ke Map sesuai DBML schema
  Map<String, dynamic> toMap({bool serverTimestamp = false}) {
    final map = <String, dynamic>{
      'title': title,
      'body': body,
      'user_id': userId, // sesuai DBML
      'status': status,
    };
    if (serverTimestamp) {
      map['created_at'] = FieldValue.serverTimestamp(); // sesuai DBML
    } else if (createdAt != null) {
      map['created_at'] = Timestamp.fromDate(createdAt!);
    }
    return map;
  }

  // Copy with untuk update
  PostModel copyWith({
    String? id,
    String? title,
    String? body,
    String? userId,
    String? status,
    DateTime? createdAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Override toString untuk debugging
  @override
  String toString() {
    return 'PostModel(id: $id, title: $title, userId: $userId, status: $status, createdAt: $createdAt)';
  }

  // Override equality
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PostModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
