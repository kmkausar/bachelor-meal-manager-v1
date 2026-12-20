
import 'package:flutter/material.dart';

import '../../services/balance_service.dart';

class MemberBalanceScreen extends StatefulWidget {
  const MemberBalanceScreen({super.key});

  @override
  State<MemberBalanceScreen> createState() =>
      _MemberBalanceScreenState();
}

class _MemberBalanceScreenState
    extends State<MemberBalanceScreen> {
  final BalanceService _balanceService = BalanceService();

  late Future<Map<String, dynamic>> _balanceFuture;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  void _loadBalance() {
    _balanceFuture = _balanceService.getGroupBalanceData();
  }

  Future<void> _refreshBalance() async {
    setState(() {
      _loadBalance();
    });

    await _balanceFuture;
  }

  String _money(dynamic amount) {
    final value = (amount as num?)?.toDouble() ?? 0.0;
    return '৳ ${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Member-wise Balance'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _refreshBalance,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _balanceFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data = snapshot.data!;

          final members =
          data['members'] as List<dynamic>;

          final totalMeals = data['totalMeals'] as int;
          final totalExpense =
          data['totalExpense'] as double;
          final totalDeposit =
          data['totalDeposit'] as double;
          final mealRate = data['mealRate'] as double;

          return RefreshIndicator(
            onRefresh: _refreshBalance,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // GROUP SUMMARY
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Text(
                          'Group Financial Summary',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _summaryRow(
                          'Total Meals',
                          '$totalMeals',
                          Icons.restaurant,
                        ),
                        _summaryRow(
                          'Total Expenses',
                          _money(totalExpense),
                          Icons.shopping_cart,
                        ),
                        _summaryRow(
                          'Total Deposits',
                          _money(totalDeposit),
                          Icons.account_balance_wallet,
                        ),
                        const Divider(height: 25),
                        const Text(
                          'Current Meal Rate',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _money(mealRate),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Individual Member Balances',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (members.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No group members found.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                ...members.map((member) {
                  final name =
                      member['name']?.toString() ?? 'Unknown';

                  final breakfast =
                  member['breakfast'] as int;

                  final lunch =
                  member['lunch'] as int;

                  final dinner =
                  member['dinner'] as int;

                  final memberMeals =
                  member['totalMeals'] as int;

                  final mealCost =
                  member['mealCost'] as double;

                  final deposit =
                  member['deposit'] as double;

                  final balance =
                  member['balance'] as double;

                  final isPositive = balance >= 0;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                Colors.teal.shade50,
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.teal,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                isPositive
                                    ? 'Credit'
                                    : 'Due',
                                style: TextStyle(
                                  color: isPositive
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const Divider(height: 25),

                          _detailRow(
                            'Breakfast',
                            '$breakfast',
                          ),
                          _detailRow(
                            'Lunch',
                            '$lunch',
                          ),
                          _detailRow(
                            'Dinner',
                            '$dinner',
                          ),
                          _detailRow(
                            'Total Meals',
                            '$memberMeals',
                          ),

                          const Divider(height: 25),

                          _detailRow(
                            'Meal Cost',
                            _money(mealCost),
                          ),
                          _detailRow(
                            'Total Deposit',
                            _money(deposit),
                          ),

                          const SizedBox(height: 12),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: isPositive
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  isPositive
                                      ? 'Remaining Balance'
                                      : 'Outstanding Due',
                                  style: TextStyle(
                                    color: isPositive
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _money(balance.abs()),
                                  style: TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold,
                                    color: isPositive
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _summaryRow(
      String title,
      String value,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal),
          const SizedBox(width: 10),
          Expanded(child: Text(title)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

