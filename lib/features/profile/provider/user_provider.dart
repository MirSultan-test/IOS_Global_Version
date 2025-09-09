import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../data_layer/server/model/user/user_model.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../utility/snackbar_toast/snack_bar.dart';

class UserProvider with ChangeNotifier {
  List<AddressModel> addresses = [];

  static var baseUrl = 'https://grozziieget.zjweiting.com:3091/CustomerService-Chat/api/dev';

  static var signUpUrl = '$baseUrl/user/signUp';

  static var signInUrl = '$baseUrl/user/signIn';

  static var getUserAddressUrl = '$baseUrl/user/addresses';

  static var updateUserImageUrl = '$baseUrl/user';
  static var updateUserUrl = '$baseUrl/address';

  static var getAllAddressUrl = '$baseUrl/user/addresses';

  static var addAddressUrl = '$baseUrl/user/newAddress';
  static var deleteAddressUrl = '$baseUrl/address';
  static var deleteUser = '$baseUrl/user';

  Future<bool> updateUserAddress(data) async {
    Uri fullUrl = Uri.parse(updateUserUrl);
    var res = await http.put(
      fullUrl,
      body: jsonEncode(data),
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (res.statusCode == 200) {
      try {
        addresses.clear();
        Uri fullUrl = Uri.parse('$getUserAddressUrl/${int.parse(LocalData.userId)}');
        var res = await http.get(
          fullUrl,
          headers: {
            'Content-type': 'application/json',
            'Accept': 'application/json',
          },
        );

        var body = json.decode(res.body);

        for (var item in body) {
          addresses.add(AddressModel.fromJson(item));
        }
        notifyListeners();
        return true;
      } catch (e) {
        return false;
      }
    }

    notifyListeners();

    return false;
  }

  Future<bool> addAddress(data, BuildContext context) async {
    Uri fullUrl = Uri.parse(addAddressUrl);
    var res = await http.post(
      fullUrl,
      body: jsonEncode(data),
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    if (res.statusCode == 200) {
      addresses.clear();
      var body = json.decode(res.body);
      try {
        for (var item in body['addresses']) {
          addresses.add(AddressModel.fromJson(item));
        }
        notifyListeners();
        return true;
      } catch (e) {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.addressAddedFailed);
        return false;
      }
    }
    notifyListeners();
    return false;
  }

  Future deleteAddress(int addressId) async {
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

  Future<void> getUserAddress(String userId) async {
    addresses.clear();
    Uri fullUrl = Uri.parse('$getUserAddressUrl/${int.parse(userId)}');
    var res = await http.get(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );

    var body = json.decode(res.body);

    for (var item in body) {
      addresses.add(AddressModel.fromJson(item));
    }
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    Uri fullUrl = Uri.parse('$deleteUser/${LocalData.userId}');
    await http.delete(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<void> getUserLocation() async {
    Uri fullUrl = Uri.parse('');
    var res = await http.get(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );

    var body = json.decode(res.body);

    for (var item in body) {
      addresses.add(AddressModel.fromJson(item));
    }
    notifyListeners();
  }
}
