import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_link/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:life_link/features/auth/presentation/bloc/auth_event.dart';
import 'package:life_link/features/auth/presentation/bloc/auth_state.dart';
import 'package:life_link/features/home/presentation/pages/home_screen.dart';
import 'package:life_link/features/home/presentation/pages/resgistration_form.dart';
import 'package:pinput/pinput.dart';

import '../../../home/presentation/pages/bood_request/bloc/blood_request_bloc.dart';

// ✅ 1. Converted to a StatefulWidget
class OTPScreen extends StatefulWidget {
  final String phoneNumber;
  final String message;
  const OTPScreen({super.key, required this.phoneNumber,required this.message});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  // ✅ 2. Declare and manage the controller's lifecycle
  late final TextEditingController otpController;

  @override
  void initState() {
    super.initState();
    otpController = TextEditingController();
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: Theme.of(context).textTheme.titleLarge,
      decoration: BoxDecoration(
        // ✅ 3. Made the default border color darker
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(12),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.red.shade700),
      borderRadius: BorderRadius.circular(8),
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Welcome to LifeLink',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        centerTitle: false,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoggedIn) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false,
            );
          } else if (state is AuthNeedsRegistration) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      RegistrationScreen(phoneNumber: widget.phoneNumber)),
                  (route) => false,
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        // ✅ 4. Wrapped in SingleChildScrollView to prevent overflow
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    (AppBar().preferredSize.height +
                        MediaQuery.of(context).viewPadding.top +
                        40),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        'We have sent the code verification to',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '+91 ${widget.phoneNumber}',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.message,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      Pinput(
                        controller: otpController,
                        length: 6,
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: focusedPinTheme,
                        pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                        showCursor: true,
                        onCompleted: (pin) {

                          context
                              .read<AuthBloc>()
                              .add(VerifyOtpEvent(otp: pin,phoneNumber: widget.phoneNumber));
                        },
                      ),
                      const SizedBox(height: 40),
                      Image.asset("assets/images/otp_image.png", height: 250),
                    ],
                  ),

                  // This Column holds the button at the bottom
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          if (state is AuthLoading) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          return ElevatedButton(
                            onPressed: () {
                              final otp = otpController.text.trim();
                              if (otp.isNotEmpty) {
                                context
                                    .read<AuthBloc>()
                                    .add(VerifyOtpEvent(otp: otp,phoneNumber: widget.phoneNumber));
                              }
                            },
                            child: Text('Verify',
                                style: Theme.of(context).textTheme.labelLarge),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}