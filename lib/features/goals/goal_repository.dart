import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance/models/goal_model.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';

class GoalRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _uid;

  GoalRepository(this._uid);

  CollectionReference<Map<String, dynamic>>? get _goalsRef {
    if (_uid == null) return null;
    return _firestore.collection('users').doc(_uid).collection('goals');
  }

  Future<void> addGoal(Goal goal) async {
    final ref = _goalsRef;
    if (ref == null) return;
    
    final docRef = ref.doc();
    final newGoal = goal.copyWith(id: docRef.id);
    await docRef.set(newGoal.toFirestore());
  }

  Stream<List<Goal>> watchAllGoals() {
    final ref = _goalsRef;
    if (ref == null) return Stream.value([]);
    
    return ref.orderBy('targetDate').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Goal.fromFirestore(doc)).toList();
    });
  }

  Future<void> updateGoal(Goal goal) async {
    final ref = _goalsRef;
    if (ref == null) return;
    await ref.doc(goal.id).update(goal.toFirestore());
  }

  Future<void> deleteGoal(String id) async {
    final ref = _goalsRef;
    if (ref == null) return;
    await ref.doc(id).delete();
  }
}

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  final user = ref.watch(authStateProvider).value;
  return GoalRepository(user?.uid);
});

final goalsStreamProvider = StreamProvider<List<Goal>>((ref) {
  return ref.watch(goalRepositoryProvider).watchAllGoals();
});
