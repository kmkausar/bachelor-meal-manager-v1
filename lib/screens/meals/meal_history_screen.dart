
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../services/meal_service.dart';

class MealHistoryScreen extends StatelessWidget {
  MealHistoryScreen({super.key});

  final MealService _mealService = MealService();

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2457C5);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      appBar: AppBar(
        title: const Text(
          'Meal History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: _mealService.getMyMealHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final meals = snapshot.data?.docs ?? [];

          if (meals.isEmpty) {
            return const Center(
              child: Text(
                'No meal history found.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            );
          }

          int totalBreakfast = 0;
          int totalLunch = 0;
          int totalDinner = 0;

          for (final meal in meals) {
            final data = meal.data();

            totalBreakfast +=
                (data['breakfast'] as num?)?.toInt() ?? 0;

            totalLunch +=
                (data['lunch'] as num?)?.toInt() ?? 0;

            totalDinner +=
                (data['dinner'] as num?)?.toInt() ?? 0;
          }

          final grandTotal =
              totalBreakfast + totalLunch + totalDinner;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: const Color(0xFFE8F0FF),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'My Total Meal Summary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text('Breakfast: $totalBreakfast'),
                      Text('Lunch: $totalLunch'),
                      Text('Dinner: $totalDinner'),
                      const Divider(),
                      Text(
                        'Total Meals: $grandTotal',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text('Total Entries: ${meals.length}'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Previous Meal Entries',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...meals.map((meal) {
                final data = meal.data();

                final dateString =
                    data['date']?.toString() ?? '';

                DateTime? mealDate;

                try {
                  mealDate = DateTime.parse(dateString);
                } catch (_) {
                  mealDate = null;
                }

                final breakfast =
                    (data['breakfast'] as num?)?.toInt() ?? 0;

                final lunch =
                    (data['lunch'] as num?)?.toInt() ?? 0;

                final dinner =
                    (data['dinner'] as num?)?.toInt() ?? 0;

                final total =
                    (data['totalMeals'] as num?)?.toInt() ??
                        breakfast + lunch + dinner;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE8F0FF),
                      child: Icon(
                        Icons.restaurant,
                        color: primaryColor,
                      ),
                    ),
                    title: Text(
                      mealDate == null
                          ? dateString
                          : DateFormat('dd MMM yyyy')
                          .format(mealDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Breakfast: $breakfast\n'
                            'Lunch: $lunch\n'
                            'Dinner: $dinner',
                      ),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '$total',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

