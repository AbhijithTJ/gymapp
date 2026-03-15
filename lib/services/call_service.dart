import 'package:url_launcher/url_launcher.dart';

class CallService {
  // Make a phone call
  Future<bool> makeCall(String phoneNumber) async {
    try {
      // Remove any spaces or special characters from phone number
      final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      if (cleanedNumber.isEmpty) {
        throw 'Invalid phone number';
      }

      final Uri launchUri = Uri(
        scheme: 'tel',
        path: cleanedNumber,
      );

      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
        return true;
      } else {
        throw 'Could not launch phone call';
      }
    } catch (e) {
      throw 'Error making call: $e';
    }
  }

  // Send SMS
  Future<bool> sendSMS(String phoneNumber, {String? message}) async {
    try {
      final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      if (cleanedNumber.isEmpty) {
        throw 'Invalid phone number';
      }

      final Uri launchUri = Uri(
        scheme: 'sms',
        path: cleanedNumber,
        queryParameters: {
          if (message != null) 'body': message,
        },
      );

      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
        return true;
      } else {
        throw 'Could not launch SMS';
      }
    } catch (e) {
      throw 'Error sending SMS: $e';
    }
  }

  // Validate phone number
  bool isValidPhoneNumber(String phoneNumber) {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    return cleanedNumber.length >= 10;
  }

  // Format phone number for display
  String formatPhoneNumber(String phoneNumber) {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanedNumber.length == 10) {
      return '(${cleanedNumber.substring(0, 3)}) ${cleanedNumber.substring(3, 6)}-${cleanedNumber.substring(6)}';
    } else if (cleanedNumber.length == 11) {
      return '+${cleanedNumber.substring(0, 1)} (${cleanedNumber.substring(1, 4)}) ${cleanedNumber.substring(4, 7)}-${cleanedNumber.substring(7)}';
    }
    
    return phoneNumber;
  }
}
