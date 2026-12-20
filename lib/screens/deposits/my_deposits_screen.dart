
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/deposit_service.dart';

class MyDepositsScreen extends StatelessWidget {
  const MyDepositsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DepositService depositService = DepositService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Deposits'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: depositService.getMyDeposits(),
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

          double totalDeposit = 0;

          for (final doc in deposits) {
            final amount =
                (doc.data()['amount'] as num?)?.toDouble() ?? 0.0;
            totalDeposit += amount;
          }

          return Column(
            children: [
              // MY TOTAL DEPOSIT
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 35,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'My Total Deposit',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '৳ ${totalDeposit.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${deposits.length} deposit entries',
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              // HISTORY TITLE
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'My Deposit History',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // DEPOSIT HISTORY
              Expanded(
                child: deposits.isEmpty
                    ? const Center(
                  child: Text(
                    'You have not added any deposits yet.',
                    style: TextStyle(fontSize: 16),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: deposits.length,
                  itemBuilder: (context, index) {
                    final data = deposits[index].data();

                    final amount =
                        (data['amount'] as num?)
                            ?.toDouble() ??
                            0.0;

                    final note =
                        data['note']?.toString() ?? '';

                    final timestamp =
                    data['depositDate'] as Timestamp?;

                    final date = timestamp?.toDate();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                          Colors.teal.shade50,
                          child: const Icon(
                            Icons.wallet,
                            color: Colors.teal,
                          ),
                        ),
                        title: Text(
                          '৳ ${amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                            fontSize: 17,
                          ),
                        ),
                        subtitle: Text(
                          '${note.isNotEmpty ? '$note\n' : ''}'
                              '${date != null ? DateFormat('dd MMM yyyy').format(date) : 'Date unavailable'}',
                        ),
                        isThreeLine: note.isNotEmpty,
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

