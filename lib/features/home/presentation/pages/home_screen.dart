import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_link/app/widgets/primary_button.dart';
import 'package:life_link/app/widgets/secondary_button.dart';
import 'package:life_link/core/di/service_locator.dart';
import 'package:life_link/core/services/storage_service.dart';
import 'package:life_link/features/auth/presentation/pages/login_screen.dart';
import 'package:life_link/features/home/presentation/pages/blood_camps.dart';
import 'package:life_link/features/home/presentation/pages/profile.dart';

import 'about_us.dart';
import 'blood_request_page.dart';
import 'bood_request/bloc/blood_request_bloc.dart';
import 'donor_list_page.dart';

// Mock Data Model for a Donor
class Donor {
  final String name;
  final String address;
  final String bloodGroup;
  final String avatarUrl;

  Donor({
    required this.name,
    required this.address,
    required this.bloodGroup,
    required this.avatarUrl,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Placeholder pages for the BottomNavigationBar
  static final List<Widget> _widgetOptions = <Widget>[
    const NearbyRequestsScreen(),
    const Center(child: CreateRequestScreen()), // Placeholder
    const Center(child:CreateCampScreen()), // Placeholder
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      drawer: _buildDrawer(context),

      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.primaryColor.withOpacity(0.8), theme.primaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        // leading: IconButton(
        //   icon: const Icon(Icons.menu, color: Colors.white),
        //   onPressed: () {
        //     // TODO: Implement drawer functionality
        //   },
        // ),
        title:Text(
          'Welcome To Blood Near By',
          style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
        ),
        centerTitle: false,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.notifications_none, color: Colors.white),
          //   onPressed: () {
          //     // TODO: Implement notification functionality
          //   },
          // ),
          // // Logout button can be moved to the profile page, but is kept here for now.
          // IconButton(
          //   icon: const Icon(Icons.logout, color: Colors.white),
          //   onPressed: () async {
          //     await getIt<StorageService>().saveLoginState(false);
          //     Navigator.pushAndRemoveUntil(
          //       context,
          //       MaterialPageRoute(builder: (context) => const LoginScreen()),
          //           (route) => false,
          //     );
          //   },
          // )
        ],
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bloodtype_outlined),
            activeIcon: Icon(Icons.bloodtype),
            label: 'Blood Request',
          ),
          BottomNavigationBarItem(

            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.group),
            label: 'Blood Camps',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: theme.primaryColor,
        onTap: _onItemTapped,
      ),
    );
  }
  Widget _buildDrawer(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              // Important: Remove any padding from the ListView.
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                  ),
                  child: Text(
                    'Menu',
                    style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Profile'),
                  onTap: () {
                    // Close the drawer first
                    Navigator.pop(context);
                    // Then navigate to the Profile screen
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About Us'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutUsScreen()));
                  },
                ),
              ],
            ),
          ),
          // This part will be pushed to the bottom
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red.shade700),
            title: Text(
              'Sign Out',
              style: TextStyle(color: Colors.red.shade700),
            ),
            onTap: () async {
              // Moved the sign-out logic here
              await getIt<StorageService>().clearAll(); // Use clearAll for full logout
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
