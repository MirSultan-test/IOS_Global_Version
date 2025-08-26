import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import '../../../../authentication/signing/provider/signing_provider.dart';
import 'package:com.grozziie.printer/common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/dashboard_provider.dart';

class DBottomNavigationBar extends StatelessWidget {
  const DBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      height: 70.h,
      color: Colors.white,
      child: Row(
        children: [
          /// save function
          Flexible(
              flex: 1,
              child: CancelButton(
                height: DSizes.buttonHeight,
                tittle: AppLocalizations.of(context)!.save,
                onPressed: () async {
                  selectPlatform == 'Local' || (selectPlatform == 'Server' && isAdmin)
                      ? PrimaryBottomSheet.showBottomSheet(
                          context: context,
                          height: 210.h,
                          widget: Column(
                            children: [
                              SizedBox(
                                height: DSizes.buttonHeight,
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    (selectPlatform == 'Server' && isAdmin)
                                        ? context.dashBoardProvider.updatedInServer(context)
                                        : context.dashBoardProvider.updatedInLocal(context);
                                  },
                                  icon: Icon(Icons.save, size: 24, color: Colors.white),
                                  label: Text(AppLocalizations.of(context)!.update,
                                      style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                ),
                              ),
                              SizedBox(height: DSizes.spaceBtwItems),
                              SizedBox(
                                height: DSizes.buttonHeight,
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    context.commonProvider.clearAllContainerBorder();
                                    await Future.delayed(Duration(seconds: 1));

                                    if (selectPlatform == 'Local') {
                                      context.dashBoardProvider.saveInLocal(context);
                                    } else if (selectPlatform == 'Server') {
                                      context.dashBoardProvider.saveInServer(context);
                                    }
                                  },
                                  icon: Icon(Icons.save, size: 24, color: Colors.white),
                                  label: Text(AppLocalizations.of(context)!.saveAs,
                                      style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                ),
                              ),
                              SizedBox(height: DSizes.spaceBtwItems),

                              /// cancel button
                              SizedBox(
                                width: double.infinity,
                                height: DSizes.buttonHeight,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      AppLocalizations.of(context)!.cancel,
                                      style: TextStyle(fontSize: 16.sp, color: DColors.primary),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : PrimaryBottomSheet.showBottomSheet(
                          context: context,
                          height: 210.h,
                          widget: Column(
                            children: [
                              SizedBox(
                                height: DSizes.buttonHeight,
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    context.commonProvider.clearAllContainerBorder();
                                    await Future.delayed(Duration(seconds: 1));
                                    !isAdmin
                                        ? context.dashBoardProvider.saveInLocal(context)
                                        : context.dashBoardProvider.saveInServer(context);
                                  },
                                  icon: const Icon(Icons.save, size: 24, color: Colors.white),
                                  label: Text(AppLocalizations.of(context)!.save,
                                      style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                ),
                              ),
                              const SizedBox(height: DSizes.spaceBtwItems),

                              /// cancel button
                              SizedBox(
                                width: double.infinity,
                                height: DSizes.buttonHeight,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      AppLocalizations.of(context)!.cancel,
                                      style: TextStyle(fontSize: 16.sp, color: DColors.primary),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                },
              )),
          const SizedBox(width: DSizes.spaceBtwItems),
          Flexible(
            flex: 1,
            child: Consumer<DashboardProvider>(
              builder: (context, dashBoardProvider, child) {
                return PrimaryButton(
                  isLoading: dashBoardProvider.isPrinterLoading,
                  height: DSizes.buttonHeight,
                  onPressed: () => dashBoardProvider.print(context),
                  tittleText: Text(AppLocalizations.of(context)!.print),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
