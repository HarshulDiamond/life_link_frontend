// lib/features/home/presentation/pages/about_us_screen.dart

import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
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

        title:Text(
          'About Us',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Top Illustration
            Icon(
              Icons.favorite,
              color: Colors.redAccent,
              size: 100,
            ),
            const SizedBox(height: 20),

            // Heading
            const Text(
              'Connecting Blood Donors Nearby',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 16),

            // Description
            const Text(
              'Blood Near By is dedicated to creating a strong network of blood donors, '
                  'helping connect people in need with donors within their vicinity. '
                  'Our platform allows users to find and reach out to nearby blood donors '
                  'quickly and safely, improving emergency response and saving lives.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, height: 1.5),
            ),
            const SizedBox(height: 24),

            // Key Features
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: const [
                    FeatureTile(
                      icon: Icons.location_on,
                      title: 'Nearby Donors',
                      description:
                      'Find blood donors around your location within a radius quickly.',
                    ),
                    Divider(),
                    FeatureTile(
                      icon: Icons.security,
                      title: 'Privacy First',
                      description:
                      'Your personal details remain private while connecting safely.',
                    ),
                    Divider(),
                    FeatureTile(
                      icon: Icons.volunteer_activism,
                      title: 'Save Lives',
                      description:
                      'Make a real difference by connecting people in emergency situations.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Footer Note
            const Text(
              'Join us and help create a lifesaving community of blood donors!',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.redAccent, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
