import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance/models/user_model.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final authProvider = StateNotifierProvider<AuthNotifier, UserProfile?>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<UserProfile?> {
  final Ref _ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthNotifier(this._ref) : super(null) {
    _init();
  }

  void _init() {
    _ref.listen(authStateProvider, (previous, next) {
      next.when(
        data: (user) {
          if (user != null) {
            _fetchUserProfile(user.uid);
          } else {
            state = null;
          }
        },
        loading: () {},
        error: (_, __) => state = null,
      );
    }, fireImmediately: true);
  }

  Future<void> _fetchUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        state = UserProfile.fromFirestore(doc);
      } else {
        final fallbackUser = _ref.read(firebaseAuthProvider).currentUser;
        if (fallbackUser != null) {
          final repairProfile = UserProfile(
            id: uid,
            name: fallbackUser.displayName ?? 'New User',
            email: fallbackUser.email ?? '',
            currencyCode: 'USD',
            currencySymbol: '\$',
            createdAt: DateTime.now(),
            onboardingCompleted: false,
          );
          await _firestore.collection('users').doc(uid).set(repairProfile.toFirestore());
          state = repairProfile;
        } else {
          state = null;
        }
      }
    } catch (e) {
      state = null;
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    final credential = await _ref.read(firebaseAuthProvider).createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    if (credential.user != null) {
      final newUser = UserProfile(
        id: credential.user!.uid,
        name: name,
        email: email,
        currencyCode: 'USD',
        currencySymbol: '\$',
        createdAt: DateTime.now(),
        onboardingCompleted: false,
      );
      
      await _firestore.collection('users').doc(credential.user!.uid).set(newUser.toFirestore());
      state = newUser;
    }
  }

  Future<void> login(String email, String password) async {
    await _ref.read(firebaseAuthProvider).signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> completeOnboarding(UserProfile profile) async {
    final updatedProfile = profile.copyWith(onboardingCompleted: true);
    await _firestore.collection('users').doc(profile.id).update(updatedProfile.toFirestore());
    state = updatedProfile;
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _firestore.collection('users').doc(profile.id).update(profile.toFirestore());
    state = profile;
  }

  Future<void> logout() async {
    await _ref.read(firebaseAuthProvider).signOut();
    state = null;
  }
}
