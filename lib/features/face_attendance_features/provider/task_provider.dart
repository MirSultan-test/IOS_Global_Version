import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/task_database.dart';
import '../models/employee.dart';
import '../models/task_model.dart';
import '../services/admin_login_service.dart';
import 'employee_provider.dart';
// Make sure TaskModel is in this file

class TaskProvider extends ChangeNotifier {
  final adminLoginService = AdminLoginService();
  final databaseHelper = faceDatabaseHelper();
  List<TaskModel> _tasks = [];
  List<TaskModel> _departmentWiseTasks = [];
  List<TaskModel> _employeeTasks = [];

  List<TaskModel> get employeeTasks => _employeeTasks;

  Future<void> fetchTasksForEmployee(String employeeId) async {
    _employeeTasks = _tasks.where((task) {
      final match =
          task.employeeId != null && task.employeeId!.contains(employeeId);
      print("Checking Task ID: ${task.id}, "
          "Employee ID: ${task.employeeId}, "
          "Match: $match");
      return match;
    }).toList();

    notifyListeners();
  }

  Future<void> addTask(TaskModel taskModel, String macId) async {
    await addTaskToServer(taskModel,macId: macId);
    await fetchAllTasksFromServer(macId);
    notifyListeners();
  }

  Future<void> removeTask(int TaskId, String macId) async {
    await deleteTaskFromServer(TaskId,macId: macId);
    await fetchAllTasksFromServer(macId);
  }

  Future<void> updateTask(TaskModel taskModel, String macId) async {
    await updateTaskOnServer(taskModel);
    await fetchAllTasksFromServer(macId);
    notifyListeners();
  }

  List<TaskModel> get tasks => _tasks;

  List<TaskModel> get sortedTasks {
    final List<TaskModel> sorted = List.from(_tasks);

    const statusOrder = {
      'pending': 0,
      'delay': 1,
      'done': 2,
    };

    sorted.sort((a, b) {
      final aStatus = statusOrder[a.status ?? 'done'] ?? 3;
      final bStatus = statusOrder[b.status ?? 'done'] ?? 3;

      if (aStatus != bStatus) {
        return aStatus.compareTo(bStatus);
      }

      final aDate = a.lastDate;
      final bDate = b.lastDate;

      // Handle null dates (put nulls last)
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;

      return aDate.compareTo(bDate);
    });

    return sorted;
  }

  List<TaskModel> get departmentWiseTasks {
    final List<TaskModel> sorted = List.from(_departmentWiseTasks);

    const statusOrder = {
      'pending': 0,
      'delay': 1,
      'done': 2,
    };

    sorted.sort((a, b) {
      final aStatus = statusOrder[a.status ?? 'done'] ?? 3;
      final bStatus = statusOrder[b.status ?? 'done'] ?? 3;

      if (aStatus != bStatus) {
        return aStatus.compareTo(bStatus);
      }

      final aDate = a.lastDate;
      final bDate = b.lastDate;

      // Handle null dates (put nulls last)
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;

      return aDate.compareTo(bDate);
    });

    return sorted;
  }

  // Fetch all tasks for admin
  Future<void> fetchAllTasksFromServer(String macId) async {
    try{
      _tasks = await adminLoginService.fetchTasks(macId);
      await databaseHelper.insertMultipleTasks(tasks,macId: macId);
    }catch(e)
    {
      _tasks = await databaseHelper.getTasksByMac(macId);

    }
    notifyListeners();
  }
  Future<void> fetchAllTasksFromOffline(String macId) async {

      _tasks = await databaseHelper.getTasksByMac(macId);


    notifyListeners();
  }


  Future<void> getDepartmentWiseTask(
      String department, BuildContext context) async {
    final List<Employee> list =
        Provider.of<EmployeeProvider>(context, listen: false).department;
    _departmentWiseTasks = _employeeTasks.where((task) {
      return list.any((emp) =>
      task.employeeId!.contains(emp.employeeId) &&
          emp.macAddress == task.deviceMac);
    }).toList();

    notifyListeners();
  }

  Future<void> addTaskToServer(TaskModel taskModel,{required String macId}) async {
    final newTask = {
      "lastDate": taskModel.lastDate?.toIso8601String(),
      "title": taskModel.title,
      "taskDescription": taskModel.taskDescription,
      "documentUrl": taskModel.documentUrl,
      "deviceMac": macId,
      "employeeId": taskModel.employeeId,
      "status": taskModel.status
    };
    await adminLoginService.createTask(newTask);
  }

  Future<void> deleteTaskFromServer(int taskId,{required String macId}) async {
    await adminLoginService.deleteTaskById(taskId,macID: macId);
  }

  Future<void> updateTaskOnServer(TaskModel taskModel) async {
    final updatedTask = {
      "id": taskModel.id,
      "lastDate": taskModel.lastDate?.toIso8601String(),
      "title": taskModel.title,
      "taskDescription": taskModel.taskDescription,
      "documentUrl": taskModel.documentUrl,
      "deviceMac": taskModel.deviceMac,
      "employeeId": taskModel.employeeId,
      "status": taskModel.status
    };
    print('$updatedTask');
    await adminLoginService.updateTask(updatedTask);
  }
}
