class RulesModel {
  final int? id;
  String? empId;
  String? ruleId;
  int? ruleStatus;
  String? param1;
  String? param2;
  String? param3;
  String? param4;
  String? param5;
  String? param6;

  RulesModel({
    this.id,
    this.empId,
    this.ruleId,
    this.ruleStatus,
    this.param1,
    this.param2,
    this.param3,
    this.param4,
    this.param5,
    this.param6,
  });

  factory RulesModel.fromMap(Map<String, dynamic> map) {
    // print('fromMap : $map');
    return RulesModel(
      id: map['id'],
      empId: map['empId'],
      ruleId: map['ruleId'],
      ruleStatus: map['ruleStatus'],
      param1: map['param1'],
      param2: map['param2'],
      param3: map['param3'],
      param4: map['param4'],
      param5: map['param5'],
      param6: map['param6'],
    );
  }
  factory RulesModel.fromMapWithOutId(Map<String, dynamic> map) {
    // print('fromMap : $map');
    return RulesModel(
      empId: map['empId'],
      ruleId: map['ruleId'],
      ruleStatus: map['ruleStatus'],
      param1: map['param1'],
      param2: map['param2'],
      param3: map['param3'],
      param4: map['param4'],
      param5: map['param5'],
      param6: map['param6'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empId': empId,
      'ruleId': ruleId,
      'ruleStatus': ruleStatus,
      'param1': param1,
      'param2': param2,
      'param3': param3,
      'param4': param4,
      'param5': param5,
      'param6': param6,
    };
  }
  Map<String, dynamic> toMapWithoutId() {
    return {
      'empId': empId,
      'ruleId': ruleId,
      'ruleStatus': ruleStatus,
      'param1': param1,
      'param2': param2,
      'param3': param3,
      'param4': param4,
      'param5': param5,
      'param6': param6,
    };
  }
}
