import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';

import '../../../../utility/constants/global_variable.dart';

Future<void> inputFieldDialog({
  required BuildContext context,
  required List<TextEditingController> inputControllers,
  required int selectIndex,
  required Function(String) onChanged,
  List<String>? listCodes,
  TextInputType? selectInputType,
}) async {
  String? shouldShowText;
  if (["Double Click here", "1234", "5678"].contains(listCodes![selectIndex])) {
    shouldShowText = "";
  } else {
    shouldShowText = listCodes[selectIndex];
  }
  inputControllers[selectIndex] = TextEditingController(text: shouldShowText);

  final TextEditingController inputTextEditingController = inputControllers[selectIndex];
  final FocusNode inputFocusNode = FocusNode();

  // listener for focus change
  inputFocusNode.addListener(() {
    if (!inputFocusNode.hasFocus) {
      inputDataSave(context);
    }
  });

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        alignment: Alignment.bottomCenter,
        insetPadding: const EdgeInsets.all(4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            border: Border.all(color: Colors.black12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.7,
                child: TextFormField(
                  autofocus: true,
                  textAlign: TextAlign.center,
                  controller: inputTextEditingController,
                  textInputAction: TextInputAction.newline,
                  keyboardType: selectInputType ?? TextInputType.multiline,
                  maxLines: null,
                  decoration:
                      InputDecoration(border: InputBorder.none, hintText: AppLocalizations.of(context)!.writeContainerTextHere),
                  onChanged: onChanged,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppLocalizations.of(context)!.confirm,
                  style: Theme.of(context).textTheme.labelLarge!.copyWith(color: DColors.primary),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void inputDataSave(BuildContext context) {
  if (textBorder == true) {
    context.textEditingProvider.saveCurrentTextWidgetState();
  } else if (barcodeBorder == true) {
    context.barcodeProvider.saveCurrentBarcodeState();
  } else if (qrcodeBorder == true) {
    context.qrCodeProvider.saveCurrentQrcodeState();
  } else if (tableBorder == true) {
    context.tableProvider.saveCurrentTableState();
  }
}
