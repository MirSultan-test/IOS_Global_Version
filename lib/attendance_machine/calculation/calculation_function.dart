// double basicSalaryWithLeaveDeductions(
//     double monthlySalary, double workingDaysInMonth, int leaveDays, int missFullPunch,int missHalfPunch) {
//   double dailyRate = monthlySalary / workingDaysInMonth;
//   return (missFullPunch * leaveDays) * dailyRate;
// }

double basicSalaryWithLeaveDeductions(
  double monthlySalary,
  double workingDaysInMonth,
  int leaveDays,
  int missFullPunch,
  int missHalfPunch,
) {
  double dailyRate = monthlySalary / workingDaysInMonth;
  double fullDayDeduction = missFullPunch * leaveDays * dailyRate;
  double halfDayDeduction = missHalfPunch * leaveDays * (dailyRate / 2);

  print('fullDayDeduction $fullDayDeduction');
  print('halfDayDeduction $halfDayDeduction');

  return (fullDayDeduction + halfDayDeduction);
}

double pieceRatePayWithLeaveImpact(
  int unitsProduced,
  double unitRate,
) {
  double weeklyPay = unitsProduced * unitRate;
  return weeklyPay;
}

// Late Attendance Penalty
double calculateLateAttendancePenalty(double penaltyPerOccurrence, int lateCount) {
  double totalPenalty = penaltyPerOccurrence * lateCount;
  return totalPenalty;
}

// Early Departure Deduction
double calculateEarlyDepartureDeduction(double penaltyPerOccurrence, int earlyDepartureCount) {
  double totalPenalty = penaltyPerOccurrence * earlyDepartureCount;
  return totalPenalty;
}

// Hourly Rate for Lateness
double calculateLatenessDeduction(double hourlyRate, double hoursLate) {
  double deduction = hourlyRate * hoursLate;
  return deduction;
}

// No Tolerance Policy
double applyNoTolerancePolicy(double graceTime, double totalLatenessHours, double fixedPenalty) {
  return totalLatenessHours > graceTime ? fixedPenalty : 0;
}

// Incremental Lateness Penalty
double calculateIncrementalLatenessPenalty(int occurrences, double incrementValue) {
  double totalPenalty = 0;
  for (int i = 1; i <= occurrences; i++) {
    totalPenalty += i * incrementValue; // Penalty increments by 10 for each occurrence
  }
  return totalPenalty;
}

// Shift-Specific Lateness Deductions
double calculateShiftLateness(String shift, int latenessCount, double dayRate, double nightRate) {
  double deduction = shift == 'Morning' ? dayRate : nightRate;
  double value = deduction * latenessCount;
  return value;
}

// Missed Punch Deduction
double calculateMissPunchDeduction(double costPerMissedPunch, int missedPunchCount, int acceptableMisses) {
  if (missedPunchCount > acceptableMisses) {
    return costPerMissedPunch * (missedPunchCount - acceptableMisses);
  }
  return 0.0;
}

double calculateMissedFullDayDeduction(int missedEntryCount, double deductAmount) {
  return missedEntryCount * deductAmount;
}
