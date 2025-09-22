import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:client_leger/models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // check if pseudonym is already taken
  Future<bool> isPseudonymTaken(String pseudonym) async {
    final query = await _db
        .collection('users')
        .where('username', isEqualTo: pseudonym)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  // sign in with email & password
  Future signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // register with email & password
  Future registerWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future registerUser({
    required String email,
    required String password,
    required String pseudonym,
    required String avatar,
  }) async {
    try {
      // check username uniqueness
      bool taken = await isPseudonymTaken(pseudonym);
      if (taken) {
        throw Exception("Pseudonyme déjà utilisé");
      }
      // Create Firebase Auth user
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      // Store extra data in Firestore
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
        'email': email,
        'username': pseudonym,
        'avatarURL': avatar,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // sign out
  Future signOut() async {
    try {
      return await _auth.signOut();
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // --- User profile getters (centralized) ---
  String? get currentUserId => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>>? get _currentUserDocRef {
    final uid = currentUserId;
    if (uid == null) return null;
    return _db.collection('users').doc(uid);
  }

  // Stream of the current user's profile document as a strongly-typed model
  Stream<UserProfile?> currentUserProfileStream() {
    final ref = _currentUserDocRef;
    if (ref == null) return const Stream<UserProfile?>.empty();
    return ref.snapshots().map(
      (snap) => UserProfile.fromMap(ref.id, snap.data()),
    );
  }

  // One-shot fetch of the current user's profile
  Future<UserProfile?> getCurrentUserProfile() async {
    final ref = _currentUserDocRef;
    if (ref == null) return null;
    final doc = await ref.get();
    return UserProfile.fromMap(ref.id, doc.data());
  }

  // Convenience helpers
  Stream<String?> currentUsernameStream() =>
      currentUserProfileStream().map((p) => p?.username);

  Stream<String?> currentAvatarURLStream() =>
      currentUserProfileStream().map((p) => p?.avatarURL);
}
