import 'package:intl/intl.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TimeDatePickerProvider with ChangeNotifier {
  DateFormat? selectedFormatDate = DateFormat('MMMM d, yyyy');
  DateTime selectDate = DateTime.now();
  TimeOfDayFormat selectFormat = TimeOfDayFormat.h_colon_mm_space_a;
  TimeOfDay selectTime = TimeOfDay.now();

  bool timeFormat = false;
  bool dateFormat = false;
  bool showStyleContainer = false;
  bool timeTextStyle = false;

  TimeDatePickerProvider() {
    selectTime = TimeOfDay.now();
    selectFormat = TimeOfDayFormat.h_colon_mm_space_a;
    selectDate = DateTime.now();
    selectedFormatDate = DateFormat('MMMM d, yyyy');
  }

  void setDateTimeWidget(BuildContext context, bool flag) {
    context.textEditingProvider.saveCurrentTextWidgetState();
    showTextEditingWidget = flag;
    showDateContainerFlag = flag;
    context.textEditingProvider.generateTextCode(getFormattedDateTime(), 'time');
    notifyListeners();
  }

  void setShowStyleContainer(bool flag) {
    timeTextStyle = flag;
    notifyListeners();
  }

  void showDatePickerDialog(BuildContext context) {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(10.r), topRight: Radius.circular(10.r)),
      ),
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              height: 300.h,
              width: double.infinity,
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey, width: 2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close, size: 20),
                        ),
                        TextButton(
                            onPressed: () {
                              dateFormat = false;
                              setState(() {});
                            },
                            child: Text('${AppLocalizations.of(context)!.date}',
                                style: !dateFormat
                                    ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                    : context.bodyMedium)),
                        TextButton(
                          onPressed: () {
                            dateFormat = !dateFormat;
                            setState(() {});
                          },
                          child: Text('${AppLocalizations.of(context)!.format}',
                              style: dateFormat
                                  ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                  : Theme.of(context).textTheme.bodyMedium),
                        ),
                        IconButton(
                            onPressed: () {
                              textCodes[selectedTextIndex] = getFormattedDateTime();
                              notifyListeners();
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.done, size: 20)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: dateFormat ? dateFormatSelectionWidget() : showDatePickerWidget(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showTimeDatePickerDialog(BuildContext context) {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(10.r), topRight: Radius.circular(10.r)),
      ),
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SizedBox(
              height: 300.h,
              width: double.infinity,
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey, width: 2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close, size: 20),
                        ),
                        TextButton(
                            onPressed: () {
                              timeFormat = false;
                              setState(() {});
                            },
                            child: Text('${AppLocalizations.of(context)!.time}',
                                style: !timeFormat
                                    ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                    : Theme.of(context).textTheme.bodyMedium)),
                        TextButton(
                          onPressed: () {
                            timeFormat = !timeFormat;
                            setState(() {});
                          },
                          child: Text('${AppLocalizations.of(context)!.format}',
                              style: timeFormat
                                  ? const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
                                  : Theme.of(context).textTheme.bodyMedium),
                        ),
                        IconButton(
                            onPressed: () {
                              textCodes[selectedTextIndex] = getFormattedDateTime();
                              notifyListeners();
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.done, size: 20)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: timeFormat ? timeFormatSelectionDialog() : timePickerDialog(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget showDatePickerWidget() {
    return CupertinoDatePicker(
      mode: CupertinoDatePickerMode.date,
      initialDateTime: selectDate,
      minimumYear: 1900,
      maximumYear: 2100,
      onDateTimeChanged: (DateTime newDateTime) {
        selectDate = newDateTime;
        notifyListeners();
      },
    );
  }

  int _getSelectedIndexDate() {
    if (selectedFormatDate == null) {
      return 3;
    } else if (selectedFormatDate!.pattern == 'MMMM d, yyyy') {
      return 0;
    } else if (selectedFormatDate!.pattern == 'yyyy-MM-dd') {
      return 1;
    } else if (selectedFormatDate!.pattern == 'dd/MM/yyyy') {
      return 2;
    } else {
      return 0;
    }
  }

  Widget dateFormatSelectionWidget() {
    return SizedBox(
      height: 200.0,
      child: CupertinoPicker(
        itemExtent: 50.0,
        scrollController: FixedExtentScrollController(initialItem: _getSelectedIndexDate()),
        onSelectedItemChanged: (int index) {
          switch (index) {
            case 0:
              selectedFormatDate = DateFormat('MMMM d, yyyy');
              break;
            case 1:
              selectedFormatDate = DateFormat('yyyy-MM-dd');
              break;
            case 2:
              selectedFormatDate = DateFormat('dd/MM/yyyy');
              break;
            case 3:
              selectedFormatDate = null;
              break;
          }
        },
        children: const [
          Text('MMMM d, yyyy'),
          Text('yyyy-MM-dd'),
          Text('dd/MM/yyyy'),
          Text('No'),
        ],
      ),
    );
  }

  Widget timePickerDialog() {
    return CupertinoDatePicker(
      mode: CupertinoDatePickerMode.time,
      initialDateTime: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
        selectTime.hour,
        selectTime.minute,
      ),
      onDateTimeChanged: (DateTime newDateTime) {
        selectTime = TimeOfDay.fromDateTime(newDateTime);
        notifyListeners();
      },
    );
  }

  int _getSelectedIndex() {
    switch (selectFormat) {
      case TimeOfDayFormat.h_colon_mm_space_a:
        return 0;
      case TimeOfDayFormat.h_colon_mm_colon_ss_space_a:
        return 1;
      case TimeOfDayFormat.H_colon_mm:
        return 2;
      case TimeOfDayFormat.H_colon_mm_colon_ss:
        return 3;
      case TimeOfDayFormat.None:
        return 4;
    }
  }

  Widget timeFormatSelectionDialog() {
    return SizedBox(
      height: 200.0,
      child: CupertinoPicker(
        itemExtent: 50,
        scrollController: FixedExtentScrollController(initialItem: _getSelectedIndex()),
        onSelectedItemChanged: (int index) {
          switch (index) {
            case 0:
              selectFormat = TimeOfDayFormat.h_colon_mm_space_a;
              break;
            case 1:
              selectFormat = TimeOfDayFormat.h_colon_mm_colon_ss_space_a;
              break;
            case 2:
              selectFormat = TimeOfDayFormat.H_colon_mm;
              break;
            case 3:
              selectFormat = TimeOfDayFormat.H_colon_mm_colon_ss;
              break;
            case 4:
              selectFormat = TimeOfDayFormat.None;
              break;
          }
        },
        children: const [
          Text('h:mm a'),
          Text('h:mm:ss a'),
          Text('HH:mm'),
          Text('HH:mm:ss'),
          Text('No'),
        ],
      ),
    );
  }

  String getFormattedDate() {
    if (selectedFormatDate == null) {
      return '';
    }
    return selectedFormatDate!.format(selectDate);
  }

  String getFormattedTime() {
    if (selectFormat == TimeOfDayFormat.None) {
      return '';
    }

    final dateTime = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      selectTime.hour,
      selectTime.minute,
    );

    switch (selectFormat) {
      case TimeOfDayFormat.h_colon_mm_space_a:
        return DateFormat('h:mm a').format(dateTime);
      case TimeOfDayFormat.h_colon_mm_colon_ss_space_a:
        return DateFormat('h:mm:ss a').format(dateTime);
      case TimeOfDayFormat.H_colon_mm:
        return DateFormat('HH:mm').format(dateTime);
      case TimeOfDayFormat.H_colon_mm_colon_ss:
        return DateFormat('HH:mm:ss').format(dateTime);
      default:
        return 'Invalid TimeOfDayFormat'; // Return a default message for invalid format
    }
  }

  String getFormattedDateTime() {
    String formattedDate = getFormattedDate();
    String formattedTime = getFormattedTime();

    if (formattedTime.isNotEmpty) {
      formattedDate += ' $formattedTime';
    }
    return formattedDate;
  }
}

enum TimeOfDayFormat {
  h_colon_mm_space_a,
  h_colon_mm_colon_ss_space_a,
  H_colon_mm,
  H_colon_mm_colon_ss,
  None,
}
