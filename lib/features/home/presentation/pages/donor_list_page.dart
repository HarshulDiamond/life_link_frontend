import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:life_link/app/widgets/primary_button.dart';
import 'package:life_link/app/widgets/secondary_button.dart';
import 'package:life_link/core/services/database_service/api_retrofit.dart';
import 'package:mime/mime.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/widgets/icon_button.dart';
import '../../../../core/app_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../../location/lcoation_state.dart';
import '../../../location/location_bloc.dart';
import '../data/modal/blood_request_modal.dart';
import '../data/modal/create_request_response.dart';
import 'blood_Request_card_actions.dart';
import 'blood_request_response.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart'; // For debugPrintStack
import 'package:http_parser/http_parser.dart';

import 'bood_request/bloc/blood_request_bloc.dart';


class NearbyRequestsScreen extends StatelessWidget {
  const NearbyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
        builder: (context, locationState) {
          if (locationState is LocationLoading ||
              locationState is LocationInitial) {
            return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text("Fetching your location...")
                  ],
                ));
          }
          if (locationState is LocationFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Could not fetch location: ${locationState.error}\nPlease enable location services and try again.",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (locationState is LocationSuccess) {
            // Once we have the location, provide the RequestsBloc
            return  const _RequestsList();

          }
          return const SizedBox.shrink();
        },
      );
  }
}

class _RequestsList extends StatefulWidget {
  const _RequestsList();

  @override
  State<_RequestsList> createState() => _RequestsListState();
}

class _RequestsListState extends State<_RequestsList> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fetch initial requests when the widget is created
    context.read<RequestsBloc>().add(FetchNearbyRequests(true));
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<RequestsBloc>().add(FetchNearbyRequests(false));
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- [NEW] Header with Title and Refresh Button ---
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nearby Requests',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                // height: 40,
                width: 120,
                child: IconTextButton(
                  icon: Icons.refresh,
                
                  onPressed: () {
                    // Dispatch event to refetch requests from the start
                    context.read<RequestsBloc>().add(FetchNearbyRequests(true));
                  }, text: 'Refresh',
                ),
              ),
            ],
          ),
        ),
        // --- List of Requests ---
        Expanded(
          // Expanded is crucial for a ListView inside a Column
          child: BlocBuilder<RequestsBloc, RequestsState>(
            builder: (context, state) {
              switch (state.status) {
                case RequestsStatus.failure:
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Failed to fetch requests.',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(50.0),
                          child:
                          SecondaryButton(text: "Try Again", onPressed: () {
                            context
                                .read<RequestsBloc>()
                                .add(FetchNearbyRequests(true));
                          }),
                        )
                      ],
                    ),
                  );
                case RequestsStatus.success:
                  if (state.requests.isEmpty) {
                    return const Center(
                        child: Text('No active requests found nearby.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    controller: _scrollController,
                    itemCount: state.hasReachedMax
                        ? state.requests.length
                        : state.requests.length + 1,
                    itemBuilder: (BuildContext context, int index) {
                      return index >= state.requests.length
                          ? const _BottomLoader()
                          : RequestCard(
                        request: state.requests[index],
                        userLocation: (context.read<LocationBloc>().state
                        as LocationSuccess)
                            .position,
                      );
                    },
                  );
                case RequestsStatus.initial:
                  return const Center(child: CircularProgressIndicator());
              }
            },
          ),
        ),
      ],
    );
  }
}

// --- UI WIDGETS ---
class _BottomLoader extends StatelessWidget {
  const _BottomLoader();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
    );
  }
}



class RequestCard extends StatelessWidget {
  final Request request;
  final Position userLocation;

  const RequestCard({
    super.key,
    required this.request,
    required this.userLocation,
  });

  // --- Action Logic ---
  Future<void> _shareOnWhatsApp() async {
    // ... (same sharing logic as before)
    final patientName = request.patientName ?? "a patient";
    final bloodGroup = (request.bloodGroup ?? "Unknown").replaceAll('_', ' ');
    final hospital = request.hospitalName ?? "a nearby hospital";
    final units = request.unitsRequired ?? 'some';

    final message = Uri.encodeComponent(
        '❗ Urgent Blood Request ❗\n\n'
            'A patient named *$patientName* needs *$bloodGroup* blood at *$hospital*.\n\n'
            'Units Required: $units\n\n'
            'Your help can save a life. Please consider donating if you are eligible.'
    );

    final whatsappUrl = Uri.parse("https://wa.me/?text=$message");
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _viewOnMap() async {
    final double? lat = request.location?.coordinates?[1];
    final double? long = request.location?.coordinates?[0];

    if (lat == null || long == null) return; // Can't open map without coordinates

    final mapUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$long");
    if (await canLaunchUrl(mapUrl)) {
      await launchUrl(mapUrl, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final distanceInKm = (Geolocator.distanceBetween(
      userLocation.latitude,
      userLocation.longitude,
      request.location?.coordinates?[1] ?? 0.0,
      request.location?.coordinates?[0] ?? 0.0,
    ) / 1000)
        .toStringAsFixed(1);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- SECTION 1: Patient & Hospital Info ---
                Text(
                  request.patientName ?? "Unknown Patient",
                  style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                // const SizedBox(height: 4),
                // Row(
                //   children: [
                //     Icon(Icons.local_hospital_outlined, size: 16, color: colorScheme.secondary),
                //     const SizedBox(width: 8),
                //     Expanded(
                //       child: Text(
                //         request.hospitalName ?? "N/A",
                //         style: textTheme.bodyLarge?.copyWith(color: colorScheme.secondary),
                //         maxLines: 1,
                //         overflow: TextOverflow.ellipsis,
                //       ),
                //     ),
                //   ],
                // ),
                const SizedBox(height: 20),

                // --- SECTION 2: Horizontal Details ---
                IntrinsicHeight(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _InfoColumn(
                        label: 'UNITS REQ.',
                        value: request.unitsRequired?.toString() ?? '-',
                      ),
                      const VerticalDivider(thickness: 1),
                      _InfoColumn(
                        label: 'AGE',
                        value: request.patientAge?.toString() ?? '-',
                      ),  const VerticalDivider(thickness: 1),
                      _InfoColumn(
                        label: 'SEX',
                        value: request.patientSex?.toString() ?? '-',
                      ),
                      const VerticalDivider(thickness: 1),
                      _InfoColumn(
                        label: 'DISTANCE',
                        value: '$distanceInKm km',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Divider(),

                // --- SECTION 3: Action Buttons ---
                RequestActions(request: request),
              ],
            ),
          ),
          // --- CORNER BADGE ---
          Positioned(
            top: 0,
            right: 0,
            child: _BloodGroupBadge(bloodGroup: request.bloodGroup),
          ),
        ],
      ),
    );
  }
}

// --- Helper Widget: Blood Group Badge ---
class _BloodGroupBadge extends StatelessWidget {
  final String? bloodGroup;
  const _BloodGroupBadge({this.bloodGroup});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
        ),
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Text(
          (bloodGroup ?? "N/A").replaceAll('_', ' '),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}


// --- Helper Widget: Info Column for Horizontal Layout ---
class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;

  const _InfoColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}






