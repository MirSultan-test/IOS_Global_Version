// import 'package:com.grozziie.printer/features/face_attendance_features/provider/addemployeeprovider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:provider/provider.dart';
//
// import 'department_designation_page.dart';
//
// class DepartmentListPage extends StatelessWidget {
//
//
//   const DepartmentListPage({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<AddEmployeeProvider>(
//       builder: (BuildContext context, addEmpProvider, Widget? child) {
//        return Scaffold(
//           appBar: AppBar(
//             title:  Text('Departments',
//               style: TextStyle(
//                   fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),),
//
//           ),
//           body: ListView.builder(
//             itemCount: addEmpProvider.departments.length,
//             itemBuilder: (context, index) {
//               final department = addEmpProvider.departments[index];
//               return ListTile(
//                 title: Text(department),
//                 trailing: const Icon(Icons.arrow_forward_ios),
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => DepartmentDesignationsPage(
//                         departmentName: department,
//                         initialDesignations: addEmpProvider.departmentDesignations[department] ?? [],
//                       ),
//                     ),
//                   );
//                 },
//               );
//             },
//           ),
//         );
//       },
//
//     );
//   }
// }
//
