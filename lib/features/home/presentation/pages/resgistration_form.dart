import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:life_link/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:life_link/features/home/presentation/pages/home_screen.dart';

import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../data/enums/blood_group.dart';
import '../data/modal/users.dart';
import 'bood_request/bloc/blood_request_bloc.dart';


class RegistrationScreen extends StatefulWidget {
  final String phoneNumber;
  const RegistrationScreen({super.key, required this.phoneNumber});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _dobController = TextEditingController();

  // State for dropdowns, chips, and location
  BloodGroup? _selectedBloodGroup;
  String? _selectedSex;
  String? _ageMessage;
  DateTime? _selectedDate; // ✅ State variable to hold the DateTime object
  double? latitude;
  double? longitude;
  String _locationMessage = 'Fetching location...';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.phoneNumber;
    context.read<AuthBloc>().add(GetUserCountEvent());
    _getLocation();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _pincodeController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  // --- LOGIC METHODS ---

  Future<void> _getLocation() async {
    // ... (This function remains unchanged)
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locationMessage = 'Location services are disabled.');
        _showErrorSnackBar(_locationMessage);
        // return;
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
        setState(() => _locationMessage = 'Location permissions are permanently denied.');
        _showOpenSettingsDialog();
        return;
      }
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });
    } catch (e) {
      setState(() => _locationMessage = "Failed to get location.");
      _showErrorSnackBar("Error getting location: $e");
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked; // ✅ Store the actual DateTime object
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked); // Update text for display
        _calculateAge(picked);
      });
    }
  }

  void _calculateAge(DateTime birthDate) {
    // ... (This function remains unchanged)
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    setState(() {
      _ageMessage = "You are $age years old.";
    });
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
    // ... (This function remains unchanged)
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text('This app needs location access to register donors. Please enable location permissions in your app settings.'),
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

  Future<void> _saveProfile() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) return;

    // ✅ Add validation for the selected date object
    if (_selectedDate == null) {
      _showErrorSnackBar("Please select your Date of Birth.");
      return;
    }

    if (latitude == null || longitude == null) {
      _showErrorSnackBar('Location not available. Please wait or try again.');
      await _getLocation();
      return;
    }

    setState(() => _isLoading = true);

    final userData = RegisterUserRequest(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      number: _phoneController.text.trim(),
      bloodGroup: _selectedBloodGroup?.name,
      pincode: _pincodeController.text.trim(),
      latitude: latitude,
      longitude: longitude,
      dob: _selectedDate, // ✅ Pass the DateTime object
      sex: _selectedSex,
    );

    if (mounted) {
      context.read<AuthBloc>().add(RegisterUserEvent(userData: userData));
    }
  }

  // --- VALIDATORS & WIDGET BUILDERS ---
  // ... (All validators and widget builders remain the same)
  // The rest of your file is unchanged.
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return "Please enter your Email Address";
    final emailRegex = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!emailRegex.hasMatch(value)) return "Please enter a valid email address";
    return null;
  }

  String? _validatePincode(String? value) {
    if (value == null || value.isEmpty) return "Please enter your Pincode";
    if (value.length != 6) return "Pincode must be 6 digits";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoggedIn) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
          );

        } else if (state is AuthError) {
          setState(() => _isLoading = false);
          _showErrorSnackBar(state.message);
        } else if (state is AuthLoading) {
          setState(() => _isLoading = true);
        } else if (state is AuthNeedsRegistration) {
          setState(() => _isLoading = false);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("Blood Near By"),
          backgroundColor: Colors.red.shade800,
          titleTextStyle: textTheme.titleMedium?.copyWith(color: Colors.white),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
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
                        Text(
                          "Register as a Blood Donor",
                          style: textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Your contribution can save lives. Please fill out the form below.",
                          style: textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        _buildDonorCountDisplay(),
                        const SizedBox(height: 16),
                        _buildLocationDisplay(),
                        const SizedBox(height: 20),
                        _buildField("Full Name", _nameController, icon: Icons.person_outline),
                        _buildField("Phone Number", _phoneController, icon: Icons.phone_outlined, readOnly: true),
                        _buildDateField("Date of Birth", _dobController),
                        if (_ageMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0, left: 12.0, bottom: 4.0),
                            child: Text(
                              _ageMessage!,
                              style: textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context).primaryColor, fontStyle: FontStyle.italic),
                            ),
                          ),
                        _buildSexDropdown(),
                        _buildField("Email Address", _emailController, type: TextInputType.emailAddress, icon: Icons.email_outlined, validator: _validateEmail),
                        _buildBloodGroupChips(),
                        _buildField("Pincode", _pincodeController, type: TextInputType.number, icon: Icons.pin_drop_outlined, validator: _validatePincode),
                        const SizedBox(height: 28),
                        _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                          onPressed: _saveProfile,
                          child: Text(
                            "SUBMIT REGISTRATION",
                            style: textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDonorCountDisplay() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthNeedsRegistration && state.totalUsersCount != null) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.2))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_alt_outlined, color: Theme.of(context).primaryColor, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    "Join ${state.totalUsersCount}+ Happy Donors!",
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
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
              latitude != null && longitude != null
                  ? "Location: ${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}"
                  : _locationMessage,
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
        bool readOnly = false,
        FormFieldValidator<String>? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        readOnly: readOnly,
        validator:
        validator ?? (v) => v == null || v.isEmpty ? "Please enter your $label" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
        ),
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        onTap: _selectDate,
        validator: (v) => v == null || v.isEmpty ? "Please select your $label" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
          hintText: 'YYYY-MM-DD',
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
        validator: (value) => value == null ? 'Please select your sex' : null,
      ),
    );
  }

// inside _RegistrationScreenState class...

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
                  "Blood Group",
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
                    labelPadding:
                    const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                    selected: isSelected,

                    // ✅ --- THE FIX ---
                    // Hide the checkmark for a cleaner UI. The color change is enough.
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