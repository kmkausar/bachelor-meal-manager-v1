
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MealService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // GET CURRENT USER GROUP ID
  Future<String> getGroupId() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final userSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!userSnapshot.exists) {
      throw Exception('User profile not found.');
    }

    final groupId = userSnapshot.data()?['groupId'];

    if (groupId == null || groupId.toString().isEmpty) {
      throw Exception('You are not in any group.');
    }

    return groupId.toString();
  }

  // ADD OR UPDATE DAILY MEAL
  Future<void> saveMeal({
    required DateTime date,
    required int breakfast,
    required int lunch,
    required int dinner,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final groupId = await getGroupId();

    final userSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    final userData = userSnapshot.data();
    final userName =
        userData?['name'] ?? user.displayName ?? '';

    if (breakfast < 0 || lunch < 0 || dinner < 0) {
      throw Exception('Meal count cannot be negative.');
    }

    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final mealRef = _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('meals')
        .doc('${dateKey}_${user.uid}');

    await mealRef.set({
      'uid': user.uid,
      'name': userName,
      'date': dateKey,
      'breakfast': breakfast,
      'lunch': lunch,
      'dinner': dinner,
      'totalMeals': breakfast + lunch + dinner,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // GET CURRENT USER'S SAVED MEAL
  Future<Map<String, dynamic>?> getMyMeal({
    required DateTime date,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final groupId = await getGroupId();

    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final mealSnapshot = await _firestore
        .collection('meal_groups')
        .doc(groupId)
        .collection('meals')
        .doc('${dateKey}_${user.uid}')
        .get();

    if (!mealSnapshot.exists) {
      return null;
    }

    return mealSnapshot.data();
  }

  // GET CURRENT USER'S MEAL HISTORY
  Stream<QuerySnapshot<Map<String, dynamic>>> getMyMealHistory() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .asyncExpand((userSnapshot) {
      final groupId = userSnapshot.data()?['groupId'];

      if (groupId == null || groupId.toString().isEmpty) {
        return const Stream.empty();
      }

      return _firestore
          .collection('meal_groups')
          .doc(groupId)
          .collection('meals')
          .where('uid', isEqualTo: user.uid)
          .orderBy('date', descending: true)
          .snapshots();
    });
  }

  // GET MONTHLY MEALS OF CURRENT USER
  Stream<QuerySnapshot<Map<String, dynamic>>> getMyMonthlyMeals({
    required DateTime month,
  }) {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final startDate =
        '${month.year}-${month.month.toString().padLeft(2, '0')}-01';

    final lastDay = DateTime(
      month.year,
      month.month + 1,
      0,
    ).day;

    final endDate =
        '${month.year}-${month.month.toString().padLeft(2, '0')}-${lastDay.toString().padLeft(2, '0')}';

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .asyncExpand((userSnapshot) {
      final groupId = userSnapshot.data()?['groupId'];

      if (groupId == null || groupId.toString().isEmpty) {
        return const Stream.empty();
      }

      return _firestore
          .collection('meal_groups')
          .doc(groupId)
          .collection('meals')
          .where('uid', isEqualTo: user.uid)
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .orderBy('date', descending: true)
          .snapshots();
    });
  }

  // GET DAILY MEALS OF ALL GROUP MEMBERS
  Stream<QuerySnapshot<Map<String, dynamic>>> getDailyMeals({
    required DateTime date,
  }) {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .asyncExpand((userSnapshot) {
      final userData = userSnapshot.data();
      final groupId = userData?['groupId'];

      if (groupId == null || groupId.toString().isEmpty) {
        return const Stream.empty();
      }

      return _firestore
          .collection('meal_groups')
          .doc(groupId)
          .collection('meals')
          .where('date', isEqualTo: dateKey)
          .snapshots();
    });
  }
}
