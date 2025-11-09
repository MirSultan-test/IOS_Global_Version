import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import '../../../../../utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/constants/global_variable.dart';

class SerialNumberProvider extends ChangeNotifier {
  bool serialTextStyle = false;

  void setSerialNumberWidget(BuildContext context, bool flag) {
    context.textEditingProvider.saveCurrentTextWidgetState();
    showTextEditingWidget = flag;
    showSerialContainerFlag = flag;
    context.textEditingProvider.generateTextCode('1', 'serial');
    notifyListeners();
  }

  void setShowStyleContainer(bool flag) {
    serialTextStyle = flag;
    notifyListeners();
  }

  void inputData(String inputFlag, String value) {
    if (inputFlag == 'prefix') {
      prefixNumber[selectedTextIndex] = value;
    }

    if (inputFlag == 'suffix') {
      suffixNumber[selectedTextIndex] = value;
    }

    if (inputFlag == 'startValue') {
      textCodes[selectedTextIndex] = value;
    }

    if (inputFlag == 'increment') {
      int? parsedValue = int.tryParse(value);
      if (parsedValue != null) {
        incrementNumber[selectedTextIndex] = parsedValue;
      }
    }

    if (inputFlag == 'endPage') {
      int? parsedValue = int.tryParse(value);
      if (parsedValue != null) {
        endPageNumber[selectedTextIndex] = parsedValue;
      }
    }
    notifyListeners();
  }
}
