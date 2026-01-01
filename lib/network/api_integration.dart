import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../data_layer/server/model/authentication/user_model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ChatApiIntegration with ChangeNotifier {
  static var baseUrl = 'https://grozziieget.zjweiting.com:3091/CustomerService-Chat/api/dev';
  static var signUpUrl = '$baseUrl/user/signUp';
  static var signInUrl = '$baseUrl/user/signIn';
  static var updateUserImageUrl = '$baseUrl/user';
  static var updateUserUrl = '$baseUrl/address';
  static var getAllAddressUrl = '$baseUrl/user/addresses';
  static var addAddressUrl = '$baseUrl/user/newAddress';
  static var deleteAddressUrl = '$baseUrl/address';

  static Future getAllAddressById(String id) async {
    Uri fullUrl = Uri.parse('$getAllAddressUrl/$id');
    var res = await http.get(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    return res;
  }

  static Future updateUserAddress(data) async {
    Uri fullUrl = Uri.parse(updateUserUrl);
    var res = await http.put(
      fullUrl,
      body: jsonEncode(data),
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    return res;
  }

  static Future addAddress(data) async {
    Uri fullUrl = Uri.parse(addAddressUrl);
    var res = await http.post(
      fullUrl,
      body: jsonEncode(data),
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    return res;
  }

  static Future deleteAddress(String addressId) async {
    Uri fullUrl = Uri.parse('$deleteAddressUrl/$addressId');
    var res = await http.delete(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    return res;
  }

  static Future updateUser(data) async {
    Uri fullUrl = Uri.parse(updateUserImageUrl);
    var res = await http.put(
      fullUrl,
      body: jsonEncode(data),
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    return res;
  }
}

class SignInUP {
  static var baseUrl = 'https://grozziieget.zjweiting.com:3091/CustomerService-new-Chat';

  Future<void> signUp(UserModel user, BuildContext context) async {
    final url = Uri.parse('$baseUrl/api/dev/user/signUp');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user.toJson()),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        showMessage(context, responseData['message'], Colors.green);
        await _registerOnShopify(firstName: user.username, email: user.email, password: user.userPassword);
        //Navigator.pushNamed(context, SignInScreen.routeName);
      } else {
        handleError(response, context);
      }
    } catch (error) {
      showMessage(context, "An unexpected error occurred. Please try again.", Colors.red);
    }
  }

  Future<Map<String, dynamic>> signIn(String email, String password, BuildContext context) async {
    final url = Uri.parse('$baseUrl/api/dev/user/signIn');
    try {
      final response = await http.post(url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "userEmail": email,
            "userPassword": password,
          }));

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        showMessage(context, "Signed in successfully!", Colors.green);
        return responseData['data'];
      } else {
        handleError(response, context);
        throw Exception("Failed to sign in.");
      }
    } catch (error) {
      rethrow;
    }
  }

  void handleError(http.Response response, BuildContext context) {
    String message = "An error occurred.";
    switch (response.statusCode) {
      case 400:
        message = AppLocalizations.of(context)!.status400;
        break;
      case 401:
        message = AppLocalizations.of(context)!.status401;
        break;
      case 404:
        message = AppLocalizations.of(context)!.status404;
        break;
      case 409:
        message = AppLocalizations.of(context)!.status409;
        break;
      case 429:
        message = AppLocalizations.of(context)!.status429;
        break;
      case 500:
        message = AppLocalizations.of(context)!.status500;
        break;
      default:
        message = AppLocalizations.of(context)!.defaultStatus;
        break;
    }
    showMessage(context, message, Colors.red);
  }

  void showMessage(BuildContext context, String message, Color color) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: color,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  Future<bool> _registerOnShopify({
    required String firstName,
    required String email,
    required String password,
  }) async {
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

      print("Shopify Response Status: ${response.statusCode}");
      print("Shopify Response Body: ${response.body}");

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

}
