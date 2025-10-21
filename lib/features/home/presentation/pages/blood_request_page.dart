import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

// Make sure these import paths are correct for your project
import '../../../../core/app_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../data/enums/blood_group.dart';
import '../data/modal/blood_request_modal.dart';
import '../data/modal/create_request_response.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  var _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _hospitalAddressController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _unitsRequiredController = TextEditingController();
  final _reasonController = TextEditingController();

  BloodGroup? _selectedBloodGroup;
  String? _selectedSex;
  double? latitude;
  double? longitude;
  String _locationMessage = 'Fetching location...';
  String? _address;
  PlatformFile? _selectedPrescription;

  // Re-introduced local state for loading, since BLoC is removed
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _ageController.dispose();
    _hospitalNameController.dispose();
    _hospitalAddressController.dispose();
    _contactNumberController.dispose();
    _unitsRequiredController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _patientNameController.clear();
      _ageController.clear();
      _hospitalNameController.clear();
      _hospitalAddressController.clear();
      _contactNumberController.clear();
      _unitsRequiredController.clear();
      _reasonController.clear();
      _selectedBloodGroup = null;
      _selectedSex = null;
      _selectedPrescription = null;

      // 👇 recreate the form key to clear validation state
      _formKey = GlobalKey<FormState>();
    });
  }
  /// Validates the form and sends the HTTP request directly.
  Future<void> _submitRequest() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) return;
    if (_selectedBloodGroup == null) {
      _showErrorSnackBar("Please select a blood group.");
      return;
    }
    if (_selectedSex == null) {
      _showErrorSnackBar("Please select the patient's sex.");
      return;
    }
    if (latitude == null || longitude == null) {
      _showErrorSnackBar('Location not available. Please wait or try again.');
      await _getLocation();
      return;
    }
    if (_selectedPrescription == null) {
      _showErrorSnackBar("Please upload a doctor's prescription.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final storage = getIt<StorageService>();
    final location = storage.getLocation();
    latitude=location?['latitude'];
    longitude=location?['longitude'];

    try {
      final requestData = BloodRequestData(
        patientName: _patientNameController.text.trim(),
        patientAge: int.tryParse(_ageController.text.trim()) ?? 0,
        patientSex: _selectedSex!,
        hospitalName: _hospitalNameController.text.trim(),
        hospitalAddress: _hospitalAddressController.text.trim(),
        contactNumber: _contactNumberController.text.trim(),
        unitsRequired: int.tryParse(_unitsRequiredController.text.trim()) ?? 0,
        reason: _reasonController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        latitude: latitude!,
        longitude: longitude!,
        prescriptionFile: _selectedPrescription!,
      );

      // --- DIRECT HTTP MULTIPART REQUEST LOGIC ---
      final uri = Uri.parse('${getIt<BaseConfig>().apiUrl}/blood/request');
      var request = http.MultipartRequest('POST', uri);

      final token = await getIt<StorageService>().getToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = token;
      }

// Optional (recommended)
      request.headers['Content-Type'] = 'multipart/form-data';
      final locationJson = jsonEncode({
        'type': 'Point',
        'coordinates': [requestData.longitude, requestData.latitude],
      });

      request.fields['requester'] = storage.getUserId()??""; // Replace with actual user ID if required
      request.fields['patientName'] = requestData.patientName;
      request.fields['patientAge'] = requestData.patientAge.toString();
      request.fields['patientSex'] = requestData.patientSex;
      request.fields['bloodGroup'] = requestData.bloodGroup.name;
      request.fields['unitsRequired'] = requestData.unitsRequired.toString();
      request.fields['hospitalName'] = requestData.hospitalName;
      request.fields['hospitalAddress'] = requestData.hospitalAddress;
      request.fields['contactNumber'] = requestData.contactNumber;
      request.fields['location'] = locationJson;
      if (requestData.reason != null && requestData.reason!.isNotEmpty) {
        request.fields['reason'] = requestData.reason!;
      }

      final fileName = requestData.prescriptionFile.name;
      final mimeType = lookupMimeType(fileName) ?? 'application/octet-stream';
      final mediaType = MediaType.parse(mimeType);

      var multipartFile = http.MultipartFile.fromBytes(
        'file',
        requestData.prescriptionFile.bytes!,
        filename: fileName,
        contentType: mediaType,
      );
      request.files.add(multipartFile);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final decodedBody = json.decode(response.body);
        final responseModel = CreateRequestResponse.fromJson(decodedBody);

        if (responseModel.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Request submitted successfully!"),
              backgroundColor: Colors.green,
            ),
          );
          _resetForm();

        } else {
          _showErrorSnackBar(responseModel.message);
        }
      } else {
        _showErrorSnackBar('Error: ${response.reasonPhrase} (${response.statusCode})');
      }
    } catch (e, stacktrace) {
      if (kDebugMode) {
        print('Error submitting request: $e');
        print(stacktrace);
      }
      _showErrorSnackBar("An unexpected error occurred. Please try again.");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // BlocListener and BlocBuilder are removed.
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text("Urgent Blood Needed",
                          style: textTheme.headlineMedium,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(
                          "Please provide the details below to find a donor near you.",
                          style: textTheme.bodyLarge,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      _buildLocationDisplay(),
                      const SizedBox(height: 20),
                      _buildField("Patient's Full Name",
                          _patientNameController,
                          icon: Icons.person_outline),
                      _buildField("Patient's Age", _ageController,
                          type: TextInputType.number,
                          icon: Icons.cake_outlined),
                      _buildSexDropdown(),
                      _buildField("Hospital Name", _hospitalNameController,
                          icon: Icons.local_hospital_outlined),
                      _buildField(
                          "Hospital Address", _hospitalAddressController,
                          icon: Icons.location_on_outlined),
                      _buildField("Contact Number", _contactNumberController,
                          type: TextInputType.phone,
                          icon: Icons.phone_outlined),
                      _buildBloodGroupChips(),
                      _buildField(
                          "Units Required", _unitsRequiredController,
                          type: TextInputType.number,
                          icon: Icons.bloodtype_outlined),
                      _buildField("Reason / Note", _reasonController,
                          icon: Icons.note_alt_outlined, isMultiLine: true),
                      const SizedBox(height: 16),
                      _buildFileUploadButton(),
                      const SizedBox(height: 28),
                      // The button now uses the local _isLoading state
                      ElevatedButton(
                        onPressed: _isLoading ? null : _submitRequest,
                        child: _isLoading
                            ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              strokeWidth: 3, color: Colors.white),
                        )
                            : Text("FIND DONOR",
                            style: textTheme.labelLarge),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- HELPER AND WIDGET BUILDER METHODS (Unchanged) ---
  Future<void> _getLocation() async {
    setState(() {
      _locationMessage = 'Fetching location...';
      _address = null;
    });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locationMessage = 'Location services are disabled.');
        _showErrorSnackBar(_locationMessage);
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _locationMessage = 'Location permission denied.');
          _showErrorSnackBar(_locationMessage);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(
                () => _locationMessage = 'Location permissions are permanently denied.');
        _showOpenSettingsDialog();
        return;
      }
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        _locationMessage =
        "Location: ${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}";
      });
    } catch (e) {
      setState(() => _locationMessage = "Failed to get location.");
      _showErrorSnackBar("Error getting location: $e");
    }
  }

  Future<void> _pickPrescription() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg'],
        withData: true,
      );

      if (result != null) {
        setState(() {
          _selectedPrescription = result.files.first;
        });
      }
    } catch (e) {
      _showErrorSnackBar("Error picking file: $e");
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade800,
        ),
      );
    }
  }

  void _showOpenSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
            'This app needs location access to post a request. Please enable location permissions in your app settings.'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Open Settings'),
            onPressed: () {
              Geolocator.openAppSettings();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationDisplay() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.withOpacity(0.2))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(Icons.refresh, color: Theme.of(context).primaryColor),
            onPressed: _getLocation,
            tooltip: 'Refresh Location',
          ),
          Expanded(
            child: Text(
              _address ?? _locationMessage,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.black87, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text,
        required IconData icon,
        bool isMultiLine = false,
        FormFieldValidator<String>? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: isMultiLine ? null : 1,
        minLines: isMultiLine ? 3 : 1,
        validator: validator ??
                (v) => v == null || v.isEmpty ? "Please enter $label" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
        ),
      ),
    );
  }

  Widget _buildSexDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: _selectedSex,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Sex',
          prefixIcon: Icon(Icons.wc_outlined, size: 20),
        ),
        items: ['Male', 'Female', 'Other'].map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        onChanged: (newValue) {
          setState(() {
            _selectedSex = newValue;
          });
        },
        validator: (value) => value == null ? 'Please select sex' : null,
      ),
    );
  }

  Widget _buildFileUploadButton() {
    return FormField<PlatformFile>(
      validator: (value) {
        if (_selectedPrescription == null) {
          return "Please upload a prescription file.";
        }
        return null;
      },
      builder: (FormFieldState<PlatformFile> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text("Upload Prescription"),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
                foregroundColor: Theme.of(context).primaryColor,
                side: BorderSide(color: Theme.of(context).primaryColor),
              ),
              onPressed: _pickPrescription,
            ),
            if (_selectedPrescription != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selectedPrescription!.name,
                        style: const TextStyle(color: Colors.black54),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12.0, top: 8.0),
                child: Text(
                  state.errorText!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.error, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBloodGroupChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: FormField<BloodGroup>(
        validator: (value) {
          if (_selectedBloodGroup == null) {
            return 'Please select a blood group';
          }
          return null;
        },
        builder: (FormFieldState<BloodGroup> state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  "Required Blood Group",
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: Colors.grey.shade700),
                ),
              ),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: BloodGroup.values.map((group) {
                  final isSelected = _selectedBloodGroup == group;
                  return ChoiceChip(
                    label: Text(group.description),
                    labelPadding: const EdgeInsets.symmetric(
                        horizontal: 10.0, vertical: 4.0),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (selected) {
                      setState(() {
                        _selectedBloodGroup = selected ? group : null;
                        state.didChange(_selectedBloodGroup);
                      });
                    },
                    selectedColor: Theme.of(context).primaryColor,
                    labelStyle: TextStyle(
                        fontSize: 15,
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal),
                    backgroundColor: Colors.grey.shade200,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.grey.shade300)),
                  );
                }).toList(),
              ),
              if (state.hasError)
                Padding(
                  padding: const EdgeInsets.only(left: 12.0, top: 8.0),
                  child: Text(
                    state.errorText!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}