
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GroupService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // CREATE GROUP
  Future<String> createGroup({
    required String groupName,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final name = groupName.trim();

    if (name.isEmpty) {
      throw Exception('Group name cannot be empty.');
    }

    final userRef =
    _firestore.collection('users').doc(user.uid);

    final groupRef =
    _firestore.collection('meal_groups').doc();

    final memberRef =
    groupRef.collection('members').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);

      if (!userSnapshot.exists) {
        throw Exception('User profile not found.');
      }

      final userData = userSnapshot.data()!;
      final existingGroupId = userData['groupId'];

      if (existingGroupId != null &&
          existingGroupId.toString().isNotEmpty) {
        throw Exception('You already belong to a group.');
      }

      transaction.set(groupRef, {
        'groupName': name,
        'adminId': user.uid,
        'groupCode': groupRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.set(memberRef, {
        'uid': user.uid,
        'name': userData['name'] ?? '',
        'email': userData['email'] ?? '',
        'role': 'admin',
        'joinedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(userRef, {
        'role': 'admin',
        'groupId': groupRef.id,
      });
    });

    return groupRef.id;
  }

  // JOIN GROUP
  Future<void> joinGroup({
    required String groupCode,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final code = groupCode.trim();

    if (code.isEmpty) {
      throw Exception('Please enter a group code.');
    }

    final userRef =
    _firestore.collection('users').doc(user.uid);

    final groupRef =
    _firestore.collection('meal_groups').doc(code);

    final memberRef =
    groupRef.collection('members').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);
      final groupSnapshot = await transaction.get(groupRef);

      if (!userSnapshot.exists) {
        throw Exception('User profile not found.');
      }

      final userData = userSnapshot.data()!;
      final existingGroupId = userData['groupId'];

      if (existingGroupId != null &&
          existingGroupId.toString().isNotEmpty) {
        throw Exception('You already belong to a group.');
      }

      if (!groupSnapshot.exists) {
        throw Exception('Invalid group code.');
      }

      transaction.set(memberRef, {
        'uid': user.uid,
        'name': userData['name'] ?? '',
        'email': userData['email'] ?? '',
        'role': 'member',
        'joinedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(userRef, {
        'role': 'member',
        'groupId': code,
      });
    });
  }
}
