import 'dart:convert';
import 'package:com.grozziie.printer/utility/env.dart';
import 'package:flutter/material.dart';
import '../../../../utility/internet_manager/network_manager.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import '../../model/document_print/dot_model_class.dart';
import '../../model/label_print/printer_model.dart';
import '../../model/product/product_model.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/https_services/http_services.dart';
import '../../model/video/video_model.dart';
import 'package:http/http.dart' as http;

class ProductRepository extends ChangeNotifier {
  bool isLoading = false;
  List<ProductModel> eventProducts = [];

  // home page slider
  List<String> homeSliderImage = [];
  List<String> homeSliderProductLink = [];
  List<String> homeSliderProductMark = [];
  List<int> homeLinkMark = [];

  List<String> thermalSliderImage = [];
  List<String> thermalSliderProductLink = [];
  List<int> thermalLinkMark = [];
  List<String> dotSliderImage = [];
  List<String> dotSliderProductLink = [];
  List<int> dotLLinkMark = [];
  List<String> attendanceSliderImage = [];
  List<String> attendanceSliderProductLink = [];
  List<int> attendanceLinkMark = [];

  List<ProductModel> recommendProduct = [];
  List<ProductModel> thermalPrinterList = [];
  List<ProductModel> dotPrinterList = [];
  List<ProductModel> attendanceMachineList = [];

  List<VideoModel> allVideosUrlList = [];

  String discountCode = '';
  int discountPercent = 0;

  ProductRepository() {
    initData();
  }

  initData() async {
    await clearList();
    await getEventProduct();
    await geDiscountOffer();
    await getVideosUrl();
    await getThermalProduct();
    await getDotProduct();
    await getAttendanceProduct();
    await getPowerBankVoltageAndSave();
    await getAttendanceModelAndSave();
    await getPowerBankModelAndSave();
    await getFaceAtttendanceModelAndSave();
    await getOnlinePrinterModelAndSave();
    await getSDotModelAndSave();
  }

  Future<void> getEventProduct() async {
    try {
      isLoading = true;
      notifyListeners();

      final isConnected = await InternetManager.instance.isConnected();
      if (!isConnected) {
        DSnackBar.errorSnackBar(title: "No Internet Connection");
        isLoading = false;
        notifyListeners();
        return;
      }

      final response = await DHttpServices.get(endpoint: 'eventProducts/country/${LocalData.languageCode}');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        eventProducts = jsonData.map((item) => ProductModel.fromJson(item)).toList();
        await getSliderImage();
      }
    } catch (error) {
      debugPrint("Error fetching eventProducts: ${error.toString()}");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> geDiscountOffer() async {
    final url = Uri.parse('${Env.shopifyApi}shopify/customer-segment-email/${LocalData.userEmail}');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final topSegment = data['topSegment'];

        discountCode = topSegment['code'] ?? '';
        discountPercent = topSegment['percentage'] ?? 0;

        notifyListeners();
      } else {
        debugPrint('❌Failed with status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
    }
  }

  Future<void> getSliderImage() async {
    homeSliderImage.clear();
    thermalSliderImage.clear();
    dotSliderImage.clear();
    final nativeFlag = await LocalData.getLocalData<String>('nativeFlag') ?? 'A9999';
    print('nativeFlag $nativeFlag');

    for (var item in eventProducts) {
      switch (item.productImgRemark) {
        case '9':
          if (item.slideImageMark == nativeFlag) {
            homeSliderImage.add(item.productImg!);
            homeSliderProductLink.add(item.link ?? "");
            homeLinkMark.add(item.mark ?? 0);
          }
          break;

        case '2':
          recommendProduct.add(item);
          break;

        case '4':
          thermalSliderImage.add(item.productImg!);
          thermalSliderProductLink.add(item.link ?? "");
          thermalLinkMark.add(item.mark ?? 0);
          break;

        case '5':
          dotSliderImage.add(item.productImg!);
          dotSliderProductLink.add(item.link ?? "");
          dotLLinkMark.add(item.mark ?? 0);
          break;

        case '6':
          attendanceSliderImage.add(item.productImg!);
          attendanceSliderProductLink.add(item.link ?? "");
          attendanceLinkMark.add(item.mark ?? 0);
          break;
      }
      notifyListeners();
    }
  }

  Future<void> getThermalProduct() async {
    try {
      var response = await DHttpServices.get(endpoint: 'mallProducts/region/Thermal Printer/${LocalData.languageCode}');
      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        thermalPrinterList = jsonData.map((item) => ProductModel.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (error) {
      debugPrint("Error fetching mall Thermal Printer Products : ${error.toString()}");
    }
  }

  Future<void> getDotProduct() async {
    try {
      var response = await DHttpServices.get(endpoint: 'mallProducts/region/Dot Printer/${LocalData.languageCode}');
      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        dotPrinterList = jsonData.map((item) => ProductModel.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (error) {
      debugPrint("Error fetching mall Dot Printer Products : ${error.toString()}");
    }
  }

  Future<void> getAttendanceProduct() async {
    try {
      var response = await DHttpServices.get(endpoint: 'mallProducts/region/Attendance Machine/${LocalData.languageCode}');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        attendanceMachineList = jsonData.map((item) => ProductModel.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (error) {
      debugPrint("Error fetching mall Attendance Printer Products : ${error.toString()}");
    }
  }

  /* Future<void> getVideosUrl() async {
    try {
      var response = await DHttpServices.get(endpoint: 'showingVideo/${LocalData.languageCode}');

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<dynamic> jsonData = jsonResponse['data'];
        allVideosUrlList = jsonData.map((item) => VideoModel.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (error) {
      debugPrint("Error fetching Videos url : ${error.toString()}");
    }
  }*/

  Future<void> getVideosUrl() async {
    try {
      var response = await DHttpServices.get(
        endpoint: 'showingVideo/${LocalData.languageCode}',
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body) as Map<String, dynamic>;
        final jsonData = jsonResponse['data'];

        if (jsonData is List) {
          allVideosUrlList = jsonData.map((item) => VideoModel.fromJson(item)).toList();
        } else {
          allVideosUrlList = [];
        }

        notifyListeners();
      }
    } catch (error) {
      debugPrint("Error fetching Videos url : $error");
    }
  }

  Future<void> getPowerBankVoltageAndSave() async {
    try {
      // Fetch the list of model names asynchronously
      List<String> modelNames = await fetchPowerBankModels();

      for (int i = 0; i < modelNames.length; i++) {
        final modelName = modelNames[i];

        // Call the second API with the model name
        final response = await DHttpServices.get(type: "z", endpoint: "voltageDetails/$modelName");

        if (response.statusCode == 200) {
          final data = json.decode(response.body)['data'];

          // Save the data to SharedPreferences
          LocalData.saveLocalData<String>(modelName, json.encode(data));

          //print('Battery data saved for $modelName');
        } else {
          throw Exception('Failed to load battery data for $modelName');
        }
      }
    } catch (e) {
      debugPrint('Error fetching battery data: $e');
    }
  }

  Future<List<String>> fetchPowerBankModels() async {
    final response = await DHttpServices.get(type: "z", endpoint: 'powerBankModels');

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'];
      List<String> models = [];
      for (var item in data) {
        models.add(item['model_number']);
      }
      return models;
    } else {
      throw Exception('Failed to load power bank models');
    }
  }

  Future<void> getAttendanceModelAndSave() async {
    try {
      final response = await DHttpServices.get(type: "z", endpoint: "attendanceMachine/version/global");

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        // Save the data to SharedPreferences
        LocalData.saveLocalData<String>('attModel', json.encode(data));

        //print('Attendance model data saved for $data');
      } else {
        throw Exception('Failed to Attendance model data');
      }
    } catch (e) {
      debugPrint('Error fetching battery data: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchAttModels() async {
    String? jsonStr = await LocalData.getLocalData<String>('attModel');
    if (jsonStr != null) {
      return List<Map<String, dynamic>>.from(json.decode(jsonStr));
    }
    return [];
  }

  Future<void> getPowerBankModelAndSave() async {
    try {
      final response = await DHttpServices.get(type: "z", endpoint: "powerBank/version/china");

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        // Save the data to SharedPreferences
        LocalData.saveLocalData<String>('powerBankModel', json.encode(data));

        //print('Attendance model data saved for $data');
      } else {
        throw Exception('Failed to powerBank model data');
      }
    } catch (e) {
      debugPrint('Error fetching battery data: $e');
    }
  }

  Future<void> getFaceAtttendanceModelAndSave() async {
    try {
      final response = await DHttpServices.get(type: "z", endpoint: "faceAttendance/version/global");

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        print('### data : $data');
        // Save the data to SharedPreferences
        LocalData.saveLocalData<String>('faceAttendance', json.encode(data));

        //print('Attendance model data saved for $data');
      } else {
        throw Exception('Failed to faceAttendance data');
      }
    } catch (e) {
      debugPrint('Error fetching faceAttendance: $e');
    }
  }

  Future<void> getOnlinePrinterModelAndSave() async {
    try {
      final response = await DHttpServices.get(type: "z", endpoint: "onlinePrinter/version/global");

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        print('### data : $data');
        // Save the data to SharedPreferences
        LocalData.saveLocalData<String>('onlinePrinter', json.encode(data));

        //print('Attendance model data saved for $data');
      } else {
        throw Exception('Failed to onlinePrinter data');
      }
    } catch (e) {
      debugPrint('Error fetching onlinePrinter: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchPowerBankModelForNative() async {
    String? jsonStr = await LocalData.getLocalData<String>('powerBankModel');
    if (jsonStr != null) {
      return List<Map<String, dynamic>>.from(json.decode(jsonStr));
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchFaceAtttendanceModelForNative() async {
    String? jsonStr = await LocalData.getLocalData<String>('faceAttendance');
    if (jsonStr != null) {
      return List<Map<String, dynamic>>.from(json.decode(jsonStr));
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchOnlinePrinterModelForNative() async {
    String? jsonStr = await LocalData.getLocalData<String>('onlinePrinter');
    if (jsonStr != null) {
      return List<Map<String, dynamic>>.from(json.decode(jsonStr));
    }
    return [];
  }

  Future<void> getSDotModelAndSave() async {
    try {
      final response = await DHttpServices.get(type: "z", endpoint: "smartDot/version/china");

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        // Save the data to SharedPreferences
        LocalData.saveLocalData<String>('smartDotModel', json.encode(data));

        //print('Attendance model data saved for $data');
      } else {
        throw Exception('Failed to smartDot model data');
      }
    } catch (e) {
      debugPrint('Error fetching battery data: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchSmartDotModelForNative() async {
    String? jsonStr = await LocalData.getLocalData<String>('smartDotModel');
    if (jsonStr != null) {
      return List<Map<String, dynamic>>.from(json.decode(jsonStr));
    }
    return [];
  }

  Future<void> clearList() async {
    discountCode = '';
    discountPercent = 0;
    eventProducts.clear();
    homeSliderImage.clear();
    thermalSliderImage.clear();
    dotSliderImage.clear();
    attendanceSliderImage.clear();
    homeSliderProductLink.clear();
    dotSliderProductLink.clear();
    thermalSliderProductLink.clear();
    attendanceSliderProductLink.clear();
    recommendProduct.clear();
    thermalPrinterList.clear();
    dotPrinterList.clear();
    attendanceMachineList.clear();
  }
}

List<PrintModelClass> printModels = [];

List<DotPrintModelClass> dotPrintModels = [];

Future<List<PrintModelClass>> fetchModelInfo() async {
  try {
    final response = await DHttpServices.get(endpoint: "allModelInfo");

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      LocalData.saveLocalData<String>('thermalFullList', json.encode(jsonResponse));

      LocalData.saveLocalData<String>('thermalList', json.encode(jsonResponse.map((e) => e['modelNo']).toList()));

      List<PrintModelClass> models = jsonResponse.map((model) => PrintModelClass.fromJson(model)).toList();

      // Save data locally
      await PrintModelClass.saveToLocal(models);

      return models;
    } else {
      debugPrint('API call failed with status code: ${response.statusCode}');
      return await PrintModelClass.loadFromLocal();
    }
  } catch (e) {
    debugPrint('Failed to load model info from API: $e');
    return await PrintModelClass.loadFromLocal();
  }
}

Future<List<DotPrintModelClass>> getDotHeightModel() async {
  try {
    // Call the API to fetch data
    final response = await http.get(Uri.parse('${Env.zBaseUrl}/allWifiModelInfo'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);

      // Convert JSON response to a list of DotPrintModelClass
      List<DotPrintModelClass> models = jsonResponse.map((model) => DotPrintModelClass.fromJson(model)).toList();
      // Save the data to SharedPreferences
      LocalData.saveLocalData<String>('dotList', json.encode(jsonResponse.map((e) => e['modelNo']).toList()));

      LocalData.saveLocalData<String>('dotFullList', json.encode(jsonResponse));

      // Save data locally
      await DotPrintModelClass.saveToLocal(models);

      return models;
    } else {
      DSnackBar.errorSnackBar(title: 'API call failed with status code: ${response.statusCode}');
      debugPrint('API call failed with status code: ${response.statusCode}');

      // Load data from local storage on failure
      return await DotPrintModelClass.loadFromLocal();
    }
  } catch (e) {
    debugPrint('Failed to load model info from API: $e');
    return await DotPrintModelClass.loadFromLocal();
  }
}
