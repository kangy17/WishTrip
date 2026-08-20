import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../db/database_helper.dart';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/place.dart';
import '../services/auth_storage.dart';

import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
class FirebaseDatabaseHelper {
  FirebaseDatabaseHelper._();
  static final FirebaseDatabaseHelper instance = FirebaseDatabaseHelper._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------- USERS ----------------
  Future<void> createUser(User user) async {
  final docRef = _db.collection('users').doc(); 
  await docRef.set({
    'id': docRef.id, 
    'username': user.username,
    'displayName': user.displayName,
    'passwordHash': user.passwordHash,
    'salt': user.salt,
    'avatarPath': user.avatarPath,
  });
}

  Future<User?> getUserByUsername(String username) async {
    final res = await _db
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    if (res.docs.isEmpty) return null;
    return User.fromMap(res.docs.first.data());
  }

  Future<void> updateAvatar(String userId, String avatarPath) async {
    await _db.collection('users').doc(userId).update({
      'avatarPath': avatarPath,
    });
  }
  Future<void> syncHotelsToFirebase() async {
  final db = await DatabaseHelper.instance.database;
  final hotels = await db.query('hotels');

  for (var h in hotels) {
    final docRef = FirebaseDatabaseHelper.instance._db
        .collection('hotels')
        .doc(h['id'].toString());
    await docRef.set({
      'title': h['title'],
      'city': h['city'],
      'country': h['country'],
      'main_photo': h['main_photo'] ?? "",
    }, SetOptions(merge: true));
  }
}

// ---------------- TRIP DIARY ----------------
Future<DocumentReference> addDiaryEntry({
  required String userId,
  String text = "",
  String imagePath = "",
  required DateTime date,
}) async {
  final docRef = _db.collection('trip_diary').doc();
  await docRef.set({
    'id': docRef.id,
    'userId': userId,
    'text': text,
    'imagePath': imagePath,
    'date': date.toIso8601String(),
  });
  return docRef;
}

Future<List<Map<String, dynamic>>> getDiaryEntries(String userId) async {
  final snapshot = await _db
      .collection('trip_diary')
      .where('userId', isEqualTo: userId)
      .orderBy('date', descending: true)
      .get();

  return snapshot.docs.map((doc) => {
    'id': doc.id,
    'userId': doc['userId'],
    'text': doc['text'],
    'image': doc['imagePath']?.isNotEmpty == true ? File(doc['imagePath']) : null,
    'date': DateTime.parse(doc['date']),
  }).toList();
}

Future<void> deleteDiaryEntry(String diaryId) async {
  await _db.collection('trip_diary').doc(diaryId).delete();
}

  // ---------------- REVIEWS ----------------
  Future<DocumentReference> addHotelReview({
  required int hotelId,
  required String userId, 
  required String username,
  String? avatar,
  required int rating,
  required String review,
}) async {
  final docRef = await _db.collection('hotel_reviews').add({
  'hotelId': hotelId.toString(),
  'userId': userId.toString(),
  'username': username.isNotEmpty ? username : "Unknown",
  'avatar': avatar ?? "",
  'rating': rating.toString(),
  'review': review.isNotEmpty ? review : "",
  'createdAt': DateTime.now().toIso8601String(),
});
print("Added review doc: ${docRef.id}");


  return docRef;
}

  Future<void> addReviewPhoto(String reviewId, String photoPath) async {
    await _db
        .collection('hotel_reviews')
        .doc(reviewId)
        .collection('photos')
        .add({
      'photo': photoPath,
    });
  }

  Future<void> deleteReviewFromFirebase(String reviewId) async {
  final reviewRef = _db.collection('hotel_reviews').doc(reviewId);

  final photosSnap = await reviewRef.collection('photos').get();
  for (var doc in photosSnap.docs) {
    await doc.reference.delete();
  }

  await reviewRef.delete();
}
Future<List<Map<String, dynamic>>> getHotelReviews(int hotelId) async {
  final snapshot = await _db
      .collection('hotel_reviews')
      .where('hotelId', isEqualTo: hotelId.toString())
      .orderBy('createdAt', descending: true)
      .get();

  List<Map<String, dynamic>> result = [];

  for (var doc in snapshot.docs) {
    final photosSnap = await doc.reference.collection('photos').get();
    final photos = photosSnap.docs.map((e) => e['photo'] as String).toList();

    result.add({
      'id': doc.id,
      'user_id': doc['userId'],
      'username': doc['username'],
      'avatar': doc['avatar'],
      'rating': int.parse(doc['rating']),
      'review': doc['review'],
      'created_at': doc['createdAt'],
      'photos': photos,
    });
  }
  return result;
}
}

