import 'dart:convert';

import 'package:com.grozziie.printer/features/face_attendance_features/models/rules.dart';

class EmployeeConfigRules {
  final int empId;
  final List<RulesModel>? rules;
  final List<String>? holidays;
  final List<String>? generalDays;
  final List<String>? replaceDays;
  final List<String>? punchDocuments;
  final List<String>? latePunchDocuments;
  final List<String>? timeTables;
  final List<String>? m_leaves;
  final List<String>? mar_leaves;
  final List<String>? p_leaves;
  final List<String>? s_leaves;
  final List<String>? c_leaves;
  final List<String>? e_leaves;
  final List<String>? w_leaves;
  final List<String>? r_leaves;
  final List<String>? o_leaves;

  EmployeeConfigRules({
    required this.empId,
    this.rules,
    this.holidays,
    this.generalDays,
    this.replaceDays,
    this.punchDocuments,
    this.latePunchDocuments,
    required this.timeTables,
    this.m_leaves,
    this.mar_leaves,
    this.p_leaves,
    this.s_leaves,
    this.c_leaves,
    this.e_leaves,
    this.w_leaves,
    this.r_leaves,
    this.o_leaves,
  });

  factory EmployeeConfigRules.fromMap(Map<String, dynamic> map) {
    return EmployeeConfigRules(
      empId: map['empId'],
      rules: map['rules'] != null
          ? (jsonDecode(map['rules']) as List)
          .map((e) => RulesModel.fromMap(e))
          .toList()
          : null,
      holidays: map['holidays'] != null
          ? List<String>.from(jsonDecode(map['holidays']))
          : null,
      generalDays: map['generalDays'] != null
          ? List<String>.from(jsonDecode(map['generalDays']))
          : null,
      replaceDays: map['replaceDays'] != null
          ? List<String>.from(jsonDecode(map['replaceDays']))
          : null,
      punchDocuments: map['punchDocuments'] != null
          ? List<String>.from(jsonDecode(map['punchDocuments']))
          : null,
      latePunchDocuments: map['latePunchDocuments'] != null
          ? List<String>.from(jsonDecode(map['latePunchDocuments']))
          : null,
      timeTables:  map['timeTables'] != null
          ? List<String>.from(jsonDecode(map['timeTables']))
          : null,
      m_leaves: map['m_leaves'] != null
          ? List<String>.from(jsonDecode(map['m_leaves']))
          : null,
      mar_leaves: map['mar_leaves'] != null
          ? List<String>.from(jsonDecode(map['mar_leaves']))
          : null,
      p_leaves: map['p_leaves'] != null
          ? List<String>.from(jsonDecode(map['p_leaves']))
          : null,
      s_leaves: map['s_leaves'] != null
          ? List<String>.from(jsonDecode(map['s_leaves']))
          : null,
      c_leaves: map['c_leaves'] != null
          ? List<String>.from(jsonDecode(map['c_leaves']))
          : null,
      e_leaves: map['e_leaves'] != null
          ? List<String>.from(jsonDecode(map['e_leaves']))
          : null,
      w_leaves: map['w_leaves'] != null
          ? List<String>.from(jsonDecode(map['w_leaves']))
          : null,
      r_leaves: map['r_leaves'] != null
          ? List<String>.from(jsonDecode(map['r_leaves']))
          : null,
      o_leaves: map['o_leaves'] != null
          ? List<String>.from(jsonDecode(map['o_leaves']))
          : null,

    );
  }

  Map<String, dynamic> toMap() {
    return {
      'empId': empId,
      'rules': rules != null
          ? jsonEncode(rules!.map((e) => e.toMap()).toList())
          : null,
      'holidays': holidays != null ? jsonEncode(holidays) : null,
      'generalDays': generalDays != null ? jsonEncode(generalDays) : null,
      'replaceDays': replaceDays != null ? jsonEncode(replaceDays) : null,
      'punchDocuments': punchDocuments!=null? jsonEncode(punchDocuments):null,
      'latePunchDocuments': latePunchDocuments!=null? jsonEncode(latePunchDocuments):null,
      'timeTables': timeTables!=null? jsonEncode(timeTables):null,
      'm_leaves': m_leaves != null ? jsonEncode(m_leaves) : null,
      'mar_leaves': mar_leaves != null ? jsonEncode(mar_leaves) : null,
      'p_leaves': p_leaves != null ? jsonEncode(p_leaves) : null,
      's_leaves': s_leaves != null ? jsonEncode(s_leaves) : null,
      'c_leaves': c_leaves != null ? jsonEncode(c_leaves) : null,
      'e_leaves': e_leaves != null ? jsonEncode(e_leaves) : null,
      'w_leaves': w_leaves != null ? jsonEncode(w_leaves) : null,
      'r_leaves': r_leaves != null ? jsonEncode(r_leaves) : null,
      'o_leaves': o_leaves != null ? jsonEncode(o_leaves) : null,
    };
  }
}
