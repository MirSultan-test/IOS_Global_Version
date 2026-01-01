class PayPeriodModel {
  final int employeeId;
  String? name;
  String? startDay;
  String? startWeek;
  String? payPeriod;
  String? salary;
  String? otherSalary;
  String? leave;
  String? hourlyRate;
  String? overtimeSalary;
  String? overtimeFixed;
  String? selectedOvertimeOption;
  String? isSelectedFixedHourlyRate;
  String? status;
  String? shift;

  PayPeriodModel({
    required this.employeeId,
    this.name,
    this.startDay,
    this.startWeek,
    this.payPeriod,
    this.salary,
    this.otherSalary,
    this.leave,
    this.hourlyRate,
    this.overtimeSalary,
    this.overtimeFixed,
    this.selectedOvertimeOption,
    this.isSelectedFixedHourlyRate,
    this.status,
    this.shift,
  });

  factory PayPeriodModel.fromMap(Map<String, dynamic> map) {
    return PayPeriodModel(
      employeeId: map['employeeId'],
      name: map['name'],
      startDay: map['startDay'],
      startWeek: map['startWeek'],
      payPeriod: map['payPeriod'],
      salary: map['salary'],
      otherSalary: map['otherSalary'],
      leave: map['leave'],
      hourlyRate: map['hourlyRate'],
      overtimeSalary: map['overtimeSalary'],
      overtimeFixed: map['overtimeFixed'],
      selectedOvertimeOption: map['selectedOvertimeOption'],
      isSelectedFixedHourlyRate: map['isSelectedFixedHourlyRate'],
      status: map['status'],
      shift: map['shift'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'employeeId': employeeId,
      'name': name,
      'startDay': startDay,
      'startWeek': startWeek,
      'payPeriod': payPeriod,
      'salary': salary,
      'otherSalary': otherSalary,
      'leave': leave,
      'hourlyRate': hourlyRate,
      'overtimeSalary': overtimeSalary,
      'overtimeFixed': overtimeFixed,
      'selectedOvertimeOption': selectedOvertimeOption,
      'isSelectedFixedHourlyRate': isSelectedFixedHourlyRate,
      'status': status,
      'shift': shift,
    };
  }
}
