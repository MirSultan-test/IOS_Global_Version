import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class DataInputDialog extends StatefulWidget {
  const DataInputDialog({super.key});


  @override
  _DataInputDialogState createState() => _DataInputDialogState();
}

class _DataInputDialogState extends State<DataInputDialog> {
  final TextEditingController inputContainer = TextEditingController();
  final FocusNode inputFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Show the keyboard programmatically
      inputFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    inputContainer.dispose();
    inputFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      alignment: Alignment.bottomCenter,
      insetPadding: REdgeInsets.symmetric(vertical: 5,horizontal: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Container(
        margin: REdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(10.r)),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                textAlign: TextAlign.center,
                focusNode: inputFocusNode,
                controller: inputContainer,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    //barcodeData = value; // Update labelText
                  });
                },
              ),
            ),
            TextButton(
              onPressed: () {
                final inputText = inputContainer.text;
                if (inputText.isNotEmpty) {
                  setState(() {
                   // barcodeData = inputText; // Update barcode data
                  });
                  Navigator.pop(context);
                }
              },
              child:  Text(AppLocalizations.of(context)!.confirm),
            ),
          ],
        ),
      ),
    );
  }
}











