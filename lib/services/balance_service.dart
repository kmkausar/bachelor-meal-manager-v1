
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BalanceService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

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

  // GET ALL GROUP DATA FOR BALANCE CALCULATION
  Future<Map<String, dynamic>> getGroupBalanceData() async {
    final groupId = await getGroupId();

    final groupRef =
    _firestore.collection('meal_groups').doc(groupId);

    final results = await Future.wait([
      groupRef.collection('members').get(),
      groupRef.collection('meals').get(),
      groupRef.collection('expenses').get(),
      groupRef.collection('deposits').get(),
    ]);

    final members = results[0].docs;
    final meals = results[1].docs;
    final expenses = results[2].docs;
    final deposits = results[3].docs;

    double totalExpense = 0;
    double totalDeposit = 0;
    int totalBreakfast = 0;
    int totalLunch = 0;
    int totalDinner = 0;

    final Map<String, Map<String, dynamic>> memberBalances = {};

    // INITIALIZE ALL MEMBERS
    for (final member in members) {
      final data = member.data();

      memberBalances[member.id] = {
        'memberId': member.id,
        'name': data['name'] ?? 'Unknown',
        'email': data['email'] ?? '',
        'breakfast': 0,
        'lunch': 0,
        'dinner': 0,
        'totalMeals': 0,
        'mealCost': 0.0,
        'deposit': 0.0,
        'balance': 0.0,
      };
    }

    // CALCULATE MEMBER-WISE MEALS
    for (final meal in meals) {
      final data = meal.data();
      final uid = data['uid']?.toString();

      if (uid == null) continue;

      memberBalances.putIfAbsent(uid, () => {
        'memberId': uid,
        'name': data['name'] ?? 'Unknown',
        'email': '',
        'breakfast': 0,
        'lunch': 0,
        'dinner': 0,
        'totalMeals': 0,
        'mealCost': 0.0,
        'deposit': 0.0,
        'balance': 0.0,
      });

      final breakfast =
          (data['breakfast'] as num?)?.toInt() ?? 0;
      final lunch =
          (data['lunch'] as num?)?.toInt() ?? 0;
      final dinner =
          (data['dinner'] as num?)?.toInt() ?? 0;

      memberBalances[uid]!['breakfast'] += breakfast;
      memberBalances[uid]!['lunch'] += lunch;
      memberBalances[uid]!['dinner'] += dinner;
      memberBalances[uid]!['totalMeals'] +=
          breakfast + lunch + dinner;

      totalBreakfast += breakfast;
      totalLunch += lunch;
      totalDinner += dinner;
    }

    // CALCULATE TOTAL GROUP EXPENSE
    for (final expense in expenses) {
      final amount =
          (expense.data()['amount'] as num?)?.toDouble() ?? 0.0;

      totalExpense += amount;
    }

    // CALCULATE TOTAL GROUP DEPOSIT
    for (final deposit in deposits) {
      final data = deposit.data();
      final amount =
          (data['amount'] as num?)?.toDouble() ?? 0.0;

      final memberId = data['memberId']?.toString();

      totalDeposit += amount;

      if (memberId == null) continue;

      memberBalances.putIfAbsent(memberId, () => {
        'memberId': memberId,
        'name': data['memberName'] ?? 'Unknown',
        'email': '',
        'breakfast': 0,
        'lunch': 0,
        'dinner': 0,
        'totalMeals': 0,
        'mealCost': 0.0,
        'deposit': 0.0,
        'balance': 0.0,
      });

      memberBalances[memberId]!['deposit'] += amount;
    }

    final totalMeals =
        totalBreakfast + totalLunch + totalDinner;

    final mealRate =
    totalMeals > 0 ? totalExpense / totalMeals : 0.0;

    // CALCULATE INDIVIDUAL MEAL COST AND BALANCE
    for (final member in memberBalances.values) {
      final memberMeals =
      (member['totalMeals'] as num).toInt();

      final memberDeposit =
      (member['deposit'] as num).toDouble();

      final mealCost = memberMeals * mealRate;

      member['mealCost'] = mealCost;
      member['balance'] = memberDeposit - mealCost;
    }

    return {
      'members': memberBalances.values.toList(),
      'totalBreakfast': totalBreakfast,
      'totalLunch': totalLunch,
      'totalDinner': totalDinner,
      'totalMeals': totalMeals,
      'totalExpense': totalExpense,
      'totalDeposit': totalDeposit,
      'mealRate': mealRate,
    };
  }
}

