import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/user_profile.dart';

/// Firebase Authentication (Email + Password ONLY) and `users/{uid}` storage.
///
/// Strict 0 € / SideStore compliance:
/// NO anonymous auth, NO Sign in with Apple, NO iCloud.
class AuthRepository {
  AuthRepository({this._auth, this._firestore});

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _firebaseAuth.signOut();

  Future<UserProfile?> fetchProfile(String uid) async {
    final docRef = _db.collection('users').doc(uid);
    DocumentSnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await docRef.get(const GetOptions(source: Source.cache));
      if (!snapshot.exists) {
        snapshot = await docRef.get();
      }
    } catch (_) {
      snapshot = await docRef.get();
    }
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return UserProfile.fromJson(data.map(MapEntry.new));
  }

  Future<void> saveProfile(UserProfile profile) {
    final docRef = _db.collection('users').doc(profile.uid);
    return docRef.set(profile.toJson(), SetOptions(merge: true));
  }

  Future<void> incrementBasicFitVisit(String uid) {
    return _db.collection('users').doc(uid).set({
      'basicFitVisits': FieldValue.increment(1),
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }
}

class FirebaseReadyNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setReady(bool value) => state = value;
}

/// Whether Firebase initialized cleanly at runtime (false in unit/widget tests
/// or before native config is active).
final firebaseReadyProvider = NotifierProvider<FirebaseReadyNotifier, bool>(
  FirebaseReadyNotifier.new,
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authUserProvider = StreamProvider<User?>((ref) {
  final ready = ref.watch(firebaseReadyProvider);
  if (!ready) return Stream.value(null);
  return ref.watch(authRepositoryProvider).authStateChanges();
});

class CurrentProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final ready = ref.watch(firebaseReadyProvider);
    if (!ready) return null;
    final user = ref.watch(authUserProvider).value;
    if (user == null) return null;
    try {
      return await ref.read(authRepositoryProvider).fetchProfile(user.uid);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    state = AsyncData(profile);
    if (ref.read(firebaseReadyProvider)) {
      await ref.read(authRepositoryProvider).saveProfile(profile);
    }
  }

  void setLocalDemoProfile(UserProfile? profile) {
    state = AsyncData(profile);
  }
}

final currentProfileProvider =
    AsyncNotifierProvider<CurrentProfileNotifier, UserProfile?>(
      CurrentProfileNotifier.new,
    );
