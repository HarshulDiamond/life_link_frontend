import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:life_link/core/services/database_service/api_retrofit.dart';
import 'package:mime/mime.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/di/service_locator.dart';
import '../../../../../../core/services/storage_service.dart';
import '../../blood_request_response.dart';

// --- EVENTS ---
abstract class RequestsEvent extends Equatable {
  const RequestsEvent();
  @override
  List<Object> get props => [];
}

class FetchNearbyRequests extends RequestsEvent {

  final bool? forced;
  const FetchNearbyRequests(this.forced);

}

class RefreshRequests extends RequestsEvent {}



// --- STATES ---
enum RequestsStatus { initial, success, failure }
enum SubmissionStatus { idle, submitting, success, failure }

class RequestsState extends Equatable {
  final RequestsStatus status;
  final List<Request> requests;
  final bool hasReachedMax;
  final int currentPage;
  final SubmissionStatus submissionStatus;
  final String? submissionError;

  const RequestsState({
    this.status = RequestsStatus.initial,
    this.requests = const <Request>[],
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.submissionStatus = SubmissionStatus.idle,
    this.submissionError,
  });

  RequestsState copyWith({
    RequestsStatus? status,
    List<Request>? requests,
    bool? hasReachedMax,
    int? currentPage,
    SubmissionStatus? submissionStatus,
    String? submissionError,
  }) {
    return RequestsState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      submissionError: submissionError ?? this.submissionError,
    );
  }

  @override
  List<Object?> get props => [
    status,
    requests,
    hasReachedMax,
    currentPage,
    submissionStatus,
    submissionError
  ];
}

// --- BLoC ---
class RequestsBloc extends Bloc<RequestsEvent, RequestsState> {
  final ApiClient httpClient;

  RequestsBloc({required this.httpClient}) : super(const RequestsState()) {
    on<FetchNearbyRequests>(_onFetchNearbyRequests);
    on<RefreshRequests>(_onRefreshRequests);

  }

  static const int _postLimit = 10;



  Future<void> _onRefreshRequests(
      RefreshRequests event, Emitter<RequestsState> emit) async {
    try {
      final storage = getIt<StorageService>();
      final location = storage.getLocation();
      final responseModel = await httpClient.getBloodDonationRequests(
        storage.getUserId() ?? "",
        location?['latitude'],
        location?['longitude'],
        1,
        _postLimit,
      );

      final requests = responseModel.data?.requests ?? [];
      emit(
        state.copyWith(
          status: RequestsStatus.success,
          requests: requests,
          hasReachedMax: requests.length < _postLimit,
          currentPage: 2,
        ),
      );
    } catch (_) {

      emit(state.copyWith(status: RequestsStatus.failure));
    }
  }

  Future<void> _onFetchNearbyRequests(
      FetchNearbyRequests event, Emitter<RequestsState> emit) async {
    if (state.hasReachedMax && event.forced==false) return;

    try {
      final storage = getIt<StorageService>();
      final location = storage.getLocation();
      if (state.status == RequestsStatus.initial) {
        final responseModel = await httpClient.getBloodDonationRequests(
          storage.getUserId() ?? "",
          location?['latitude'],
          location?['longitude'],
          1,
          _postLimit,
        );

        final requests = responseModel.data?.requests ?? [];
        return emit(state.copyWith(
          status: RequestsStatus.success,
          requests: requests,
          hasReachedMax: requests.length < _postLimit,
          currentPage: 2,
        ));
      }

      final responseModel = await httpClient.getBloodDonationRequests(
        storage.getUserId() ?? "",
        location?['latitude'],
        location?['longitude'],
        state.currentPage,
        _postLimit,
      );

      final newRequests = responseModel.data?.requests ?? [];
      emit(
        newRequests.length < _postLimit
            ? state.copyWith(
          hasReachedMax: true,
          requests: List.of(state.requests)..addAll(newRequests),
        )
            : state.copyWith(
          status: RequestsStatus.success,
          requests: List.of(state.requests)..addAll(newRequests),
          hasReachedMax: false,
          currentPage: state.currentPage + 1,
        ),
      );
    } catch (e,stacktrace) {
      debugPrintStack(stackTrace: stacktrace);
      emit(state.copyWith(status: RequestsStatus.failure));
    }
  }
}