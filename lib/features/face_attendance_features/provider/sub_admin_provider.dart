// providers/subadmin_provider.dart
import 'package:com.grozziie.printer/features/face_attendance_features/models/device_permission.dart';
import 'package:flutter/material.dart';
import '../models/sub_Admin.dart';


class SubAdminProvider extends ChangeNotifier {
  // // final List<SubAdmin> _subAdmins = [];
  Map<String, dynamic> editEmployeePermissions =<String,dynamic> {
    'Dashboard':false,
    'Punch':false,
    'Home': false,
    'Attendance': false,
    'Add Employee': false,
    'Employee List': false,
    'Management': <String,bool>{
      'device':false,
      'employee':false,
      'admin':false,
      'task':false,
      'leave':false,
      'pay':false,
      'salary':false,
    },
  };
  Map<String, dynamic> permissions =<String,dynamic> {
    'Dashboard':true,
    'Punch':true,
    'Home': true,
    'Attendance': true,
    'Add Employee': true,
    'Employee List': true,
    'Management': <String,bool>{
      'device':true,
      'employee':true,
      'admin':true,
      'task':true,
      'leave':true,
      'pay':true,
      'salary':true,
    },
  };
  Map<String, dynamic> newPermissions =<String,dynamic> {
    'Dashboard':false,
    'Punch':false,
    'Home': false,
    'Attendance': false,
    'Add Employee': false,
    'Employee List': false,
    'Management':<String,bool> {
      'device':false,
      'employee':false,
      'admin':false,
      'task':false,
      'leave':false,
      'pay':false,
      'salary':false,
    },
  };

  void clearPermissions() {
    newPermissions= <String,dynamic> {
      'Dashboard':false,
      'Punch':false,
      'Home': false,
      'Attendance': false,
      'Add Employee': false,
      'Employee List': false,
      'Management':<String,bool> {
        'device':false,
        'employee':false,
        'admin':false,
        'task':false,
        'leave':false,
        'pay':false,
        'salary':false,
      },
    };
    // notifyListeners();
  }


void clearEditEmployeePermissions() {
  editEmployeePermissions= <String,dynamic> {
    'Dashboard':false,
    'Punch':false,
    'Home': false,
    'Attendance': false,
    'Add Employee': false,
    'Employee List': false,
    'Management':<String,bool> {
      'device':false,
      'employee':false,
      'admin':false,
      'task':false,
      'leave':false,
      'pay':false,
      'salary':false,
    },
  };
  // notifyListeners();
}

  Future<void> SetAllTruePermissions() async {
    permissions= <String,dynamic> {
      'Dashboard':true,
      'Punch':true,
      // 'Home': true,
      'Attendance': true,
      // 'Add Employee': true,
      'Employee List': true,
      'Management': <String,bool>{
        'device':true,
        'employee':true,
        'admin':true,
        'task':true,
        'leave':true,
        'pay':true,
        'salary':true,
      },
    };
    // notifyListeners();
  }


  void SetAllFalsePermissions() {
    permissions =<String,dynamic> {
      'Dashboard':false,
      'Punch':false,
      // 'Home': false,
      'Attendance': false,
      // 'Add Employee': false,
      'Employee List': false,
      'Management':<String,bool> {
        'device':false,
        'employee':false,
        'admin':false,
        'task':false,
        'leave':false,
        'pay':false,
        'salary':false,
      },
    };

    // notifyListeners();
  }


  void setPermissions(Map<String, dynamic> tempPermissions) {
    // print("Setting Permissions: $tempPermissions");
    permissions = Map<String, dynamic>.from(tempPermissions);
    // if(permissions.keys.contains("Home"))
    // {
    //   permissions.remove("Home");
    // }
    // if(permissions.keys.contains("Add Employee"))
    // {
    //   permissions.remove("Add Employee");
    // }
    if(!permissions.keys.contains('Dashboard')){
      permissions['Dashboard']=false;
    }
    if(!permissions.keys.contains('Punch'))
    {
      permissions['Punch']=false;

    }
    // print("Updated Permissions: $permissions");
    // notifyListeners();
  }


  void setPermissionsNewOne(Map<String, dynamic> tempPermissions) {
    // print("Setting NewPermissions: $tempPermissions");
    newPermissions = Map<String, dynamic>.from(tempPermissions);
    // if(newPermissions.keys.contains("Home"))
    //   {
    //     newPermissions.remove("Home");
    //   }
    // if(newPermissions.keys.contains("Add Employee"))
    // {
    //   newPermissions.remove("Add Employee");
    // }
    if(!newPermissions.keys.contains('Dashboard')){
      newPermissions['Dashboard']=false;
    }
    if(!newPermissions.keys.contains('Punch'))
      {
        newPermissions['Punch']=false;

      }
    // notifyListeners();
  }

void setEditEmployeePermissionsNewOne(Map<String, dynamic> tempPermissions) {
  // print("Setting NewPermissions: $tempPermissions");
  editEmployeePermissions = Map<String, dynamic>.from(tempPermissions);

  if(!editEmployeePermissions.keys.contains('Dashboard')){
    editEmployeePermissions['Dashboard']=false;
  }
  if(!editEmployeePermissions.keys.contains('Punch'))
    {
      editEmployeePermissions['Punch']=false;

    }
  // notifyListeners();
}
}
