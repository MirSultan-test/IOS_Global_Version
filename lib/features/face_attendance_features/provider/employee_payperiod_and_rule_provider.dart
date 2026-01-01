import 'package:flutter/material.dart';

import '../models/rules.dart';
// Adjust this import as needed

class EmployeePayperiodAndRuleProvider extends ChangeNotifier {
  Map<String, dynamic>? _empPayPeriodMap;
  List<RulesModel>? _empRules;

  Map<String, dynamic>? get empPayPeriodMap => _empPayPeriodMap;

  List<RulesModel>? get empRules => _empRules;

  void setEmpPayPeriodMap(Map<String, dynamic> map) {
    _empPayPeriodMap = map;
    notifyListeners();
  }

  void setEmpRules(List<RulesModel> rules) {
    _empRules = rules;
    notifyListeners();
  }

  void updateAll({
    Map<String, dynamic>? payPeriodMap,
    List<RulesModel>? rules,
  }) {
    _empPayPeriodMap = payPeriodMap ?? _empPayPeriodMap;
    _empRules = rules ?? _empRules;
    notifyListeners();
  }

  void clear() {
    _empPayPeriodMap = null;
    _empRules = null;
    notifyListeners();
  }
}
