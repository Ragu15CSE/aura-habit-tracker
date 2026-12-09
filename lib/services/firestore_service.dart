import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  FirebaseFirestore? get _db {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  /// Save or update user profile document
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      final db = _db;
      if (db == null || profile.id.isEmpty) return;

      final docRef = db.collection('users').doc(profile.id);
      final data = profile.toMap();
      data['updatedAt'] = FieldValue.serverTimestamp();

      await docRef.set(data, SetOptions(merge: true));
    } catch (e) {
      // Gracefully handle offline or permission errors without crashing
      // print('FirestoreService saveUserProfile error: $e');
    }
  }

  /// Retrieve user profile from Firestore
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final db = _db;
      if (db == null || userId.isEmpty) return null;

      final doc = await db.collection('users').doc(userId).get();
      if (!doc.exists || doc.data() == null) return null;

      return UserProfile.fromMap(doc.data()!, doc.id);
    } catch (e) {
      return null;
    }
  }

  /// Save or update a single habit
  Future<void> saveHabit(String userId, Habit habit) async {
    try {
      final db = _db;
      if (db == null || userId.isEmpty || habit.id.isEmpty) return;

      final docRef = db.collection('users').doc(userId).collection('habits').doc(habit.id);
      final data = habit.toMap();
      data['updatedAt'] = FieldValue.serverTimestamp();

      await docRef.set(data, SetOptions(merge: true));
    } catch (e) {
      // Gracefully handle network/offline errors
    }
  }

  /// Batch save multiple habits (e.g. after onboarding completion)
  Future<void> saveAllHabits(String userId, List<Habit> habits) async {
    try {
      final db = _db;
      if (db == null || userId.isEmpty || habits.isEmpty) return;

      final batch = db.batch();
      for (final habit in habits) {
        if (habit.id.isEmpty) continue;
        final docRef = db.collection('users').doc(userId).collection('habits').doc(habit.id);
        final data = habit.toMap();
        data['updatedAt'] = FieldValue.serverTimestamp();
        batch.set(docRef, data, SetOptions(merge: true));
      }
      await batch.commit();
    } catch (e) {
      // Fallback: try individual saves if batch fails
      for (final habit in habits) {
        await saveHabit(userId, habit);
      }
    }
  }

  /// Retrieve all active habits for a user
  Future<List<Habit>> getUserHabits(String userId) async {
    try {
      final db = _db;
      if (db == null || userId.isEmpty) return [];

      final querySnapshot = await db
          .collection('users')
          .doc(userId)
          .collection('habits')
          .get();

      if (querySnapshot.docs.isEmpty) return [];

      return querySnapshot.docs
          .map((doc) => Habit.fromMap(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Delete a habit from Firestore
  Future<void> deleteHabit(String userId, String habitId) async {
    try {
      final db = _db;
      if (db == null || userId.isEmpty || habitId.isEmpty) return;

      await db
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habitId)
          .delete();
    } catch (e) {
      // Ignore delete failures if document doesn't exist
    }
  }

  /// Quick update for user XP & Level
  Future<void> updateUserXPAndLevel(String userId, int xp, int level) async {
    try {
      final db = _db;
      if (db == null || userId.isEmpty) return;

      await db.collection('users').doc(userId).update({
        'xp': xp,
        'level': level,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }
}
