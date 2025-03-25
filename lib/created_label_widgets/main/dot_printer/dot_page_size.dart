import 'package:com.grozziie.printer/created_label_widgets/main/dot_printer/dot_level_main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../default/app_bar.dart';

class DotPrintPageDesign extends StatefulWidget {
  const DotPrintPageDesign({super.key});

  @override
  State<DotPrintPageDesign> createState() => _DotPrintPageDesignState();
}

class _DotPrintPageDesignState extends State<DotPrintPageDesign> {
  TextEditingController widthController = TextEditingController();
  TextEditingController heightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    setState(() {
      widthController.text = '203';
      heightController.text = '279';
    });
  }

  @override
  void dispose() {
    widthController.dispose();
    heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: appBar2(AppLocalizations.of(context)!.createLabel, context),
      body: Column(
        children: [
          //Width Container
          Container(
            width: double.infinity,
            height: 45.h,
            margin: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 10),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "${AppLocalizations.of(context)!.width}(mm)",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  alignment: Alignment.centerRight,
                  width: 50,
                  child: TextField(
                    onChanged: (value) {
                      int enteredWidth = int.tryParse(value) ?? 0;
                      if (enteredWidth > 203) {
                        widthController.text = '203';
                        widthController.selection =
                            TextSelection.fromPosition(TextPosition(offset: widthController.text.length));
                        Toaster.error('You can not input above the 203');
                      }
                    },
                    maxLines: 1,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                      hintText: '${AppLocalizations.of(context)!.width} mm',
                      alignLabelWithHint: true,
                    ),
                    controller: widthController,
                    enableInteractiveSelection: false,
                  ),
                ),
              ],
            ),
          ),

          //Height Container
          Container(
            width: double.infinity,
            height: 45.h,
            margin: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 10),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  child: Text("${AppLocalizations.of(context)!.height}(mm)",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Container(
                  alignment: Alignment.centerRight,
                  width: 50,
                  child: TextField(
                    onChanged: (value) {
                      int enteredHeight = int.tryParse(value) ?? 0;
                      if (enteredHeight > 279) {
                        heightController.text = '279';
                        heightController.selection =
                            TextSelection.fromPosition(TextPosition(offset: heightController.text.length));
                        Toaster.error('You can not input above the 279');
                      }
                    },
                    maxLines: 1,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      hintText: "${AppLocalizations.of(context)!.height}(mm)",
                      alignLabelWithHint: true,
                    ),
                    controller: heightController,
                    enableInteractiveSelection: false,
                  ),
                ),
              ],
            ),
          ),

          // Confirm button
          Container(
            width: double.infinity,
            height: 60.h,
            margin: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            padding: const EdgeInsets.all(10),
            child: ElevatedButton(
              onPressed: () {
                if (widthController.text.isEmpty || heightController.text.isEmpty) {
                  Toaster.error('Please input height and width value ');
                } else {
                  final width = double.parse(widthController.text);
                  final height = double.parse(heightController.text);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DotLevelPrinter(
                        getContainerWidth: width,
                        getContainerHeight: height,
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff004368),
              ),
              child: Text(AppLocalizations.of(context)!.oK),
            ),
          )
        ],
      ),
    );
  }
}
