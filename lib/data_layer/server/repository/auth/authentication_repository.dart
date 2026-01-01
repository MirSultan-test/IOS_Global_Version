import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../model/authentication/user_model.dart';
import 'package:com.grozziie.printer/utility/env.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../utility/https_services/http_services.dart';

class AuthenticationRepository {
  /// created account
  Future<Map<String, dynamic>?> signUp(UserModel user) async {
    try {
      // Make the POST request
      final response = await DHttpServices.post(type: "p", endpoint: 'api/dev/user/signUp2', data: user.toJson());

      // Check if status is 'success' in the response
      if (response['status'] == 'success') {
        await _registerOnShopify(firstName: user.username, email: user.email, password: user.userPassword);
      }

      return response;
    } catch (error) {
      debugPrint("An unexpected error occurred. Please try again. ${error.toString()}");
      return null;
    }
  }

  /// shopify created account
  Future<bool> _registerOnShopify({required String firstName, required String email, required String password}) async {
    const shopifyUrl = "https://1f9df1-0f.myshopify.com/api/2024-10/graphql.json";
    const shopifyToken = "5bbfc42ac66eb2aa94883957459d43cb";

    final body = {
      "query":
          "mutation customerCreate(\$input: CustomerCreateInput!) { customerCreate(input: \$input) { customer { firstName lastName email phone acceptsMarketing } customerUserErrors { field message code } } }",
      "variables": {
        "input": {
          "firstName": firstName,
          "lastName": "",
          "email": email,
          "password": password,
          "acceptsMarketing": true
        }
      }
    };

    try {
      final response = await http.post(
        Uri.parse(shopifyUrl),
        headers: {
          "Content-Type": "application/json",
          "X-Shopify-Storefront-Access-Token": shopifyToken,
        },
        body: jsonEncode(body),
      );
      debugPrint("Shopify Response Status: ${response.statusCode}");
      debugPrint("Shopify Response Body: ${response.body}");
      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);

        if (responseBody['data']['customerCreate']['customerUserErrors'].isEmpty) {
          return true; // Successful registration
        } else {
          final errors =
              responseBody['data']['customerCreate']['customerUserErrors'].map((e) => e['message']).join(', ');
          throw Exception("Shopify Error: $errors");
        }
      } else {
        throw Exception("HTTP Error: ${response.statusCode} - ${response.reasonPhrase}");
      }
    } catch (e) {
      debugPrint("Shopify Registration Error: $e");
      return false;
    }
  }

  /// login account
  Future<Map<String, dynamic>?> signIn({required String email, required String password}) async {
    try {
      final data = {"userEmail": email, "userPassword": password};

      // Make the POST request
      final response = await DHttpServices.post(type: "p", endpoint: 'api/dev/user/signIn2', data: data);

      return response;
    } catch (error) {
      debugPrint("An unexpected error occurred. Please try again. ${error.toString()}");
      return null;
    }
  }

  /*Future<String?> _loginOnShopify({required String email, required String password}) async {
    const shopifyUrl = "https://1f9df1-0f.myshopify.com/api/2024-10/graphql.json";
    const shopifyToken = "5bbfc42ac66eb2aa94883957459d43cb";

    final body = {
      "query":
          "mutation customerAccessTokenCreate(\$input: CustomerAccessTokenCreateInput!) { customerAccessTokenCreate(input: \$input) { customerAccessToken { accessToken expiresAt } customerUserErrors { field message code } } }",
      "variables": {
        "input": {
          "email": email,
          "password": password,
        }
      }
    };

    try {
      final response = await http.post(
        Uri.parse(shopifyUrl),
        headers: {
          "Content-Type": "application/json",
          "X-Shopify-Storefront-Access-Token": shopifyToken,
        },
        body: jsonEncode(body),
      );

      debugPrint("Shopify Login Response Status: ${response.statusCode}");
      debugPrint("Shopify Login Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final userErrors = responseBody['data']['customerAccessTokenCreate']['customerUserErrors'];

        if (userErrors.isEmpty) {
          final accessToken = responseBody['data']['customerAccessTokenCreate']['customerAccessToken']['accessToken'];
          return accessToken; // Successful login
        } else {
          final errors = userErrors.map((e) => e['message']).join(', ');
          throw Exception("Shopify Login Error: $errors");
        }
      } else {
        throw Exception("HTTP Error: ${response.statusCode} - ${response.reasonPhrase}");
      }
    } catch (e) {
      debugPrint("Shopify Login Error: $e");
      return null;
    }
  }*/

  void updateUserData({required BuildContext context, required String imageData}) async {
    try {
      var data = {'userId': LocalData.userId, 'photo': imageData};
      final response = await http.put(Uri.parse('${Env.pBaseUrl}/api/dev/user'),
          headers: {'Content-Type': 'application/json'}, body: json.encode(data));
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['photo'] != null) {
          String base64Photo = responseData['photo'];

          // Ensure Base64 string is properly padded
          while (base64Photo.length % 4 != 0) {
            base64Photo += "=";
          }
          await LocalData.saveLocalData("photo", base64Photo);
        }

        if (!context.mounted) return;
        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.photoUpdateSuccessful);
      }
    } catch (error) {
      debugPrint('Internal Server Error ${error.toString()}');
    }
  }

  Future<http.Response?> deleteUser() async {
    try {
      // Make the POST request
      final response = await DHttpServices.delete(type: "p", endpoint: "api/dev/user/${LocalData.userId}");

      return response;
    } catch (error) {
      debugPrint("An unexpected error occurred. Please try again. ${error.toString()}");
      return null;
    }
  }
}
