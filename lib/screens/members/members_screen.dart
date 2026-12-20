
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2457C5);

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Members'),
        backgroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF5F7FC),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!userSnapshot.hasData ||
              !userSnapshot.data!.exists) {
            return const Center(
              child: Text('User profile not found.'),
            );
          }

          final userData =
          userSnapshot.data!.data() as Map<String, dynamic>;

          final groupId = userData['groupId'];

          if (groupId == null || groupId.toString().isEmpty) {
            return const Center(
              child: Text('You are not in any group.'),
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('meal_groups')
                .doc(groupId)
                .collection('members')
                .orderBy('joinedAt')
                .snapshots(),
            builder: (context, memberSnapshot) {
              if (memberSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (memberSnapshot.hasError) {
                return Center(
                  child: Text(
                    'Error: ${memberSnapshot.error}',
                  ),
                );
              }

              if (!memberSnapshot.hasData ||
                  memberSnapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text('No members found.'),
                );
              }

              final members = memberSnapshot.data!.docs;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Total Members: ${members.length}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member =
                        members[index].data()
                        as Map<String, dynamic>;

                        final name =
                            member['name'] ?? 'Unknown Member';

                        final email =
                            member['email'] ?? '';

                        final role =
                            member['role'] ?? 'member';

                        final isAdmin = role == 'admin';

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                              primaryColor.withAlpha(25),
                              child: const Icon(
                                Icons.person,
                                color: primaryColor,
                              ),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(email),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isAdmin
                                    ? Colors.orange.withAlpha(30)
                                    : Colors.green.withAlpha(30),
                                borderRadius:
                                BorderRadius.circular(20),
                              ),
                              child: Text(
                                isAdmin ? 'ADMIN' : 'MEMBER',
                                style: TextStyle(
                                  color: isAdmin
                                      ? Colors.orange.shade800
                                      : Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

