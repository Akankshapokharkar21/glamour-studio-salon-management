
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';
import '../widgets/status_chip.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

 Stream<QuerySnapshot<Map<String, dynamic>>> _stream(
  String collection,
) {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return const Stream.empty();
  }

  return FirebaseFirestore.instance
      .collection(collection)
      .where('userId', isEqualTo: user.uid)
      .snapshots();
}

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      color: const Color(0xFFF8F6F3),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          // Welcome Banner
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF70452F),
                  Color(0xFFB78B64),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF70452F)
                      .withOpacity(0.18),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.spa_outlined,
                      color: Colors.white,
                      size: 25,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'SALON MANAGEMENT',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Welcome back! 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your salon at a glance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Manage your customers, staff and bookings easily.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          // Dashboard Heading
          const Text(
            'Business Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF302923),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Here is what is happening at your salon.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 18),

          // Statistics Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final columns =
                  constraints.maxWidth > 600 ? 4 : 2;

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio:
                    screenWidth > 600 ? 1.35 : 1.15,
                children: [

                  // Customers
                  StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: _stream('customers'),
                    builder: (context, snapshot) {
                      return _statCard(
                        title: 'Customers',
                        value:
                            '${snapshot.data?.docs.length ?? 0}',
                        icon: Icons.people_alt_outlined,
                        color: const Color(0xFF557A6E),
                        loading: snapshot.connectionState ==
                            ConnectionState.waiting,
                        error: snapshot.hasError,
                      );
                    },
                  ),

                  // Appointments
                  StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: _stream('appointments'),
                    builder: (context, snapshot) {
                      return _statCard(
                        title: 'Appointments',
                        value:
                            '${snapshot.data?.docs.length ?? 0}',
                        icon: Icons.calendar_month_outlined,
                        color: const Color(0xFF9B704F),
                        loading: snapshot.connectionState ==
                            ConnectionState.waiting,
                        error: snapshot.hasError,
                      );
                    },
                  ),

                  // Staff
                  StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: _stream('staff'),
                    builder: (context, snapshot) {
                      return _statCard(
                        title: 'Salon Staff',
                        value:
                            '${snapshot.data?.docs.length ?? 0}',
                        icon: Icons.badge_outlined,
                        color: const Color(0xFF77719A),
                        loading: snapshot.connectionState ==
                            ConnectionState.waiting,
                        error: snapshot.hasError,
                      );
                    },
                  ),

                  // Revenue
                  StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: _stream('payments'),
                    builder: (context, snapshot) {
                      double total = 0;

                      for (final doc
                          in snapshot.data?.docs ?? []) {
                        final data = doc.data();

                        if ((data['status'] ?? '')
                                .toString()
                                .toLowerCase() ==
                            'paid') {
                          total +=
                              (data['amount'] as num?)
                                      ?.toDouble() ??
                                  double.tryParse(
                                      '${data['amount']}') ??
                                  0;
                        }
                      }

                      return _statCard(
                        title: 'Revenue',
                        value:
                            '₹${total.toStringAsFixed(0)}',
                        icon: Icons.currency_rupee,
                        color: const Color(0xFFB18448),
                        loading: snapshot.connectionState ==
                            ConnectionState.waiting,
                        error: snapshot.hasError,
                      );
                    },
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          // Recent Appointments Heading
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Appointments',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF302923),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECE2D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Latest 5',
                  style: TextStyle(
                    color: Color(0xFF80583E),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Appointments List
          StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
           stream: FirebaseFirestore.instance
    .collection('appointments')
    .where(
      'userId',
      isEqualTo: FirebaseAuth.instance.currentUser!.uid,
    )
    .orderBy('createdAt', descending: true)
    .limit(5)
    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Unable to load appointments. Please check your Firestore connection and rules.',
                    ),
                  ),
                );
              }

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(
                      color: Color(0xFF9B704F),
                    ),
                  ),
                );
              }

              if (!snapshot.hasData ||
                  snapshot.data!.docs.isEmpty) {
                return const EmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No appointments yet',
                  subtitle:
                      'Create your first booking from the Bookings tab.',
                );
              }

              return Column(
                children: snapshot.data!.docs.map((doc) {
                  final d = doc.data();

                  return Container(
                    margin: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFEDE7E1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: Container(
                        height: 45,
                        width: 45,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECE2D9),
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: Color(0xFF80583E),
                        ),
                      ),
                      title: Text(
                        d['customerName']?.toString() ??
                            'Customer',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Padding(
                        padding:
                            const EdgeInsets.only(top: 5),
                        child: Text(
                          '${d['serviceName'] ?? 'Service'}\n${d['dateTime'] ?? ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      trailing: StatusChip(
                        status:
                            d['status']?.toString() ??
                                'Pending',
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // Statistics Card
  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    bool loading = false,
    bool error = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEDE7E1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),

              if (loading)
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else
                Text(
                  error ? 'Error' : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF302923),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
