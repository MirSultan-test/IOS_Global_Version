import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/admin_login_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/constants/icon_string.dart';
import '../../../utility/local_storage/local_data.dart';
import '../models/attendance_model.dart';

class HomePageProvider extends ChangeNotifier {
  final loginService = AdminLoginService();

  DateTime _selectedDate = DateTime.now();
  DateTime get selectedDate => _selectedDate;

  String _profileImage = FaceLocalData.currentPhoto;
  String get profileImage => _profileImage;

  void setProfileImage(String imagePath) {
    _profileImage = imagePath;
    notifyListeners();
  }

  String get userName => LocalData.userName;
  String get useId => "ID: ${LocalData.userId}";

  final List<AttendanceModel> thisDeviceAttandances = [];

  // Dynamic attendance data
  int _totalEmployee = 0;
  int _presentEmployee = 0;
  int _absentEmployee = 0;
  int _latePunch = 0;

  List<Map<String, dynamic>> get attendanceData => [
    {'title': 'Total Employee', 'count': '$_totalEmployee', 'icon': DIcons.total_employee},
    {'title': 'Present Employee', 'count': '$_presentEmployee', 'icon': DIcons.present_employee},
    {'title': 'Absent Employee', 'count': '$_absentEmployee', 'icon': DIcons.absent_employee},
    {'title': 'Late Punch', 'count': '$_latePunch', 'icon': DIcons.late_punch},
  ];

  // Dynamic leave summary data
  int _sickLeave = 0;
  int _casualLeave = 0;
  int _annualLeave = 0;
  int _maternityLeave = 0;
  int _paternityLeave = 0;
  int _bereavementLeave = 0;
  int _marriageLeave = 0;
  int _compensatoryLeave = 0;
  int _unpaidLeave = 0;
  int _studyLeave = 0;
  int _emergencyLeave = 0;
  int _publicHoliday = 0;
  int _adoptionLeave = 0;
  int _parentalLeave = 0;
  int _religiousLeave = 0;
  int _earnedLeave = 0;
  int _otherLeave = 0;

  List<Map<String, String>> get leaveSummaryData => [
    {'title': 'Sick leave', 'count': '$_sickLeave Person'},
    {'title': 'Casual leave', 'count': '$_casualLeave Person'},
    {'title': 'Annual leave', 'count': '$_annualLeave Person'},
    {'title': 'Maternity leave', 'count': '$_maternityLeave Person'},
    {'title': 'Paternity leave', 'count': '$_paternityLeave Person'},
    {'title': 'Bereavement leave', 'count': '$_bereavementLeave Person'},
    {'title': 'Marriage leave', 'count': '$_marriageLeave Person'},
    {'title': 'Compensatory leave', 'count': '$_compensatoryLeave Person'},
    {'title': 'Unpaid leave', 'count': '$_unpaidLeave Person'},
    {'title': 'Study leave', 'count': '$_studyLeave Person'},
    {'title': 'Emergency leave', 'count': '$_emergencyLeave Person'},
    {'title': 'Public holiday', 'count': '$_publicHoliday Person'},
    {'title': 'Adoption leave', 'count': '$_adoptionLeave Person'},
    {'title': 'Parental leave', 'count': '$_parentalLeave Person'},
    {'title': 'Religious leave', 'count': '$_religiousLeave Person'},
    {'title': 'Earned Leave', 'count': '$_earnedLeave Person'},
    {'title': 'Other leave', 'count': '$_otherLeave Person'},
  ];

  // Attendance setters
  Future<void> setTotalEmployee(int count) async {
    _totalEmployee = count;
    notifyListeners();
  }

  Future<void> setPresentEmployee(int count) async {
    _presentEmployee = count;
    notifyListeners();
  }

  Future<void> setAbsentEmployee(int count) async {
    _absentEmployee = count;
    notifyListeners();
  }

  Future<void> setLatePunch(int count) async {
    _latePunch = count;
    notifyListeners();
  }

  // Leave setters
  Future<void> setSickLeave(int count) async {
    _sickLeave = count;
    notifyListeners();
  }

  Future<void> setCasualLeave(int count) async {
    _casualLeave = count;
    notifyListeners();
  }

  Future<void> setAnnualLeave(int count) async {
    _annualLeave = count;
    notifyListeners();
  }

  Future<void> setMaternityLeave(int count) async {
    _maternityLeave = count;
    notifyListeners();
  }

  Future<void> setPaternityLeave(int count) async {
    _paternityLeave = count;
    notifyListeners();
  }

  Future<void> setBereavementLeave(int count) async {
    _bereavementLeave = count;
    notifyListeners();
  }

  Future<void> setMarriageLeave(int count) async {
    _marriageLeave = count;
    notifyListeners();
  }

  Future<void> setCompensatoryLeave(int count) async {
    _compensatoryLeave = count;
    notifyListeners();
  }

  Future<void> setUnpaidLeave(int count) async {
    _unpaidLeave = count;
    notifyListeners();
  }

  Future<void> setStudyLeave(int count) async {
    _studyLeave = count;
    notifyListeners();
  }

  Future<void> setEmergencyLeave(int count) async {
    _emergencyLeave = count;
    notifyListeners();
  }

  Future<void> setPublicHoliday(int count) async {
    _publicHoliday = count;
    notifyListeners();
  }

  Future<void> setAdoptionLeave(int count) async {
    _adoptionLeave = count;
    notifyListeners();
  }

  Future<void> setParentalLeave(int count) async {
    _parentalLeave = count;
    notifyListeners();
  }

  Future<void> setReligiousLeave(int count) async {
    _religiousLeave = count;
    notifyListeners();
  }

  Future<void> setEarnedLeave(int count) async {
    _earnedLeave = count;
    notifyListeners();
  }

  Future<void> setOtherLeave(int count) async {
    _otherLeave = count;
    notifyListeners();
  }

  void updateSelectedDate(DateTime newDate) {
    _selectedDate = newDate;
    notifyListeners();
  }

  String formatDate(BuildContext context, DateTime selectedDate) {
    return "${selectedDate.day.toString().padLeft(2, '0')} ${getMonthName(context,selectedDate.month)} ${selectedDate.year}";
  }

  String getMonthName(BuildContext context, int month) {
    // Access the AppLocalizations instance for the current context/locale
    final apLn = AppLocalizations.of(context)!;

    // Use the switch statement to map the month number to the localized string
    switch (month) {
      case 1:
        return apLn.january;
      case 2:
        return apLn.february;
      case 3:
        return apLn.march;
      case 4:
        return apLn.april;
      case 5:
        return apLn.may;
      case 6:
        return apLn.june;
      case 7:
        return apLn.july;
      case 8:
        return apLn.august;
      case 9:
        return apLn.september;
      case 10:
        return apLn.october;
      case 11:
        return apLn.november;
      case 12:
        return apLn.december;
      default:
        return '';
    }
  }
}