import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../model_class/server_main_container_model.dart';
import '../model_class/server_widget_container_model.dart';
import '../model_class/local_main_widget_container_model.dart';
import '../model_class/local_widget_container_model.dart';

class ServerApiIntegration {
  final mainContainerPostUrl = "https://jiapuv.com:8033/tht/mainContainers/add";

  final widgetContainerPostUrl = "https://jiapuv.com:8033/tht/widgetContainers/add";

  final mainContainerGetUrl = "https://jiapuv.com:8033/tht/mainContainers";

  String getMainContainerId(int mainContainerId) =>
      "https://jiapuv.com:8033/tht/mainContainers/get/main/$mainContainerId";

  String updateMainContainerById(int mainContainerId) =>
      "https://jiapuv.com:8033/tht/mainContainers/update/$mainContainerId";

  String widgetContainerGetUrl(int mainContainerId) =>
      "https://jiapuv.com:8033/tht/widgetContainers/getMain/$mainContainerId";

  String deleteMainContainer(int mainContainerId) =>
      "https://jiapuv.com:8033/tht/mainContainers/delete/$mainContainerId";

  String deleteWidgetContainer(int mainContainerId) =>
      "https://jiapuv.com:8033/tht/widgetContainers/multiDelete/$mainContainerId";

  Future<http.Response> postMainContainer(MainContainerModelClass mainContainer) async {
    return await http.post(
      Uri.parse(mainContainerPostUrl),
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(mainContainer.toMap()),
    );
  }

  Future<http.Response> postWidgetContainer(WidgetContainerModelClass widgetContainer) async {
    return await http.post(
      Uri.parse(widgetContainerPostUrl),
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(widgetContainer.toMap()),
    );
  }

  Future<List<ServerContainerModel>?> getMainContainer([dynamic subCategories]) async {
    String url = subCategories != null ? "$mainContainerGetUrl/$subCategories" : mainContainerGetUrl;
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      List<ServerContainerModel> containers =
          jsonData.map((item) => ServerContainerModel.fromJson(item)).toList();
      return containers;
    } else {
      debugPrint('Failed to load main container with status code: ${response.statusCode}');
      return null;
    }
  }

  Future<List<ServerContainerModel>?> getMainContainerById(int containerId) async {
    final response = await http.get(Uri.parse((getMainContainerId(containerId))));

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      List<ServerContainerModel> containers =
          jsonData.map((item) => ServerContainerModel.fromJson(item)).toList();
      return containers;
    } else {
      debugPrint('Failed to load main container with status code: ${response.statusCode}');
      return null;
    }
  }

  Future<bool> updateMainContainer(MainContainerModelClass containerToUpdate) async {
    final response = await http.put(
      Uri.parse(updateMainContainerById(containerToUpdate.id!)), // Assuming id is non-null
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(containerToUpdate.toMap()),
    );
    return response.statusCode == 200;
  }

  Future<List<ServerWidgetContainer>?> getWidgetContainers(int mainContainerId) async {
    final response = await http.get(Uri.parse(widgetContainerGetUrl(mainContainerId)));
    if (response.statusCode == 200) {
      var list = json.decode(response.body);
      if (list is List) {
        final List<ServerWidgetContainer> serverWidgetContainers =
            list.map((item) => ServerWidgetContainer.fromJson(item)).toList();
        return serverWidgetContainers;
      } else {
        throw Exception("Failed to retrieve widget containers.");
      }
    } else {
      debugPrint('Failed to load widget containers');
      return null;
    }
  }

  Future<bool> deleteMainContainerItem(int containerId) async {
    final url = Uri.parse((deleteMainContainer(containerId)));
    http.Response response;
    try {
      response = await http.delete(url);
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint("Error occurred: $e");
      return false;
    }
  }

  Future<bool> deleteWidgetContainerItem(int containerId) async {
    final url = Uri.parse((deleteWidgetContainer(containerId)));
    http.Response response;
    try {
      response = await http.delete(url);
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint("Error occurred: $e");
      return false;
    }
  }
}
