import 'dart:convert';

class DeptDesignationRow {
  final int? id;
  final int departmentId;
  final List<String>? departments;
  final Map<String,List<String>>? designations;

  const DeptDesignationRow({
     this.id,
    required this.departmentId,
    required this.departments,
    required this.designations,
  });

  /// Factory constructor to create DeptDesignationRow from a Map
  factory DeptDesignationRow.fromMap(Map<String, dynamic> map) {
    // Parse departments safely
    int id = map['id'];
    final departmentId = map['departmentId'];
    final deptJson = map['department'] as String? ?? '[]';
    final departments = (jsonDecode(deptJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList();

    // Parse designations safely
    final desigJson = map['designation'] as String? ?? '{}';
    final rawDesignations = jsonDecode(desigJson) as Map<String, dynamic>;
    final designations = rawDesignations.map(
          (k, v) => MapEntry(
        k,
        (v as List<dynamic>).map((e) => e.toString()).toList(),
      ),
    );

    return DeptDesignationRow(
      id: id,
      departmentId: departmentId,
      departments: departments,
      designations: designations,
    );
  }

  /// Converts the DeptDesignationRow object to a map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'departmentId':departmentId,
      'department': jsonEncode(departments),
      'designation': jsonEncode(designations),
    };
  }
}