import 'package:com.grozziie.printer/attendance_machine/att_main.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../common_function/style/slider/slider.dart';
import '../data_layer/server/repository/product/product_repository.dart';
import '../shop/provider/product_provider.dart';
import '../utility/app_style.dart';
import '../utility/shimmer_loading/shimmer_loading.dart';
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

    final List<Widget> pages = [
      AttMain(),
      DeviceSetup(),
    ];
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
          ),
          onPressed: () async {
            //await BluetoothConstants.connectedDevice!.disconnect();
            Navigator.pushNamed(context, RouteNames.mainScreen);
          },
        ),
        title: Text(
          AppLocalizations.of(context)!.attendanceMachine,
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Consumer<ProductRepository>(
            builder: (context, value, child) {
              return SizedBox(
                height: 0.2.sh,
                child: value.isLoading
                    ? ShimmerLoading(
                  height: 0.2.sh,
                )
                    : CommonSlider(
                    imageUrls: value.attendanceSliderImage,
                    imageUrlsLink: value.attendanceSliderProductLink,
                    mark: value.attendanceLinkMark),
              );
            },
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
