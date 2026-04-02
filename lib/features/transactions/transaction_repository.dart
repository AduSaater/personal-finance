import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';

class TransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _uid;

  TransactionRepository(this._uid);

  CollectionReference<Map<String, dynamic>>? get _transactionsRef {
    if (_uid == null) return null;
    return _firestore.collection('users').doc(_uid).collection('transactions');
  }

  Future<void> addTransaction(Transaction transaction) async {
    final ref = _transactionsRef;
    if (ref == null) return;
    
    // Create a new document with an auto-generated ID, then assign it to the transaction
    final docRef = ref.doc();
    final newTx = transaction.copyWith(id: docRef.id);
    await docRef.set(newTx.toFirestore());
  }

  Stream<List<Transaction>> watchAllTransactions() {
    final ref = _transactionsRef;
    if (ref == null) return Stream.value([]);
    
    return ref.orderBy('date', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Transaction.fromFirestore(doc)).toList();
    });
  }

  Future<void> deleteTransaction(String id) async {
    final ref = _transactionsRef;
    if (ref == null) return;
    await ref.doc(id).delete();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final ref = _transactionsRef;
    if (ref == null) return;
    await ref.doc(transaction.id).update(transaction.toFirestore());
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final user = ref.watch(authStateProvider).value;
  return TransactionRepository(user?.uid);
});

final transactionsStreamProvider = StreamProvider<List<Transaction>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAllTransactions();
});
