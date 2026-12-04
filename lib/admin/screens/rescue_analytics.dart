
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color analyticsNavy = Color(0xFF243B53);
const Color analyticsTeal = Color(0xFF397D83);
const Color analyticsBackground = Color(0xFFF4F6F8);
const Color analyticsGrey = Color(0xFF7B8794);
const Color analyticsBorder = Color(0xFFE5E9ED);

class RescueAnalytics extends StatelessWidget {
  const RescueAnalytics({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('animal_reports')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Unable to load rescue analytics.'),
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final reports = snapshot.data!.docs;

        int rescued = 0;
        int recovered = 0;
        int waiting = 0;
        int active = 0;

        final now = DateTime.now();
        final monthlyRecoveries = List<int>.filled(6, 0);

        for (final doc in reports) {
          final data = doc.data();

          final status = (data['status'] ?? '')
              .toString()
              .trim()
              .toLowerCase();

          if (status == 'rescued' || status == 'recovered') {
            rescued++;
          }

          if (status == 'recovered') {
            recovered++;
          }

          if (status == 'reported') {
            waiting++;
          }

          if (status == 'assigned' ||
              status == 'on the way' ||
              status == 'treatment') {
            active++;
          }

          // Use completedAt first.
          // If it is missing, use updatedAt for older reports.
          if (status == 'recovered') {
            final completedAt = data['completedAt'];
            final updatedAt = data['updatedAt'];

            final dateValue = completedAt is Timestamp
                ? completedAt
                : updatedAt is Timestamp
                ? updatedAt
                : null;

            if (dateValue != null) {
              final date = dateValue.toDate();

              final monthDifference =
                  (now.year - date.year) * 12 +
                      now.month - date.month;

              if (monthDifference >= 0 &&
                  monthDifference < 6) {
                monthlyRecoveries[5 - monthDifference]++;
              }
            }
          }
        }

        final total = reports.length;

        final recoveryRate =
        total == 0 ? 0.0 : (recovered / total) * 100;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Rescue Statistics & Analytics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: analyticsNavy,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Live overview of animal rescue activities',
                style: TextStyle(
                  fontSize: 12,
                  color: analyticsGrey,
                ),
              ),

              const SizedBox(height: 15),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  _statCard(
                    'Total Reported',
                    total.toString(),
                    Icons.assignment_outlined,
                    analyticsTeal,
                    const Color(0xFFE8F1F1),
                  ),
                  _statCard(
                    'Animals Rescued',
                    rescued.toString(),
                    Icons.pets_outlined,
                    const Color(0xFF55769A),
                    const Color(0xFFE8EFF7),
                  ),
                  _statCard(
                    'Fully Recovered',
                    recovered.toString(),
                    Icons.favorite_outline,
                    analyticsTeal,
                    const Color(0xFFE8F1F1),
                  ),
                  _statCard(
                    'Waiting for Rescue',
                    waiting.toString(),
                    Icons.pending_actions_outlined,
                    const Color(0xFFD5A06A),
                    const Color(0xFFF5EEE5),
                  ),
                  _statCard(
                    'Active Rescues',
                    active.toString(),
                    Icons.local_hospital_outlined,
                    const Color(0xFFD46A6A),
                    const Color(0xFFF8EAEA),
                  ),
                  _statCard(
                    'Recovery Rate',
                    '${recoveryRate.toStringAsFixed(1)}%',
                    Icons.trending_up,
                    analyticsTeal,
                    const Color(0xFFE8F1F1),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              _buildMonthlyChart(monthlyRecoveries, now),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(
      String title,
      String value,
      IconData icon,
      Color color,
      Color background,
      ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: analyticsBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: analyticsNavy,
            ),
          ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: analyticsGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart(
      List<int> monthlyRecoveries,
      DateTime now,
      ) {
    final maxValue = monthlyRecoveries.fold<int>(
      0,
          (previous, value) =>
      value > previous ? value : previous,
    );

    final chartMax = maxValue == 0 ? 1 : maxValue;

    final monthLabels = List.generate(6, (index) {
      final date = DateTime(now.year, now.month - 5 + index);

      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];

      return months[date.month - 1];
    });

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: analyticsBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Recovery Report',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: analyticsNavy,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Animals marked Recovered in the last 6 months',
            style: TextStyle(
              fontSize: 11,
              color: analyticsGrey,
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(6, (index) {
                final value = monthlyRecoveries[index];

                final barHeight = value == 0
                    ? 4.0
                    : (value / chartMax) * 105;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          value.toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: analyticsNavy,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Container(
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: analyticsTeal,
                            borderRadius:
                            const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          monthLabels[index],
                          style: const TextStyle(
                            fontSize: 10,
                            color: analyticsGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Uses completion date when available, otherwise the last update date for older reports.',
            style: TextStyle(
              fontSize: 10,
              color: analyticsGrey,
            ),
          ),
        ],
      ),
    );
  }
}
