import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../enums/blood_group.dart';

// This is a simple data class to hold form data before sending to the API.
class BloodRequestData {
  final String patientName;
  final int patientAge;
  final String patientSex;
  final String hospitalName;
  final String hospitalAddress;
  final String contactNumber;
  final int unitsRequired;
  final String? reason;
  final BloodGroup bloodGroup;
  final double latitude;
  final double longitude;
  final PlatformFile prescriptionFile;

  BloodRequestData({
    required this.patientName,
    required this.patientAge,
    required this.patientSex,
    required this.hospitalName,
    required this.hospitalAddress,
    required this.contactNumber,
    required this.unitsRequired,
    this.reason,
    required this.bloodGroup,
    required this.latitude,
    required this.longitude,
    required this.prescriptionFile,
  });
}