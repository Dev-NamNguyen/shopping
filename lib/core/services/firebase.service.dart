import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
// import 'package:firebase_auth/firebase_auth.dart'; // TEMPORARILY DISABLED - causing iOS build issues
// import 'package:cloud_firestore/cloud_firestore.dart' as firestore; // REMOVED: Using API-only approach

class FirebaseService {
  // Singleton instance
  static final FirebaseService _instance = FirebaseService._internal();

  factory FirebaseService() => _instance;

  FirebaseService._internal();

  // Firebase instances
  // final FirebaseAuth _auth = FirebaseAuth.instance; // TEMPORARILY DISABLED - causing iOS build issues
  // final firestore.FirebaseFirestore _firestore = firestore.FirebaseFirestore.instance; // REMOVED: Using API-only approach

  // === Firebase Initialization ===
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      if (kDebugMode) {
        print('✅ Firebase Core initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Firebase Core initialization failed: $e');
        print('📱 App will continue without Firebase features');
      }
      // Don't throw error, let app continue
    }
  }

  // === Firebase Auth - TEMPORARILY DISABLED ===
  // NOTE: Firebase Auth causing iOS build issues - temporarily disabled

  /*
  /// Get current Firebase user
  User? get currentUser => _auth.currentUser;

  /// Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  /// Sign in anonymously
  Future<User?> signInAnonymously() async {
    if (!isLoggedIn) {
      final result = await _auth.signInAnonymously();
      return result.user;
    }
    return _auth.currentUser;
  }

  /// Sign out user
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Sign in with email/password
  Future<UserCredential> signInWithEmail(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Register with email/password
  Future<UserCredential> registerWithEmail(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
        email: email, password: password);
  }
  */

  // === Firestore Methods - COMMENTED OUT ===
  // NOTE: All Firestore methods disabled - using API-only approach for data storage

  /*
  /// Read document from Firestore
  Future<firestore.DocumentSnapshot<Map<String, dynamic>>> getDocument({
    required String collection,
    required String docId,
  }) {
    return _firestore.collection(collection).doc(docId).get();
  }

  /// Write (set) document to Firestore
  Future<void> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
    bool merge = true,
  }) {
    return _firestore
        .collection(collection)
        .doc(docId)
        .set(data, firestore.SetOptions(merge: merge));
  }

  /// Update document in Firestore
  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) {
    return _firestore.collection(collection).doc(docId).update(data);
  }

  /// Delete document from Firestore
  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) {
    return _firestore.collection(collection).doc(docId).delete();
  }

  /// Read collection snapshot
  Future<dynamic> getCollection(String collection) {
    return _firestore.collection(collection).get();
  }

  /// Add document to collection with auto ID
  Future<dynamic> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  }) {
    return _firestore.collection(collection).add(data);
  }
  */
}
