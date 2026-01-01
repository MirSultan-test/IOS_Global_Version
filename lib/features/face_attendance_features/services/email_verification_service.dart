import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../utility/env.dart';

class EmailVerificationService{


  Future<bool> addAlternateEmail({
    required String email,
    required String password,
    required String alternateEmail,
  }) async {
    final String baseUrl = "${Env.pBaseUrl}/api/v1/user/alternate-email/add";

    final Uri url = Uri.parse(
      "$baseUrl?email=$email&password=$password&alternateEmail=$alternateEmail",
    );

    try {
      final response = await http.post(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Success: $data");
        return true;
      } else {
        print("Failed: ${response.statusCode} ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }


  Future<bool> resendVerification({
    required String email,
    required String password,
  }) async {
    const String baseUrl =
        "${Env.pBaseUrl}/api/v1/user/resend-verification";

    final Uri url = Uri.parse(
      "$baseUrl?email=$email&password=$password",
    );

    try {
      final response = await http.post(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Verification resent: $data");
        return true;
      } else {
        print("Failed: ${response.statusCode} → ${response.body}");
        return false;
      }
    } catch (error) {
      print("Error: $error");
      return false;
    }
  }
  //
  // Future<bool> verifyUser({required String code}) async {
  //   const String baseUrl =
  //       "${Env.pBaseUrl}/api/v1/user/verify";
  //
  //   final Uri url = Uri.parse("$baseUrl?code=$code");
  //
  //   try {
  //     final response = await http.post(url);
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       print("Verification success: $data");
  //       return true;
  //     } else {
  //       print("Failed: ${response.statusCode} → ${response.body}");
  //       return false;
  //     }
  //   } catch (e) {
  //     print("Error: $e");
  //     return false;
  //   }
  // }

  Future<bool> verifyUser({required String code}) async {
    const String baseUrl = "${Env.pBaseUrl}/api/v1/user/verify";
    final Uri url = Uri.parse("$baseUrl?code=$code");

    print("url : $url");
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Safely decode JSON
        final data = jsonDecode(response.body);
        print("Verification success: $data");
        return true;
      } else {
        print("Verification failed: ${response.statusCode} → ${response.body}");
        return false;
      }
    } catch (e, stackTrace) {
      print("Error during verification: $e");
      print(stackTrace);
      return false;
    }
  }

  Future<bool> forgotPassword({required String email}) async {
    const String baseUrl =
        "${Env.pBaseUrl}/api/dev/user/forgot-password";

    final Uri url = Uri.parse("$baseUrl?email=$email");

    try {
      final response = await http.post(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Forgot password request success: $data");
        return true;
      } else {
        print("Failed: ${response.statusCode} → ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }
}