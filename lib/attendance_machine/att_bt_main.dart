import 'package:com.grozziie.printer/attendance_machine/att_main.dart';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../bottom_nav_bar.dart';
import '../shop/provider/product_provider.dart';
import '../utility/app_style.dart';
import 'device _setup.dart';

class AttBtMain extends StatefulWidget {
  const AttBtMain({super.key});

  @override
  State<AttBtMain> createState() => _AttBtMainState();
}

class _AttBtMainState extends State<AttBtMain> {
  List<String> images = [
    'attscan.png',
    'attsetting.png',
  ];

  @override
  Widget build(BuildContext context) {
    List<String> texts = [
      AppLocalizations.of(context)!.cardScan,
      AppLocalizations.of(context)!.deviceSetup,
    ];
    // Replace with the actual widgets or pages you want to navigate to
    final List<Widget> pages = [
      AttMain(), // Replace with the actual widget for "Card Scan"
      DeviceSetup(), // Replace with the actual widget for "Device setup"
    ];
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
          ),
          onPressed: () async {
            //await BluetoothConstants.connectedDevice!.disconnect();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BottomNavBar(),
              ),
            );
          },
        ),
        title: Text(
          AppLocalizations.of(context)!.attendance,
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          PresentationSliderDot(
            imageUrls: context.read<ProductProvider>().labelPageSliderImage,
            sliderImageProductLinks: context.read<ProductProvider>().labelPageSliderLinkImage,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: 2,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => pages[index],
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.6),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                'assets/icons/${images[index]}',
                                height: 40,
                                width: 40,
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Center(
                            child: Text(
                              texts[index],
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
