import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../models/follow_model.dart';

/// SocialService - Service untuk fitur sosial sesuai DBML schema
/// Mengelola users (siswa), posts, dan follows dengan Firestore
class SocialService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection names sesuai DBML schema
  static const String usersCollection = 'users'; 
  static const String postsCollection = 'posts'; 
  static const String followsCollection = 'follows'; 

  // ============ USERS (SISWA) MANAGEMENT ============

  Future<void> createUser(SiswaModel user) async {
    try {
      await _firestore.collection(usersCollection).doc(user.id).set(user.toMap(serverTimestamp: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUser(SiswaModel user) async {
    try {
      await _firestore.collection(usersCollection).doc(user.id).update(user.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      final posts = await _firestore.collection(postsCollection).where('user_id', isEqualTo: userId).get();
      for (var doc in posts.docs) {
        await doc.reference.delete();
      }

      final follows = await _firestore.collection(followsCollection)
          .where('following_user_id', isEqualTo: userId)
          .get();
      for (var doc in follows.docs) {
        await doc.reference.delete();
      }

      final followed = await _firestore.collection(followsCollection)
          .where('followed_user_id', isEqualTo: userId)
          .get();
      for (var doc in followed.docs) {
        await doc.reference.delete();
      }

      await _firestore.collection(usersCollection).doc(userId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<SiswaModel?> userStream(String userId) {
    return _firestore.collection(usersCollection).doc(userId).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return SiswaModel.fromMap(snap.data() as Map<String, dynamic>, snap.id);
    });
  }

  Future<SiswaModel?> getUser(String userId) async {
    final snap = await _firestore.collection(usersCollection).doc(userId).get();
    if (!snap.exists || snap.data() == null) return null;
    return SiswaModel.fromMap(snap.data() as Map<String, dynamic>, snap.id);
  }

  Stream<List<SiswaModel>> usersStream() {
    return _firestore.collection(usersCollection)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              return SiswaModel.fromMap(d.data() as Map<String, dynamic>, d.id);
            }).toList());
  }

  // ============ POSTS MANAGEMENT ============

  Future<String> createPost(PostModel post) async {
    try {
      final docRef = post.id.isNotEmpty
          ? _firestore.collection(postsCollection).doc(post.id)
          : _firestore.collection(postsCollection).doc();
      await docRef.set(post.toMap(serverTimestamp: true));
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePost(PostModel post) async {
    try {
      await _firestore.collection(postsCollection).doc(post.id).update(post.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection(postsCollection).doc(postId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<PostModel>> postsStream({
    String? userId,
    String? status,
    int? limit,
  }) {
    Query query = _firestore.collection(postsCollection)
        .orderBy('created_at', descending: true);

    if (userId != null) {
      query = query.where('user_id', isEqualTo: userId);
    }
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map((snap) {
      return snap.docs.map((d) {
        return PostModel.fromMap(d.data() as Map<String, dynamic>, d.id);
      }).toList();
    });
  }

  Future<PostModel?> getPost(String postId) async {
    final snap = await _firestore.collection(postsCollection).doc(postId).get();
    if (!snap.exists || snap.data() == null) return null;
    return PostModel.fromMap(snap.data() as Map<String, dynamic>, snap.id);
  }

  Stream<List<PostModel>> timelineStream(String userId, {int? limit}) {
    return _firestore.collection(followsCollection)
        .where('following_user_id', isEqualTo: userId)
        .snapshots()
        .asyncMap((followSnap) async {
          final followedIds = followSnap.docs.map((d) => d['followed_user_id'] as String).toList();
          if (followedIds.isEmpty) return [];

          Query query = _firestore.collection(postsCollection)
              .where('user_id', whereIn: followedIds)
              .where('status', isEqualTo: 'published')
              .orderBy('created_at', descending: true);

          if (limit != null) {
            query = query.limit(limit);
          }

          final postsSnap = await query.get();
          return postsSnap.docs.map((d) {
            return PostModel.fromMap(d.data() as Map<String, dynamic>, d.id);
          }).toList();
        });
  }

  // ============ FOLLOWS MANAGEMENT ============

  Future<void> followUser(String followerId, String followedId) async {
    if (followerId == followedId) return; 

    final docId = '${followerId}_${followedId}';
    final docRef = _firestore.collection(followsCollection).doc(docId);
    final snap = await docRef.get();
    if (snap.exists) return; 

    await docRef.set({
      'following_user_id': followerId,
      'followed_user_id': followedId,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unfollowUser(String followerId, String followedId) async {
    final docId = '${followerId}_${followedId}';
    await _firestore.collection(followsCollection).doc(docId).delete();
  }

  Future<bool> isFollowing(String followerId, String followedId) async {
    final docId = '${followerId}_${followedId}';
    final doc = await _firestore.collection(followsCollection).doc(docId).get();
    return doc.exists;
  }

  Stream<int> followersCountStream(String userId) {
    return _firestore
        .collection(followsCollection)
        .where('followed_user_id', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  Stream<int> followingCountStream(String userId) {
    return _firestore
        .collection(followsCollection)
        .where('following_user_id', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  Future<List<SiswaModel>> getFollowers(String userId) async {
    final snap = await _firestore
        .collection(followsCollection)
        .where('followed_user_id', isEqualTo: userId)
        .get();

    final followerIds = snap.docs.map((d) => d['following_user_id'] as String).toList();
    if (followerIds.isEmpty) return [];

    final usersSnap = await _firestore.collection(usersCollection)
        .where(FieldPath.documentId, whereIn: followerIds)
        .get();

    return usersSnap.docs.map((d) {
      return SiswaModel.fromMap(d.data() as Map<String, dynamic>, d.id);
    }).toList();
  }
//  hai updil
  Future<List<SiswaModel>> getFollowing(String userId) async {
    final snap = await _firestore
        .collection(followsCollection)
        .where('following_user_id', isEqualTo: userId)
        .get();

    final followingIds = snap.docs.map((d) => d['followed_user_id'] as String).toList();
    if (followingIds.isEmpty) return [];

    final usersSnap = await _firestore.collection(usersCollection)
        .where(FieldPath.documentId, whereIn: followingIds)
        .get();

    return usersSnap.docs.map((d) {
      return SiswaModel.fromMap(d.data() as Map<String, dynamic>, d.id);
    }).toList();
  }

  // ============ UTILITY METHODS ============

  Future<List<SiswaModel>> searchUsers(String query, {int limit = 10}) async {
    final snap = await _firestore.collection(usersCollection)
        .where('username', isGreaterThanOrEqualTo: query)
        .where('username', isLessThan: query + 'z')
        .limit(limit)
        .get();

    return snap.docs.map((d) {
      return SiswaModel.fromMap(d.data() as Map<String, dynamic>, d.id);
    }).toList();
  }

  Future<Map<String, int>> getUserStats(String userId) async {
    final postsCount = await _firestore.collection(postsCollection)
        .where('user_id', isEqualTo: userId)
        .count()
        .get()
        .then((res) => res.count ?? 0);

    final followersCount = await _firestore.collection(followsCollection)
        .where('followed_user_id', isEqualTo: userId)
        .count()
        .get()
        .then((res) => res.count ?? 0);

    final followingCount = await _firestore.collection(followsCollection)
        .where('following_user_id', isEqualTo: userId)
        .count()
        .get()
        .then((res) => res.count ?? 0);

    return {
      'posts': postsCount,
      'followers': followersCount,
      'following': followingCount,
    };
  }
}