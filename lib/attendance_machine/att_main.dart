import 'package:com.grozziie.printer/attendance_machine/add_time_card.dart';
import 'package:com.grozziie.printer/attendance_machine/emp_list.dart';
import 'package:com.grozziie.printer/attendance_machine/salary_details/salary_details_list.dart';
import 'package:com.grozziie.printer/attendance_machine/setting.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../bottom_nav_bar.dart';
import '../shop/provider/product_provider.dart';
import '../utility/app_style.dart';

class AttMain extends StatefulWidget {
  static const routeName = '/attendanceMachineScreen';
  const AttMain({super.key});

  @override
  State<AttMain> createState() => _AttMainState();
}

class _AttMainState extends State<AttMain> {
  List<String> images = [
    'att.png',
    'emplist.png',
    'setting.png',
    'payslipicons.png',
  ];

  @override
  Widget build(BuildContext context) {
    List<String> texts = [
      AppLocalizations.of(context)!.attendance,
      AppLocalizations.of(context)!.employeeList,
      AppLocalizations.of(context)!.setting,
      AppLocalizations.of(context)!.paySlip,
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
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BottomNavBar(),
              ),
            );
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
                    crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      Widget nextScreen;
                      switch (index) {
                        case 0:
                          nextScreen = const AddTimeCard();
                          break;
                        case 1:
                          nextScreen = const EmpList();
                          break;
                        case 2:
                          nextScreen = const Setting();
                          break;
                        case 3:
                          nextScreen = const SalaryDetailsList();
                          break;
                        default:
                          nextScreen = const AddTimeCard(); // Fallback screen
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => nextScreen,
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
                                'assets/home/${images[index]}',
                                height: 30,
                                width: 50,
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Center(
                            child: Text(
                              texts[index],
                              style: TextStyle(fontSize: 12.sp, color: Theme.of(context).primaryColor),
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
