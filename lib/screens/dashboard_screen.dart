
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import 'members/members_screen.dart';
import 'members/member_balance_screen.dart';
import 'meals/meals_screen.dart';
import 'meals/monthly_summary_screen.dart';
import 'expenses/expenses_screen.dart';
import 'deposits/deposits_screen.dart';
import 'deposits/my_deposits_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const Color primary = Color(0xFF2457C5);
  static const Color background = Color(0xFFF5F7FC);

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService().logout();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  String _money(dynamic value) {
    final amount = value is num ? value.toDouble() : 0.0;
    return '৳ ${amount.toStringAsFixed(2)}';
  }

  int _number(dynamic value) {
    return value is num ? value.toInt() : 0;
  }

  double _amount(dynamic value) {
    return value is num ? value.toDouble() : 0.0;
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login again.')),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172B4D),
        elevation: 0,
        scrolledUnderElevation: 1,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meal Manager',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Your group at a glance',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.hasError) {
            return _message('Unable to load user information.');
          }

          if (!userSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final userData = userSnapshot.data!.data();

          if (userData == null) {
            return _message('User profile not found.');
          }

          final name = userData['name']?.toString() ?? 'User';
          final email =
              userData['email']?.toString() ?? user.email ?? '';
          final groupId = userData['groupId']?.toString() ?? '';
          final role = userData['role']?.toString() ?? 'member';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _welcomeCard(name, email),
                const SizedBox(height: 20),

                if (groupId.isNotEmpty)
                  _groupCard(context, groupId, role)
                else
                  _message('You have not joined a meal group yet.'),

                const SizedBox(height: 24),

                _sectionTitle(
                  'Dashboard Overview',
                  'Live statistics from your group',
                ),
                const SizedBox(height: 14),

                if (groupId.isNotEmpty)
                  _liveStats(groupId)
                else
                  _message(
                    'Create or join a group to see dashboard statistics.',
                  ),

                const SizedBox(height: 26),

                _sectionTitle(
                  'Manage Your Group',
                  'Quick access to all features',
                ),
                const SizedBox(height: 14),

                _menuGrid(context),
                const SizedBox(height: 24),

                Center(
                  child: Text(
                    'Bachelor Meal Manager',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _welcomeCard(String name, String email) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2457C5),
            Color(0xFF477CE0),
            Color(0xFF6595EE),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.waving_hand_rounded,
                color: Colors.amber,
                size: 25,
              ),
              SizedBox(width: 9),
              Text(
                'WELCOME BACK',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            'Hello, $name!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.restaurant_menu_rounded,
                  color: Colors.white,
                  size: 17,
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Manage meals. Track expenses. Stay organized.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupCard(
      BuildContext context,
      String groupId,
      String role,
      ) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('meal_groups')
          .doc(groupId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message('Unable to load group information.');
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.data!.exists) {
          return _message('Group information not found.');
        }

        final data = snapshot.data!.data() ?? {};
        final groupName =
            data['groupName']?.toString() ?? 'My Group';
        final groupCode =
            data['groupCode']?.toString() ?? groupId;

        final isAdmin = role.toLowerCase() == 'admin';

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE9EDF5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'My Meal Group',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isAdmin
                          ? Colors.orange.shade50
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      role.toUpperCase(),
                      style: TextStyle(
                        color: isAdmin
                            ? Colors.orange.shade800
                            : Colors.blue.shade800,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Text(
                groupName,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B4D),
                ),
              ),
              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F6FB),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.key_rounded,
                      size: 19,
                      color: primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GROUP CODE',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          SelectableText(
                            groupCode,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy Group Code',
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: groupCode),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Group code copied!'),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Share this code with your roommates so they can join.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _liveStats(String groupId) {
    final group = FirebaseFirestore.instance
        .collection('meal_groups')
        .doc(groupId);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: group.collection('members').snapshots(),
      builder: (context, membersSnapshot) {
        if (membersSnapshot.hasError) {
          return _message('Unable to load members.');
        }

        if (!membersSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: group.collection('meals').snapshots(),
          builder: (context, mealsSnapshot) {
            if (mealsSnapshot.hasError) {
              return _message('Unable to load meals.');
            }

            if (!mealsSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: group.collection('expenses').snapshots(),
              builder: (context, expensesSnapshot) {
                if (expensesSnapshot.hasError) {
                  return _message('Unable to load expenses.');
                }

                if (!expensesSnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: group.collection('deposits').snapshots(),
                  builder: (context, depositsSnapshot) {
                    if (depositsSnapshot.hasError) {
                      return _message('Unable to load deposits.');
                    }

                    if (!depositsSnapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final members = membersSnapshot.data!.docs;
                    final meals = mealsSnapshot.data!.docs;
                    final expenses = expensesSnapshot.data!.docs;
                    final deposits = depositsSnapshot.data!.docs;

                    int totalMeals = 0;
                    int todayMeals = 0;
                    final Map<String, int> memberMeals = {};

                    for (final doc in meals) {
                      final data = doc.data();

                      final count = _number(data['breakfast']) +
                          _number(data['lunch']) +
                          _number(data['dinner']);

                      totalMeals += count;

                      final uid = data['uid']?.toString();
                      if (uid != null) {
                        memberMeals[uid] =
                            (memberMeals[uid] ?? 0) + count;
                      }

                      if (data['date']?.toString() == _todayKey()) {
                        todayMeals += count;
                      }
                    }

                    double totalExpense = 0;
                    for (final doc in expenses) {
                      totalExpense += _amount(doc.data()['amount']);
                    }

                    double totalDeposit = 0;
                    final Map<String, double> memberDeposits = {};

                    for (final doc in deposits) {
                      final data = doc.data();
                      final amount = _amount(data['amount']);
                      totalDeposit += amount;

                      final memberId = data['memberId']?.toString();
                      if (memberId != null) {
                        memberDeposits[memberId] =
                            (memberDeposits[memberId] ?? 0) + amount;
                      }
                    }

                    final mealRate = totalMeals > 0
                        ? totalExpense / totalMeals
                        : 0.0;

                    double outstandingDue = 0;

                    for (final member in members) {
                      final count = memberMeals[member.id] ?? 0;
                      final deposit = memberDeposits[member.id] ?? 0;
                      final cost = count * mealRate;

                      if (cost > deposit) {
                        outstandingDue += cost - deposit;
                      }
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.32,
                          children: [
                            _statCard(
                              'Total Members',
                              '${members.length}',
                              Icons.people_alt_rounded,
                              Colors.blue,
                            ),
                            _statCard(
                              "Today's Meals",
                              '$todayMeals',
                              Icons.restaurant_rounded,
                              Colors.orange,
                            ),
                            _statCard(
                              'Total Bazar',
                              _money(totalExpense),
                              Icons.shopping_cart_rounded,
                              Colors.green,
                            ),
                            _statCard(
                              'Meal Rate',
                              _money(mealRate),
                              Icons.calculate_rounded,
                              Colors.purple,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _sectionTitle(
                          'Quick Information',
                          'Your group financial summary',
                        ),
                        const SizedBox(height: 12),
                        _infoCard(
                          'Total Deposit',
                          _money(totalDeposit),
                          Icons.account_balance_wallet_rounded,
                          Colors.green,
                        ),
                        _infoCard(
                          'Total Expenses',
                          _money(totalExpense),
                          Icons.receipt_long_rounded,
                          Colors.deepOrange,
                        ),
                        _infoCard(
                          'Total Group Meals',
                          '$totalMeals',
                          Icons.restaurant_menu_rounded,
                          Colors.blue,
                        ),
                        _infoCard(
                          'Outstanding Due',
                          _money(outstandingDue),
                          Icons.warning_amber_rounded,
                          Colors.red,
                        ),
                        const SizedBox(height: 24),
                        _sectionTitle(
                          'Recent Activity',
                          'Latest deposits and expenses',
                        ),
                        const SizedBox(height: 12),
                        _recentActivity(expenses, deposits),
                      ],
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _statCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE9EDF5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentActivity(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> expenses,
      List<QueryDocumentSnapshot<Map<String, dynamic>>> deposits,
      ) {
    final List<Map<String, dynamic>> activities = [];

    for (final doc in expenses) {
      final data = doc.data();
      final date = data['expenseDate'];

      activities.add({
        'title': data['title']?.toString() ?? 'Expense',
        'name': data['paidByName']?.toString() ?? 'Member',
        'amount': _amount(data['amount']),
        'date': date is Timestamp ? date.toDate() : null,
        'deposit': false,
      });
    }

    for (final doc in deposits) {
      final data = doc.data();
      final date = data['depositDate'];

      activities.add({
        'title': 'Deposit',
        'name': data['memberName']?.toString() ?? 'Member',
        'amount': _amount(data['amount']),
        'date': date is Timestamp ? date.toDate() : null,
        'deposit': true,
      });
    }

    activities.sort((a, b) {
      final da = a['date'] as DateTime?;
      final db = b['date'] as DateTime?;

      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;

      return db.compareTo(da);
    });

    if (activities.isEmpty) {
      return _message('No recent activity available.');
    }

    final recentActivities = activities.take(5).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9EDF5)),
      ),
      child: Column(
        children: List.generate(recentActivities.length, (index) {
          final item = recentActivities[index];
          final isDeposit = item['deposit'] as bool;
          final date = item['date'] as DateTime?;

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isDeposit
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    child: Icon(
                      isDeposit
                          ? Icons.arrow_downward_rounded
                          : Icons.shopping_basket_rounded,
                      color: isDeposit ? Colors.green : Colors.deepOrange,
                    ),
                  ),
                  title: Text(
                    item['title'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${item['name']}'
                        '${date == null ? '' : ' • ${date.day}/${date.month}/${date.year}'}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: Text(
                    '${isDeposit ? '+' : '-'}${_money(item['amount'])}',
                    style: TextStyle(
                      color: isDeposit ? Colors.green : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (index < recentActivities.length - 1)
                const Divider(height: 1, indent: 65),
            ],
          );
        }),
      ),
    );
  }

  Widget _menuGrid(BuildContext context) {
    final items = [
      _MenuItem(
        'Daily Meals',
        'Add and manage meals',
        Icons.restaurant_menu_rounded,
        Colors.green,
        const MealsScreen(),
      ),
      _MenuItem(
        'Monthly Summary',
        'View monthly meal report',
        Icons.calendar_month_rounded,
        Colors.deepPurple,
        const MonthlySummaryScreen(),
      ),
      _MenuItem(
        'Bazar & Expenses',
        'Manage group expenses',
        Icons.shopping_cart_rounded,
        Colors.deepOrange,
        const ExpensesScreen(),
      ),
      _MenuItem(
        'Member Deposits',
        'Track all deposits',
        Icons.account_balance_wallet_rounded,
        Colors.teal,
        const DepositsScreen(),
      ),
      _MenuItem(
        'My Deposit Summary',
        'View your deposits',
        Icons.wallet_rounded,
        Colors.indigo,
        const MyDepositsScreen(),
      ),
      _MenuItem(
        'Member-wise Balance',
        'Check member balances',
        Icons.account_balance_rounded,
        Colors.blueGrey,
        const MemberBalanceScreen(),
      ),
      _MenuItem(
        'Group Members',
        'View group members',
        Icons.people_alt_rounded,
        primary,
        const MembersScreen(),
      ),
    ];

    return Column(
      children: items.map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE9EDF5)),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 5,
              ),
              onTap: () => _open(context, item.screen),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: 23,
                ),
              ),
              title: Text(
                item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                item.subtitle,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: Colors.grey,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _message(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE9EDF5)),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget screen;

  const _MenuItem(
      this.title,
      this.subtitle,
      this.icon,
      this.color,
      this.screen,
      );
}
