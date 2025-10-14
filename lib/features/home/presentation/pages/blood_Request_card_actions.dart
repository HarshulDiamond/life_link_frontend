import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../app/widgets/icon_button.dart';
import '../../../../core/app_config.dart';
import '../../../../core/di/service_locator.dart';
import 'blood_request_response.dart';

class RequestActions extends StatefulWidget {
  final Request request;

  const RequestActions({super.key, required this.request});

  @override
  State<RequestActions> createState() => _RequestActionsState();
}

class _RequestActionsState extends State<RequestActions> {
  bool _isDownloading = false;

  /// 1. Downloads the prescription file from S3, saves it locally, and opens it.
  Future<void> _downloadAndOpenFile() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      // --- STEP 1: Get the secure, pre-signed URL from your backend ---
      final fullUrl = widget.request.doctorPrescriptionUrl;
      if (fullUrl?.isEmpty??false) {
        throw Exception("Prescription URL is missing.");
      }
      final fileKey = fullUrl?.split('.com/').last;

      final baseUrl = getIt<BaseConfig>().apiUrl;
      final backendUri = Uri.parse('$baseUrl/blood/request/file/$fileKey');
      final presignResponse = await http.get(backendUri);

      if (presignResponse.statusCode != 200) {
        final error = json.decode(presignResponse.body)['message'];
        throw Exception(error ?? 'Failed to get secure link');
      }

      final data = json.decode(presignResponse.body);
      final secureDownloadUrl = Uri.parse(data['url']);

      // --- STEP 2: Download the file using the secure URL ---
      final headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/58.0.3029.110 Safari/537.36'
      };
      final fileResponse = await http.get(secureDownloadUrl, headers: headers);

      if (fileResponse.statusCode != 200) {
        throw Exception('Download failed: Status Code ${fileResponse.statusCode}');
      }

      // --- STEP 3: Save and open the file ---
      final tempDir = await getDownloadsDirectory();
      final fileName = fullUrl?.split('/').last;
      final filePath = '${tempDir?.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(fileResponse.bodyBytes);

      Fluttertoast.showToast(msg: "Download complete. Opening file...");

      // *** FIX: This is how you open the file. ***
      final result = await OpenFile.open(filePath);
      if (result.type != ResultType.done) {
        // This toast gives the user feedback if no app can open the file
        Fluttertoast.showToast(msg: 'Could not open file: ${result.message}');
      }

    } catch (e) {
      Fluttertoast.showToast(msg: "Error: ${e.toString()}");
    } finally {
      setState(() => _isDownloading = false);
    }
  }



  /// 2. Shares a pre-formatted message about the blood request.
  Future<void> _shareRequest() async {
    final req = widget.request;
    final message = """
*Urgent Blood Request*

Patient Name: ${req.patientName}
Blood Group Required: ${req.bloodGroup?.replaceAll('_', ' ')}
Units Required: ${req.unitsRequired}
Hospital: ${req.hospitalName}, ${req.hospitalAddress}
Contact: ${req.requester?.phoneNumber}

Please help save a life. Shared via Blood Near By App.
""";

    print('Sharing message:\n$message');

    if (message.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Nothing to share!");
      return;
    }
    await Clipboard.setData(ClipboardData(text: message));
    Fluttertoast.showToast(msg: "Copied!");
    // Share.share(message);
  }


  Future<void> _openLocationInMaps() async {
    try {
      final coords = widget.request.location?.coordinates;
      final lat = coords?[1];
      final lng = coords?[0];

      if (lat == null || lng == null) {
        Fluttertoast.showToast(msg: "Location not available.");
        return;
      }

      final mapUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
      print('Map URL: $mapUrl');

      final launched = await launchUrlString(
        mapUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        throw 'Could not open the map.';
      }
    } catch (e) {
      print('Map open error: $e');
      Fluttertoast.showToast(msg: "Error: ${e.toString()}");
    }
  }





  Future<void> _makePhoneCall() async {
    try {
      final phoneNumber = widget.request.requester?.phoneNumber;
      if (phoneNumber == null || phoneNumber.isEmpty) {
        Fluttertoast.showToast(msg: "Phone number not available");
        return;
      }

      // Copy to clipboard
      await Clipboard.setData(ClipboardData(text: phoneNumber));
      Fluttertoast.showToast(msg: "Phone number copied to clipboard");

      final phoneUri = Uri(scheme: 'tel', path: phoneNumber);
      print('Dialing: $phoneUri');

      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        throw 'Could not open the dialer.';
      }
    } catch (e) {
      print('Phone call error: $e');
      Fluttertoast.showToast(msg: "Error: ${e.toString()}");
    }
  }



  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: IconTextButton(
                color: Colors.black87,
                icon: _isDownloading
                    ? Icons.downloading_rounded
                    : Icons.description_outlined,
                text: _isDownloading ? 'Downloading...' : 'Prescription',
                onPressed: _downloadAndOpenFile,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: IconTextButton(
                color: Colors.blue.shade700,
                icon: Icons.share_outlined,
                text: 'Share',
                onPressed: _shareRequest,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: IconTextButton(
                color: Colors.green.shade700,
                icon: Icons.location_on_outlined,
                text: 'View Location',
                onPressed: _openLocationInMaps,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: IconTextButton(
                color: Colors.red.shade700,
                icon: Icons.call_outlined,
                text: 'Contact',
                onPressed: _makePhoneCall,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
