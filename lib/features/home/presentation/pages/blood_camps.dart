import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import '../../../../core/app_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/services/storage_service.dart';

// A simple data class to hold form data
class CampFormData {
  final String name;
  final String venue;
  final DateTime dateTime;
  final PlatformFile? imageFile;

  CampFormData({
    required this.name,
    required this.venue,
    required this.dateTime,
    this.imageFile,
  });
}

class CreateCampScreen extends StatefulWidget {
  const CreateCampScreen({super.key});

  @override
  State<CreateCampScreen> createState() => _CreateCampScreenState();
}

class _CreateCampScreenState extends State<CreateCampScreen> {
  var _formKey = GlobalKey<FormState>();
  final _campNameController = TextEditingController();
  final _venueController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  PlatformFile? _selectedImage;

  bool _isLoading = false;

  @override
  void dispose() {
    _campNameController.dispose();
    _venueController.dispose();
    super.dispose();
  }

  /// Resets all form fields and validation state.
  void _resetForm() {
    setState(() {
      _campNameController.clear();
      _venueController.clear();
      _selectedDate = null;
      _selectedTime = null;
      _selectedImage = null;
      _formKey = GlobalKey<FormState>(); // Re-create key to clear validation
    });
  }

  /// Handles the submission of the blood donation camp form.
  Future<void> _submitCamp() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      _showErrorSnackBar("Please select a valid date and time.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final finalDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final campData = CampFormData(
        name: _campNameController.text.trim(),
        venue: _venueController.text.trim(),
        dateTime: finalDateTime,
        imageFile: _selectedImage,
      );

      // --- DIRECT HTTP MULTIPART REQUEST LOGIC ---
      final uri = Uri.parse('${getIt<BaseConfig>().apiUrl}/camps/create'); // Example endpoint
      final token = await getIt<StorageService>().getToken();

      var request = http.MultipartRequest('POST', uri);
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = '$token';
      }

      final storage = getIt<StorageService>();
      // Add form fields
      request.fields['name'] = campData.name;
      request.fields['venue'] = campData.venue;
      request.fields['dateTime'] = campData.dateTime.toIso8601String();
      request.fields['organizerId'] = storage.getUserId()??"";


      // Add optional image file
      if (campData.imageFile != null) {
        final file = campData.imageFile!;
        final mimeType = lookupMimeType(file.name) ?? 'application/octet-stream';

        request.files.add(http.MultipartFile.fromBytes(
          'file', // The field name your backend expects for the file
          file.bytes!,
          filename: file.name,
          contentType: MediaType.parse(mimeType),
        ));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        Fluttertoast.showToast(
          msg: "Camp created successfully!",
          backgroundColor: Colors.green,
        );
        _resetForm();
      } else {
        final error = json.decode(response.body)['message'];
        _showErrorSnackBar(error ?? 'Error: ${response.reasonPhrase}');
      }
    } catch (e) {
      if (kDebugMode) print('Error submitting camp: $e');
      _showErrorSnackBar("An unexpected error occurred. Please try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Shows a date picker dialog.
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  /// Shows a time picker dialog.
  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  /// Shows a file picker for the optional camp image.
  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result != null) setState(() => _selectedImage = result.files.first);
    } catch (e) {
      _showErrorSnackBar("Error picking file: $e");
    }
  }

  /// Displays an error message in a SnackBar.
  void _showErrorSnackBar(String message) {
    if (mounted) {
      Fluttertoast.showToast(msg: message, backgroundColor: Colors.red.shade800);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              elevation: 4,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Organize a Blood Camp",
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Fill in the details to schedule a new donation camp.",
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      _buildTextField(
                        "Camp Name",
                        _campNameController,
                        icon: Icons.campaign_outlined,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildDateTimePicker("Date", _selectedDate, _pickDate)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildDateTimePicker("Time", _selectedTime, _pickTime)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        "Venue / Place",
                        _venueController,
                        icon: Icons.location_on_outlined,
                      ),
                      const SizedBox(height: 24),
                      _buildImageUpload(),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _submitCamp,
                        child: _isLoading
                            ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                        )
                            : Text("CREATE CAMP", style: theme.textTheme.labelLarge),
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

  // --- WIDGET BUILDER METHODS ---

  Widget _buildTextField(String label, TextEditingController controller, {required IconData icon}) {
    return TextFormField(
      controller: controller,
      validator: (v) => v == null || v.isEmpty ? "Please enter $label" : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }

  Widget _buildDateTimePicker(String label, dynamic value, VoidCallback onTap) {
    String displayText = label;
    if (value is DateTime) displayText = DateFormat.yMMMd().format(value);
    if (value is TimeOfDay) displayText = value.format(context);

    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(label == "Date" ? Icons.calendar_today_outlined : Icons.access_time_outlined, size: 20),
        ),
        child: Text(
          displayText,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildImageUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.image_outlined),
          label: const Text("Upload Camp Image (Optional)"),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 45),
            foregroundColor: Theme.of(context).primaryColor,
            side: BorderSide(color: Theme.of(context).primaryColor),
          ),
          onPressed: _pickImage,
        ),
        if (_selectedImage != null)
          Padding(
            padding: const EdgeInsets.only(top: 12.0, left: 8.0),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedImage!.name,
                    style: const TextStyle(color: Colors.black54),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
