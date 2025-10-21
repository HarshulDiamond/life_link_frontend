// lib/features/home/presentation/pages/profile_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:life_link/core/app_config.dart';
import 'package:life_link/core/di/service_locator.dart';
import 'package:life_link/core/services/storage_service.dart';
import 'package:life_link/features/home/presentation/data/modal/users.dart';
import 'package:life_link/features/home/presentation/pages/blood_request_response.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../data/modal/user_profile_response.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<UserProfileData>? _profileDataFuture;
  List<Request>? _currentRequests;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  void _fetchProfileData() async {
    final userId = getIt<StorageService>().getUserId();
    if (userId == null) return;

    final uri = Uri.parse('${getIt<BaseConfig>().apiUrl}/users/$userId/profile');

    // ✅ Get token from your StorageService
    final token = await getIt<StorageService>().getToken();

    setState(() {
      _profileDataFuture = http.get(
        uri,
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': '$token',
          'Content-Type': 'application/json',
        },
      ).then((response) {
        if (response.statusCode == 200) {
          final decoded = json.decode(response.body);
          final profile = UserProfileResponse.fromJson(decoded).data;
          _currentRequests = profile.requests;
          return profile;
        } else {
          throw Exception('Failed to load profile data');
        }
      });
    });
  }


  Future<void> _updateStatus(String requestId, String newStatus) async {
    final uri = Uri.parse('${getIt<BaseConfig>().apiUrl}/blood/$requestId/status');
    final token = await getIt<StorageService>().getToken();
    try {
      final response = await http.patch(
        uri,
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': token,
          'Content-Type': 'application/json',
        },
        body: json.encode({'status': newStatus}),
      );

      if (response.statusCode == 200) {
        // Update state instantly
        setState(() {
          _currentRequests = _currentRequests?.map((r) {
            if (r.id == requestId) return r.copyWith(status: newStatus);
            return r;
          }).toList();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Status updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final error = json.decode(response.body)['message'];
        throw Exception(error ?? 'Failed to update status');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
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

        title:Text(
          'Profile',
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
      body: FutureBuilder<UserProfileData>(
        future: _profileDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No data found.'));
          }

          final profileData = snapshot.data!;
          final user = profileData.user;

          final requests = _currentRequests ?? profileData.requests;

          return RefreshIndicator(
            onRefresh: () async => _fetchProfileData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildProfileCard(user, context),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'My Blood Requests',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const Divider(height: 24, thickness: 1.2),
                  if (requests.isEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 40),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'You have not made any requests yet.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ...requests.map((req) => _buildRequestCard(req, context)).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileCard(RegisterUserRequest user, BuildContext context) {
    final theme = Theme.of(context);

    if (user.name == null && user.number == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'Unknown User',
            style: TextStyle(color: Colors.grey, fontSize: 18),
          ),
        ),
      );
    }

    return Card(
      elevation: 8,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              user.name ?? 'Unknown User',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              user.number ?? 'No phone number',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),
            if (user.bloodGroup != null)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.primaryColor, width: 1),
                ),
                child: Text(
                  user.bloodGroup!.replaceAll('_', ' '),
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(Request request, BuildContext context) {
    final theme = Theme.of(context);
    const List<String> availableStatuses = ['ACTIVE', 'FULFILLED', 'CANCELLED'];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 6,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient: ${request.patientName}', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text('Hospital: ${request.hospitalName}',
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[700])),
            const SizedBox(height: 4),
            Text(
              'Created: ${timeago.format(request.createdAt ?? DateTime.now())}',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(request.status ?? 'UNKNOWN'),
                  backgroundColor: _getStatusColor(request.status).withOpacity(0.15),
                  labelStyle: TextStyle(
                    color: _getStatusColor(request.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: request.status,
                    hint: const Text("Change Status"),
                    borderRadius: BorderRadius.circular(12),
                    items: availableStatuses.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value,
                            style: TextStyle(
                                color: _getStatusColor(value),
                                fontWeight: FontWeight.w600)),
                      );
                    }).toList(),
                    onChanged: (newStatus) {
                      if (newStatus != null && newStatus != request.status) {
                        _updateStatus(request.id!, newStatus);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'ACTIVE':
        return Colors.blue.shade700;
      case 'FULFILLED':
        return Colors.green.shade700;
      case 'CANCELLED':
      case 'EXPIRED':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }
}
