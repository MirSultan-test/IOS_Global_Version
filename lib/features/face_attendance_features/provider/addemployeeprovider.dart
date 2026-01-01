import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/admin_as_employee_database.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../database/userdatabase.dart';
import '../localData/face_localdata.dart';
import '../models/employee.dart';
import '../models/mac_and_empid.dart';
import '../services/employee_api_service.dart';
import '../services/face_embedder.dart';

class AddEmployeeProvider with ChangeNotifier {

  final List<String> employeeTypes = [
    'Full-Time',
    'Part-Time',
    'Contractual',
    'Intern',
  ];

  List<List<String>> _SelectedDeviceList =[];

  List<List<String>> _allDeviceList = [];


  List<List<String>> get selectedDeviceList => _SelectedDeviceList;

  List<List<String>> get allDeviceList => _allDeviceList;


  void setCurrentDeviceList(List<List<String>> deviceList)
  {
    _SelectedDeviceList = deviceList;
    notifyListeners();
  }

  void setAllDeviceList(List<List<String>> deviceList)
  {
    _allDeviceList = deviceList;
    notifyListeners();
  }


  void clearCurrentDeviceList()
  {
    _SelectedDeviceList.clear();
    notifyListeners();

  }

  void addCurrentDevice(List<String> device)
  {
    _SelectedDeviceList.add(device);
    notifyListeners();
  }

  void RemoveCurrentDevice(List<String> device)
  {
    for(var div in _SelectedDeviceList)
    {
      if(div.first==device.first)
      {
        _SelectedDeviceList.remove(div);
        notifyListeners();
        return;
      }
    }


  }






  // ===== State Variables =====

  List<File>? _image;
  File? profile_img;
  String? _designation;
  bool loading = false;

  String? _employeeType;
  String? _department;
  // DeviceModel? _device;
  int _employeeIdStart = 5040;

  // ===== Services & Database =====
  final embedder = FaceEmbedder();
  final _db = UserDatabase();
  final _employeeAsAdminDb = AdminAsEmployeeDatabase();

  final apiService = EmployeeApiService();

  // ===== Controllers =====
  final TextEditingController nameController = TextEditingController();
  final TextEditingController employeeIdController = TextEditingController();
  final TextEditingController customIdController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController countryCodeController =
  TextEditingController(text: '+880');
  // final TextEditingController salaryController = TextEditingController();
  // final TextEditingController overtimeRateController = TextEditingController();

  // Future<void> findEmployeeId() async {
  //   try {
  //     final updatedUsers = await _userDatabase.getUsers();
  //
  //     _employeeIdStart = 5040 + max(0, updatedUsers.length);
  //
  //     notifyListeners();
  //     print('foundepId:$_employeeIdStart');
  //   } catch (e) {
  //     debugPrint("Failed to fetch from server: $e");
  //   }
  // }

  // ===== Getters =====
  List<File>? get image => _image;
  // DeviceModel? get device => _device;
  String? get designation => _designation;
  String? get department => _department;
  int get employeeIdStart => _employeeIdStart;
  String? get employeeType => _employeeType;

  // List<String> get designations {
  //
  //   return departmentDesignations[department] ?? [];
  // }


  // ===== Setters & State Updates =====

  void setEmployeeType(String value) {
    _employeeType = value;
    notifyListeners();
  }

  // void setDevice(DeviceModel dev) {
  //   loading = true;
  //   notifyListeners();
  //
  //   _device = dev;
  //
  //   loading = false;
  //   notifyListeners();
  // }

  void setDesignation(String des) {
    _designation = des;
    notifyListeners();
  }

  void setDepartment(String dp) {
    _department = dp;
    notifyListeners();
  }

  void pickImage(List<File>? img) {
    _image = img;
    notifyListeners();
  }

  void incrementEmployeeId() {
    _employeeIdStart++;
    notifyListeners();
  }

  // ===== Business Logic =====
  void clearFields() {
    nameController.clear();
    employeeIdController.clear();
    customIdController.clear();
    addressController.clear();
    _designation = null;
    _department = null;
    emailController.clear();
    contactController.clear();
    _SelectedDeviceList.clear();

    _employeeType = null;
    // _device = null;
    _image = null;
  }

  // ===== File & Image Processing =====
  Future<File?> convertUint8ListToFile(
      Uint8List data, {
        String? fileName,
        String? fileExtension,
      }) async {
    try {
      if (data.isEmpty) {
        print(" Error: Data is empty.");
        return null;
      }

      // Get the appropriate directory
      Directory directory;
      if (Platform.isAndroid) {
        // Use Downloads directory on Android if possible
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getApplicationDocumentsDirectory();
        }
      } else {
        // iOS: Use Documents directory
        directory = await getApplicationDocumentsDirectory();
      }

      // Generate a filename if not provided
      final String finalFileName = fileName ?? 'file_${DateTime.now().millisecondsSinceEpoch}';
      final String finalFileExtension = fileExtension ?? 'bin';
      final String filePath = '${directory.path}/$finalFileName.$finalFileExtension';

      // Write the file
      final File file = File(filePath);
      await file.writeAsBytes(data);

      print('File saved at: $filePath');
      return file;
    } catch (e) {
      print("Exception in convertUint8ListToFile: $e");
      return null;
    }
  }
  // Future<File?> convertUint8ListToFile(Uint8List data) async {
  //   try {
  //     if (data.isEmpty) {
  //       print("❌ Error: Data is empty.");
  //       return null;
  //     }
  //
  //     Directory directory = await getApplicationDocumentsDirectory();
  //     String fileName = 'file_${DateTime.now().millisecondsSinceEpoch}.bin';
  //     String filePath = '${directory.path}/$fileName';
  //
  //     File file = File(filePath);
  //     await file.writeAsBytes(data);
  //
  //     print('✅ File saved at: $filePath');
  //     return file;
  //   } catch (e) {
  //     print("❌ Exception in convertUint8ListToFile: $e");
  //     return null;
  //   }
  // }

  Future<dynamic> ImagetoByteImage() async {
    if (_image == null) return null;

    if (_image == null) return null;
    else if(_image!=null&&_image?.length==4)
    {
      return _image![2].readAsBytes();
    }
    else if(_image!=null && _image?.length==2)
    {
      return _image![0].readAsBytes();
    }
  }

  // ===== Face Recognition Logic =====
  Future<dynamic> getEmbedding() async {
    await embedder.initialize();
    if (_image == null) return null;
    else if(_image!=null&&_image?.length==4)
    {
      final avgEmbedding = await getAverageEmbedding(_image!, embedder,2);
      return avgEmbedding;
    }
    else if(_image!=null && _image?.length==2)
    {
      return await embedder.getEmbedding(_image![1]!);
    }
  }

  Future<List<double>?> getAverageEmbedding(
      List<File> images, dynamic embedder,int index) async {
    if (images.isEmpty) return null;

    List<double>? sumEmbedding;
    int count = 0;

    for (int i = 0; i < images.length; i++) {
      if(images[i]==null)
      {
        continue;
      }
      if (i == index) continue;

      final emb = await embedder.getEmbedding(images[i]);

      if (sumEmbedding == null) {
        // first embedding initializes sum
        sumEmbedding = List.from(emb);
      } else {
        for (int j = 0; j < emb.length; j++) {
          sumEmbedding[j] += emb[j];
        }
      }
      count++;
    }

    // Normalize (average)
    if (sumEmbedding != null && count > 0) {
      for (int j = 0; j < sumEmbedding.length; j++) {
        sumEmbedding[j] /= count.toDouble();
      }
    }

    return sumEmbedding;
  }


  Future<dynamic> getEmbeddingFromFile(File? imgFile) async {
    if (imgFile == null) return null;
    await embedder.initialize();
    return await embedder.getEmbedding(imgFile);
  }
  Future<void> setIsInitializedEmbeddingFalse() async
  {
    embedder.isInitialized = false;
  }

  // Future<String?> checkFaceAlreadyRegisterOrNot(List<double> embedding) async {
  //   String? matchedUserName;
  //   final users = await _db.getUsers();
  //   double maxSimilarity = 0.0;
  //
  //   for (var user in users) {
  //     List<double> storedEmbedding = user[UserDatabase.columnEmbedding];
  //     double similarity = calculateSimilarity(embedding, storedEmbedding);
  //
  //     if (similarity > maxSimilarity) {
  //       maxSimilarity = similarity;
  //       matchedUserName = user[UserDatabase.columnName];
  //     }
  //   }
  //
  //   if (maxSimilarity >= 0.70 && matchedUserName != null) {
  //     return matchedUserName;
  //   }
  //   return null;
  // }

  Future<Employee?> checkFaceAlreadyRegisterOrNotReturnEmployee(List<double> embedding,{String? onlyAdminAsEmployee,String? macId}) async {

    List<Employee> allEmployees = [];

    if(macId!=null) {
      final users = await _employeeAsAdminDb.getMacIdUsers(macId);
      allEmployees = users.map(Employee.fromMap).toList();;
    }
    else
      {
        final users = await _db.getMacIdUsers(FaceLocalData.adminMacId);
        allEmployees = users.map(Employee.fromMap).toList();
      }


    return getMatchedOneEmployee(embedding,allEmployees);
    // for (var user in users) {
    //   List<double> storedEmbedding = user[UserDatabase.columnEmbedding];
    //   double similarity = calculateSimilarity(embedding, storedEmbedding);
    //
    //   if (similarity > maxSimilarity) {
    //     maxSimilarity = similarity;
    //     emp = mac_and_empid(
    //       mac: user[UserDatabase.columnMacAddress],
    //       empId: user[UserDatabase.columnEmployeeId],
    //       name: user[UserDatabase.columnName],
    //       listOfDevices : user[UserDatabase.columnlistOfDevices],
    //     );
    //   }
    // }
    //
    //
    //
    // if (maxSimilarity >= 0.70 && emp != null) {
    //   return emp;
    // }
    // return null;
  }

  Future<Employee?> checkFaceAlreadyRegisterOrNotReturnEmployeeADDEmployee(List<double> embedding) async {
    mac_and_empid? emp;
    final users = await _db.getAllUsers();
    double maxSimilarity = 0.0;

    List<Employee> allEmployees = users.map(Employee.fromMap).toList();

    return getMatchedOneEmployeeADD(embedding,allEmployees);
    // for (var user in users) {
    //   List<double> storedEmbedding = user[UserDatabase.columnEmbedding];
    //   double similarity = calculateSimilarity(embedding, storedEmbedding);
    //
    //   if (similarity > maxSimilarity) {
    //     maxSimilarity = similarity;
    //     emp = mac_and_empid(
    //       mac: user[UserDatabase.columnMacAddress],
    //       empId: user[UserDatabase.columnEmployeeId],
    //       name: user[UserDatabase.columnName],
    //       listOfDevices : user[UserDatabase.columnlistOfDevices],
    //     );
    //   }
    // }
    //
    //
    //
    // if (maxSimilarity >= 0.70 && emp != null) {
    //   return emp;
    // }
    // return null;
  }

  Future<Employee?> getMatchedOneEmployee(List<double> currentImageEmbedding, List<Employee> allEmployees) async
  {
    List<Employee> matchedFaces = List<Employee>.from(allEmployees);
    double nowSimilarity = FaceLocalData.similarity;
    print('similarity : $nowSimilarity');

    while(true)
    {
      List<Employee> newOnes = [];
      for(var emp in matchedFaces)
      {
        double currentSimilary = calculateSimilarity(currentImageEmbedding,emp.embedding);
        if(currentSimilary>=nowSimilarity)
        {
          newOnes.add(emp);
        }
        // print('check : ${emp.name} value : ${currentSimilary}');
      }
      if (newOnes.length <= 1) {
        matchedFaces = newOnes;
        break;
      }


      matchedFaces = List<Employee>.from(newOnes);
      nowSimilarity+=0.05;
    }
    print('similarity : $nowSimilarity');

    if(matchedFaces.length==0)
    {
      return null;
    }else if(matchedFaces.length==1)
    {
      return matchedFaces[0];
    }
  }

  Future<Employee?> getMatchedOneEmployeeADD(List<double> currentImageEmbedding, List<Employee> allEmployees) async
  {
    List<Employee> matchedFaces = List<Employee>.from(allEmployees);
    double nowSimilarity = FaceLocalData.similarity;
    while(true)
    {
      List<Employee> newOnes = [];
      for(var emp in matchedFaces)
      {
        // print('emp Name : ${emp.name}');
        double currentSimilary = calculateSimilarity(currentImageEmbedding,emp.embedding);
        if(currentSimilary>=nowSimilarity)
        {
          newOnes.add(emp);
        }
        print('emp Similarity: ${currentSimilary}');
      }

      if (newOnes.length <= 1) {
        matchedFaces = newOnes;
        break;
      }

      matchedFaces = List<Employee>.from(newOnes);
      nowSimilarity+=0.05;
    }
    print('similarity : $nowSimilarity');

    if(matchedFaces.length==0)
    {
      return null;
    }else if(matchedFaces.length==1)
    {
      return matchedFaces[0];
    }
  }


  double calculateSimilarity(List<double> emb1, List<double> emb2) {
    double dotProduct = 0.0, normA = 0.0, normB = 0.0;
    for (int i = 0; i < emb1.length; i++) {
      dotProduct += emb1[i] * emb2[i];
      normA += emb1[i] * emb1[i];
      normB += emb2[i] * emb2[i];
    }
    return dotProduct / (sqrt(normA) * sqrt(normB));
  }

  // ===== Lifecycle =====
  @override
  void dispose() {
    nameController.dispose();
    employeeIdController.dispose();
    customIdController.dispose();
    addressController.dispose();
    emailController.dispose();
    contactController.dispose();

    embedder.dispose();
    super.dispose();
  }
}
