
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DepositService {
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

  // ADD NEW DEPOSIT
  Future<void> addDeposit({
    required double amount,
    required DateTime depositDate,
    String note = '',
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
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
        .collection('deposits')
        .add({
      'memberId': user.uid,
      'memberName': userName,
      'amount': amount,
      'note': note.trim(),
      'depositDate': Timestamp.fromDate(depositDate),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE DEPOSIT
  Future<void> updateDeposit({
    required String depositId,
    required double amount,
    required DateTime depositDate,
    String note = '',
  }) async {
    if (amount <= 0) {
      throw Exception('Amount must be greater than zero.');
    }

    final groupId = await getGroupId();

    await _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('deposits')
        .doc(depositId)
        .update({
      'amount': amount,
      'note': note.trim(),
      'depositDate': Timestamp.fromDate(depositDate),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE DEPOSIT
  Future<void> deleteDeposit({
    required String depositId,
  }) async {
    final groupId = await getGroupId();

    await _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('deposits')
        .doc(depositId)
        .delete();
  }

  // GET GROUP DEPOSIT HISTORY
  Stream<QuerySnapshot<Map<String, dynamic>>> getGroupDeposits() async* {
    final groupId = await getGroupId();

    yield* _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('deposits')
        .orderBy('depositDate', descending: true)
        .snapshots();
  }

  // GET CURRENT MEMBER DEPOSITS
  Stream<QuerySnapshot<Map<String, dynamic>>> getMyDeposits() async* {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final groupId = await getGroupId();

    yield* _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('deposits')
        .where('memberId', isEqualTo: user.uid)
        .orderBy('depositDate', descending: true)
        .snapshots();
  }
}
