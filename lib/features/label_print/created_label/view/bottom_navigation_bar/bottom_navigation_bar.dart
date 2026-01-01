import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../authentication/signing/provider/signing_provider.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/dashboard_provider.dart';

class DBottomNavigationBar extends StatelessWidget {
  const DBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      height: 58.h,
      padding: EdgeInsets.only(left: 12, right: 12, bottom: 4),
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
                                      style: context.labelLarge.apply(color: Colors.white)),
                                ),
                              ),
                              SizedBox(height: DSizes.spaceBtwItems),
                              SizedBox(
                                height: DSizes.buttonHeight,
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    context.commonProvider.clearAllBorder();
                                    await Future.delayed(Duration(seconds: 1));

                                    if (!context.mounted) return;
                                    if (selectPlatform == 'Local') {
                                      context.dashBoardProvider.saveInLocal(context);
                                    } else if (selectPlatform == 'Server') {
                                      context.dashBoardProvider.saveInServer(context);
                                    }
                                  },
                                  icon: Icon(Icons.save, size: 24, color: Colors.white),
                                  label: Text(AppLocalizations.of(context)!.saveAs,
                                      style: context.labelLarge.apply(color: Colors.white)),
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
                                      style: context.labelLarge.copyWith(color: DColors.primary),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : PrimaryBottomSheet.showBottomSheet(
                          context: context,
                          height: 180.h,
                          widget: Column(
                            children: [
                              SizedBox(
                                height: DSizes.buttonHeight,
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    context.commonProvider.clearAllBorder();
                                    await Future.delayed(Duration(seconds: 1));

                                    if (!context.mounted) return;
                                    !isAdmin
                                        ? context.dashBoardProvider.saveInLocal(context)
                                        : context.dashBoardProvider.saveInServer(context);
                                  },
                                  icon: Icon(Icons.save, size: 24, color: Colors.white),
                                  label: Text(AppLocalizations.of(context)!.save,
                                      style: context.labelLarge.apply(color: Colors.white)),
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
                                      style: context.labelLarge.copyWith(color: DColors.primary),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                },
              )),
          SizedBox(width: DSizes.spaceBtwItems),

          /// print section
          Flexible(
            flex: 1,
            child: Consumer<DashboardProvider>(
              builder: (context, dashBoardProvider, child) {
                return PrimaryButton(
                  isLoading: isPrinterLoading,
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
