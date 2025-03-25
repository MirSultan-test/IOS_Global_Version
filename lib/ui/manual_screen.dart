import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:provider/provider.dart';
import '../default/function_button.dart';
import '../shop/provider/product_provider.dart';
import '../utility/app_style.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ManualScreen extends StatefulWidget {
  static const routeName = '/manualScreen';

  const ManualScreen({super.key});
  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  double containerX = 250.0;
  double containerY = 500.0;
  double dragX = 0.0;
  double dragY = 0.0;
  double iconSize = 150.0;
  bool isBackPressed = false;

  final List<String> imagePaths = [
    'assets/home/dot.png',
    'assets/home/thermal.png',
    'assets/home/attendance.png',
  ];
  // Define a list of routes corresponding to each button index
  final List<String> routes = [
    '/dotScreen',
    '/thermalScreen',
    '/attendanceScreen',
  ];

  @override
  Widget build(BuildContext context) {
    final List<String> deviceName = [
      AppLocalizations.of(context)!.dotPrinter,
      AppLocalizations.of(context)!.thermal,
      AppLocalizations.of(context)!.attendance,
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appBar2(AppLocalizations.of(context)!.selectDevice, context),
      body: SingleChildScrollView(
        child: Column(
          children: [
            PresentationSliderDot(
              imageUrls: context.read<ProductProvider>().devicePageSliderImage,
              sliderImageProductLinks:
                  context.read<ProductProvider>().devicePageSliderLinkImage,
            ),
            _buildContainerPrint(deviceName),
            // _buildCreatedLabel(),
          ],
        ),
      ),
    );
  }

  Container _buildContainerPrint(List<String>deviceName) {
    return Container(
      height: 320.h,
      margin: REdgeInsets.all(15),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
        ),
        itemCount: 3, // Number of items in your grid
        itemBuilder: (context, index) {
          return FunctionButtonWidget3(
            imageAssetPath:
                imagePaths[index], // Replace with appropriate image path
            buttonText: deviceName[index], // Replace with appropriate text
            onPressed: () {
              // Handle button tap
              Navigator.pushNamed(context, routes[index]);
            },
          );
        },
      ),
    );
  }
}
