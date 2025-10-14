import 'package:equatable/equatable.dart';

class BloodRequestsResponse {
  final bool? success;
  final Data? data;

  BloodRequestsResponse({this.success, this.data});

  factory BloodRequestsResponse.fromJson(Map<String, dynamic> json) =>
      BloodRequestsResponse(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );
}

class Data {
  final List<Request>? requests;
  final int? currentPage;
  final int? totalPages;
  final int? totalRequests;

  Data({this.requests, this.currentPage, this.totalPages, this.totalRequests});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    requests: json["requests"] == null
        ? []
        : List<Request>.from(
        json["requests"].map((x) => Request.fromJson(x))),
    currentPage: json["currentPage"],
    totalPages: json["totalPages"],
    totalRequests: json["totalRequests"],
  );
}

class Request extends Equatable {
  final String? id;
  final Requester? requester;
  final String? patientName;
  final int? patientAge;
  final String? patientSex;
  final String? bloodGroup;
  final String? status;
  final int? unitsRequired;
  final String? hospitalName;
  final String? hospitalAddress;
  final String? doctorPrescriptionUrl;
  final Location? location;
  final DateTime? createdAt;

  const Request({
    this.id,
    this.status,
    this.requester,
    this.patientName,
    this.patientAge,
    this.patientSex,
    this.bloodGroup,
    this.doctorPrescriptionUrl,
    this.unitsRequired,
    this.hospitalName,
    this.hospitalAddress,
    this.location,
    this.createdAt,
  });

  factory Request.fromJson(Map<String, dynamic> json) => Request(
    id: json["_id"],
    requester: json["requester"] == null
        ? null
        : Requester.fromJson(json["requester"]),
    patientName: json["patientName"],
    doctorPrescriptionUrl: json["doctorPrescriptionUrl"],
    patientAge: json["patientAge"],
    patientSex: json["patientSex"],
    bloodGroup: json["bloodGroup"],
    status: json["status"],
    unitsRequired: json["unitsRequired"],
    hospitalName: json["hospitalName"],
    hospitalAddress: json["hospitalAddress"],
    location: json["location"] == null
        ? null
        : Location.fromJson(json["location"]),
    createdAt: json["createdAt"] == null
        ? null
        : DateTime.parse(json["createdAt"]),
  );

  Request copyWith({
    String? id,
    Requester? requester,
    String? patientName,
    int? patientAge,
    String? doctorPrescriptionUrl,
    String? patientSex,
    String? bloodGroup,
    String? status,
    int? unitsRequired,
    String? hospitalName,
    String? hospitalAddress,
    Location? location,
    DateTime? createdAt,
  }) {
    return Request(
      id: id ?? this.id,
      requester: requester ?? this.requester,
      patientName: patientName ?? this.patientName,
      patientAge: patientAge ?? this.patientAge,
      patientSex: patientSex ?? this.patientSex,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      status: status ?? this.status,
      doctorPrescriptionUrl: doctorPrescriptionUrl ?? this.doctorPrescriptionUrl,
      unitsRequired: unitsRequired ?? this.unitsRequired,
      hospitalName: hospitalName ?? this.hospitalName,
      hospitalAddress: hospitalAddress ?? this.hospitalAddress,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id];
}

class Location {
  final String? type;
  final List<double>? coordinates;

  Location({this.type, this.coordinates});

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    type: json["type"],
    coordinates: json["coordinates"] == null
        ? []
        : List<double>.from(
        json["coordinates"].map((x) => x.toDouble())),
  );
}

class Requester {
  final String? id;
  final String? name;
  final String? phoneNumber;
  final String? bloodGroup;

  Requester({this.id, this.name, this.phoneNumber, this.bloodGroup});

  factory Requester.fromJson(Map<String, dynamic> json) => Requester(
    id: json["_id"],
    name: json["name"],
    phoneNumber: json["phoneNumber"],
    bloodGroup: json["bloodGroup"],
  );
}
