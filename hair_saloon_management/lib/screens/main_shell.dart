import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/field_spec.dart';
import 'dashboard_screen.dart';
import 'records_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    DashboardScreen(),

    RecordsScreen(
      title: 'Appointments',
      collection: 'appointments',
      icon: Icons.calendar_month_outlined,
      fields: [
        FieldSpec('Customer name', 'customerName'),
        FieldSpec('Service', 'serviceName'),
        FieldSpec('Stylist', 'stylistName'),
        FieldSpec('Date and time', 'dateTime', hint: '2026-12-22 14:30'),
        FieldSpec('Amount (₹)', 'amount', numeric: true),
        FieldSpec(
          'Status',
          'status',
          hint: 'Pending / Confirmed / Completed / Cancelled',
        ),
      ],
    ),

    RecordsScreen(
      title: 'Customers',
      collection: 'customers',
      icon: Icons.people_outline,
      fields: [
        FieldSpec('Customer name', 'name'),
        FieldSpec('Phone number', 'phone'),
        FieldSpec('Email', 'email'),
        FieldSpec('Notes', 'notes', required: false),
      ],
    ),

    RecordsScreen(
      title: 'Services',
      collection: 'services',
      icon: Icons.content_cut,
      fields: [
        FieldSpec('Service name', 'name'),
        FieldSpec('Category', 'category', hint: 'Haircut / Spa / Coloring'),
        FieldSpec('Price (₹)', 'price', numeric: true),
        FieldSpec('Duration (minutes)', 'duration', numeric: true),
      ],
    ),

    RecordsScreen(
      title: 'Staff',
      collection: 'staff',
      icon: Icons.badge_outlined,
      fields: [
        FieldSpec('Staff name', 'name'),
        FieldSpec('Phone number', 'phone'),
        FieldSpec('Specialization', 'specialization'),
        FieldSpec(
          'Availability',
          'availability',
          hint: 'Full-time / Part-time',
        ),
      ],
    ),

    RecordsScreen(
      title: 'Billing & Payments',
      collection: 'payments',
      icon: Icons.receipt_long_outlined,
      fields: [
        FieldSpec('Bill Number', 'billNumber'),
        FieldSpec('Customer name', 'customerName'),
        FieldSpec('Service name', 'serviceName'),
        FieldSpec('Amount (₹)', 'amount', numeric: true),
        FieldSpec('Payment method', 'method', hint: 'Cash / UPI / Card'),
        FieldSpec('Payment status', 'status', hint: 'Paid / Pending'),
      ],
    ),
  ];

  void _openMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'More Options',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),

              _moreTile(
                context,
                icon: Icons.content_cut,
                title: 'Services',
                onTap: () => _selectPage(context, 3),
              ),

             

              _moreTile(
                context,
                icon: Icons.receipt_long_outlined,
                title: 'Billing & Payments',
                onTap: () => _selectPage(context, 5),
              ),
              _moreTile(
  context,
  icon: Icons.logout,
  title: 'Logout',
  onTap: () {
    Navigator.pop(context);
    _logout();
  },
),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _moreTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF8B5E3C)),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _selectPage(BuildContext sheetContext, int index) {
    Navigator.pop(sheetContext);

    setState(() {
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    const titles = [
      'Glam Studio',
      'Appointments',
      'Customers',
      'Services',
      'Staff',
      'Billing & Payments',
    ];

    return Scaffold(
      appBar: AppBar(
  title: Text(
    titles[_index],
    style: const TextStyle(
      fontWeight: FontWeight.bold,
    ),
  ),
  actions: [
    IconButton(
      tooltip: 'More Options',
      icon: const Icon(Icons.more_vert),
      onPressed: _openMoreMenu,
    ),
  ],
),

      body: IndexedStack(index: _index, children: _pages),

     bottomNavigationBar: NavigationBar(
  selectedIndex: _index == 1
      ? 1
      : _index == 2
          ? 2
          : _index == 4
              ? 3
              : 0,

  onDestinationSelected: (value) {
    setState(() {
      if (value == 3) {
        _index = 4; // Staff page
      } else {
        _index = value;
      }
    });
  },

  destinations: const [
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month),
      label: 'Bookings',
    ),
    NavigationDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people),
      label: 'Customers',
    ),
    NavigationDestination(
      icon: Icon(Icons.badge_outlined),
      selectedIcon: Icon(Icons.badge),
      label: 'Staff',
    ),
  ],
),
    );
  }
  Future<void> _logout() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5E3C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      );
    },
  );

  if (confirm == true) {
    await FirebaseAuth.instance.signOut();
  }
}
}
