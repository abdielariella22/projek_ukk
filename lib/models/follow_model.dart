import 'package:cloud_firestore/cloud_firestore.dart';

class FollowModel {
  final String id; // document id
  final String followingUserId;
  final String followedUserId;
  final DateTime? createdAt;

  FollowModel({
    required this.id,
    required this.followingUserId,
    required this.followedUserId,
    this.createdAt,
  });

  factory FollowModel.fromMap(Map<String, dynamic> map, String id) {
    Timestamp? ts = map['created_at'] as Timestamp?;
    return FollowModel(
      id: id,
      followingUserId: map['following_user_id'] ?? '',
      followedUserId: map['followed_user_id'] ?? '',
      createdAt: ts?.toDate(),
    );
  }

  Map<String, dynamic> toMap({bool serverTimestamp = false}) {
    final map = <String, dynamic>{
      'following_user_id': followingUserId,
      'followed_user_id': followedUserId,
    };
    if (serverTimestamp) {
      map['created_at'] = FieldValue.serverTimestamp();
    } else if (createdAt != null) {
      map['created_at'] = Timestamp.fromDate(createdAt!);
    }
    return map;
  }
}
