
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // GET CURRENT USER GROUP ID
  Future<String> getGroupId() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final userDoc =
    await _firestore.collection('users').doc(user.uid).get();

    final groupId = userDoc.data()?['groupId'];

    if (groupId == null || groupId.toString().isEmpty) {
      throw Exception('You are not a member of any group.');
    }

    return groupId.toString();
  }

  // ADD NEW EXPENSE
  Future<void> addExpense({
    required String title,
    required double amount,
    required String category,
    required DateTime expenseDate,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    if (title.trim().isEmpty) {
      throw Exception('Please enter expense title.');
    }

    if (amount <= 0) {
      throw Exception('Amount must be greater than zero.');
    }

    final groupId = await getGroupId();

    final userDoc =
    await _firestore.collection('users').doc(user.uid).get();

    final userName = userDoc.data()?['name'] ?? 'Unknown';

    await _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('expenses')
        .add({
      'title': title.trim(),
      'amount': amount,
      'category': category,
      'paidBy': user.uid,
      'paidByName': userName,
      'expenseDate': Timestamp.fromDate(expenseDate),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // GET GROUP EXPENSE HISTORY
  Stream<QuerySnapshot<Map<String, dynamic>>> getGroupExpenses() async* {
    final groupId = await getGroupId();

    yield* _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('expenses')
        .orderBy('expenseDate', descending: true)
        .snapshots();
  }

  // UPDATE EXPENSE
  Future<void> updateExpense({
    required String expenseId,
    required String title,
    required double amount,
    required String category,
    required DateTime expenseDate,
  }) async {
    if (title.trim().isEmpty) {
      throw Exception('Please enter expense title.');
    }

    if (amount <= 0) {
      throw Exception('Amount must be greater than zero.');
    }

    final groupId = await getGroupId();

    await _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('expenses')
        .doc(expenseId)
        .update({
      'title': title.trim(),
      'amount': amount,
      'category': category,
      'expenseDate': Timestamp.fromDate(expenseDate),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE EXPENSE
  Future<void> deleteExpense({
    required String expenseId,
  }) async {
    final groupId = await getGroupId();

    await _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('expenses')
        .doc(expenseId)
        .delete();
  }
}
