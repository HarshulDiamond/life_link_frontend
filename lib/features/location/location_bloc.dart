// location_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
// [NEW] Make sure to import your service locator and storage service
import 'package:life_link/core/di/service_locator.dart';
import 'package:life_link/core/services/storage_service.dart';

import 'location_event.dart';
import 'lcoation_state.dart'; // Assuming this is your state file

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  // [NEW] Get an instance of StorageService
  final StorageService _storageService = getIt<StorageService>();

  LocationBloc() : super(LocationInitial()) {
    on<FetchLocation>(_onFetchLocation);
  }

  Future<void> _onFetchLocation(
      FetchLocation event, Emitter<LocationState> emit) async {
    emit(LocationLoading());
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(const LocationFailure('Location services are disabled.'));
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(const LocationFailure('Location permission denied.'));
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        emit(const LocationFailure('Location permissions are permanently denied.'));
        return;
      }
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      // --- [NEW] SAVE LOCATION TO PREFERENCES ---
      // After successfully getting the position, save it to local storage.
      await _storageService.saveLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      // -----------------------------------------

      emit(LocationSuccess(position));
    } catch (e) {
      emit(LocationFailure("Failed to get location: $e"));
    }
  }
}