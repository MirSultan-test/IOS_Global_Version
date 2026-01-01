import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import '../../../../data_layer/server/repository/label_print/created_label_repository.dart';
import '../../../../data_layer/server/model/label_print/widget_model/server_main_container_table.dart';
import '../../../../utility/https_services/http_services.dart';

class ServerLabelModelProvider extends ChangeNotifier {
  bool _isLoading = false;
  int _selectedIndex = 0;
  bool get isLoading => _isLoading;
  int get selectedIndex => _selectedIndex;
  TextEditingController searchController = TextEditingController();

  List<ServerMainContainerTableModel> _dotFilteredDataList = [];
  List<ServerMainContainerTableModel> _sDotFilteredDataList = [];
  List<ServerMainContainerTableModel> _thermalFilteredDataList = [];

  List<ServerMainContainerTableModel> get thermalFilteredDataList => _thermalFilteredDataList;
  List<ServerMainContainerTableModel> get dotFilteredDataList => _dotFilteredDataList;
  List<ServerMainContainerTableModel> get sDotFilteredDataList => _sDotFilteredDataList;

  ServerLabelModelProvider() {
    fetchData(printerType: "Dot");
  }

  List<String> server = ["general", "retail", "home", "office", "communication"];

  Future<void> fetchData({required String printerType, String? subCategory}) async {
    try {
      _isLoading = true;

      final fetchedData =
      await CreatedLabelRepository().getMainContainer(printerType: printerType, subCategories: subCategory);
      if (fetchedData != null) {
        if (printerType == "Thermal") {
          _thermalFilteredDataList = List.from(fetchedData);
        } else if (printerType == "Dot") {
          _dotFilteredDataList = List.from(fetchedData);
        } else if (printerType == "SDot") {
          _sDotFilteredDataList = List.from(fetchedData);
        }
      }
    } catch (e) {
      debugPrint("Error fetching data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchLabels({required String printerType, required String query}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await DHttpServices.get(
          endpoint:
          'newVersion/mainContainers/filter/searchByContainerName?printerType=$printerType&containerName=$query');

      if (response.statusCode == 200) {
        _thermalFilteredDataList.clear();
        _dotFilteredDataList.clear();
        _sDotFilteredDataList.clear();
        final List<dynamic> result = json.decode(response.body)['result'];
        final List<ServerMainContainerTableModel> searchResults =
        result.map((item) => ServerMainContainerTableModel.fromJson(item)).toList();
        _thermalFilteredDataList = searchResults;
        _dotFilteredDataList = searchResults;
        _sDotFilteredDataList = searchResults;
      }
    } catch (e) {
      debugPrint("Error searching labels: $e");
      _thermalFilteredDataList = [];
      _dotFilteredDataList = [];
      _sDotFilteredDataList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateSelectedIndex({required int index, required String printerType}) async {
    _isLoading = true;
    notifyListeners();
    _selectedIndex = index;
    if (index == 0) {
      fetchData(printerType: printerType);
    } else {
      fetchData(printerType: printerType, subCategory: server[index - 1]);
    }
    notifyListeners();
  }

  Future<void> deleteServerWidgetItem({required int mainContainerId, required String printerType}) async {
    bool isSuccess = await CreatedLabelRepository().serverDeleteMainContainerItem(mainContainerId);
    if (isSuccess) {
      DSnackBar.successSnackBar(title: "Successfully Delete item");
      _thermalFilteredDataList
          .removeWhere((container) => container.id == mainContainerId);
      _dotFilteredDataList
          .removeWhere((container) => container.id == mainContainerId);
      notifyListeners();
    } else {
      DSnackBar.informationSnackBar(title: "Item does not delete");
    }
  }
}
