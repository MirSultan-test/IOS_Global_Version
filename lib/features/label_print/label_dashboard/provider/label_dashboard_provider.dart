import 'package:flutter/material.dart';
import '../../../../data_layer/local/model/local_main_widget_container_model.dart';
import '../../../../data_layer/local/repository/insert_local_data_class.dart';
import '../../../../data_layer/local/database/template_database_helper.dart';

class LabelDashboardProvider extends ChangeNotifier {
  List<MainContainerModelClass> _dotLocalList = [];
  List<MainContainerModelClass> _thermalLocalList = [];
  List<MainContainerModelClass> _dotFilteredDataList = [];
  List<MainContainerModelClass> _thermalFilteredDataList = [];

  List<MainContainerModelClass> _sDotLocalList = [];
  List<MainContainerModelClass> _sDotFilteredDataList = [];

  List<MainContainerModelClass> get dotFilteredDataList => _dotFilteredDataList;
  List<MainContainerModelClass> get thermalFilteredDataList => _thermalFilteredDataList;
  List<MainContainerModelClass> get sDotFilteredDataList => _sDotFilteredDataList;

  Future<void> fetchLoadData() async {
    try {
      List<MainContainerModelClass> data = await LocalDataBaseSave.retrieveAllMainContainers();

      if (data.isNotEmpty) {
        _thermalLocalList = data.where((item) => item.printerType == 'Thermal').toList();
        _thermalFilteredDataList = List.from(_thermalLocalList);

        _dotLocalList = data.where((item) => item.printerType == 'Dot').toList();
        _dotFilteredDataList = List.from(_dotLocalList);

        _sDotLocalList = data.where((item) => item.printerType == 'SDot').toList();
        _sDotFilteredDataList = List.from(_sDotLocalList);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error retrieving containers: $e');
    }
  }

  void thermalDeleteData(int containerId) async {
    try {
      await LocalDataBaseSave.deleteMainContainer(containerId);
      _thermalFilteredDataList.removeWhere((container) => container.id == containerId);
      await fetchLoadData();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting container: $e');
    }
  }

  void dotDeleteData(int containerId) async {
    try {
      await LocalDataBaseSave.deleteMainContainer(containerId);
      dotFilteredDataList.removeWhere((container) => container.id == containerId);
      await fetchLoadData();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting container: $e');
    }
  }

  void sDotDeleteData(int containerId) async {
    try {
      await LocalDataBaseSave.deleteMainContainer(containerId);
      sDotFilteredDataList.removeWhere((container) => container.id == containerId);
      await fetchLoadData();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting container: $e');
    }
  }

  @override
  void dispose() {
    TemplateDatabaseHelper.closeDatabase();
    super.dispose();
  }
}
