
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/deposit_service.dart';
import 'add_deposit_screen.dart';
import 'edit_deposit_screen.dart';

class DepositsScreen extends StatelessWidget {
  const DepositsScreen({super.key});

  Future<void> _deleteDeposit(
      BuildContext context,
      DepositService service,
      String depositId,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Deposit?'),
        content: const Text(
          'Are you sure you want to delete this deposit?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await service.deleteDeposit(depositId: depositId);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deposit deleted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final DepositService depositService = DepositService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deposit History'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddDepositScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Deposit'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: depositService.getGroupDeposits(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final deposits = snapshot.data?.docs ?? [];

          if (deposits.isEmpty) {
            return const Center(
              child: Text(
                'No deposits added yet.',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          double totalDeposit = 0;
          final Map<String, double> memberDeposits = {};

          for (final doc in deposits) {
            final data = doc.data();

            final amount =
                (data['amount'] as num?)?.toDouble() ?? 0.0;

            final memberName =
                data['memberName']?.toString() ?? 'Unknown';

            totalDeposit += amount;

            memberDeposits[memberName] =
                (memberDeposits[memberName] ?? 0) + amount;
          }

          return Column(
            children: [
              // TOTAL GROUP DEPOSIT
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Total Group Deposit',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '৳ ${totalDeposit.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${deposits.length} deposit entries',
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              // MEMBER-WISE DEPOSIT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Member-wise Deposits',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...memberDeposits.entries.map((entry) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                        title: Text(entry.key),
                        trailing: Text(
                          '৳ ${entry.value.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      );
                    }),
                    const Divider(),
                  ],
                ),
              ),

              // ALL DEPOSITS
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'All Deposits',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  itemCount: deposits.length,
                  itemBuilder: (context, index) {
                    final doc = deposits[index];
                    final data = doc.data();

                    final memberName =
                        data['memberName']?.toString() ?? 'Unknown';

                    final note = data['note']?.toString() ?? '';

                    final amount =
                        (data['amount'] as num?)?.toDouble() ?? 0.0;

                    final timestamp =
                    data['depositDate'] as Timestamp?;

                    final date = timestamp?.toDate();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.shade50,
                          child: const Icon(
                            Icons.account_balance_wallet,
                            color: Colors.teal,
                          ),
                        ),
                        title: Text(
                          memberName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${note.isNotEmpty ? '$note\n' : ''}'
                              '${date != null ? DateFormat('dd MMM yyyy').format(date) : 'Date unavailable'}',
                        ),
                        isThreeLine: note.isNotEmpty,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '৳ ${amount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => EditDepositScreen(
                                          depositId: doc.id,
                                          deposit: data,
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(5),
                                    child: Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    _deleteDeposit(
                                      context,
                                      depositService,
                                      doc.id,
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(5),
                                    child: Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
