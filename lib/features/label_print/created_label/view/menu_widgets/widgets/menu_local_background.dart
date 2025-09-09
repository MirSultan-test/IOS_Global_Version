import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MenuLocalBackgroundImages extends StatelessWidget {
  const MenuLocalBackgroundImages({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      rowHeaderList: [
        /*LabelMenuButton(
          svgPath: DIcons.delete,

          title: AppLocalizations.of(context)!.delete,
          onPressed: () {
            context.localBackgroundProvider.deletedLocalBackgroundImageContainerFlag(false);
          },
        ),*/
      ],
      menu: [
        SizedBox(height: 20),

        /// gallery section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppLocalizations.of(context)!.selectImageFromGallery}:', style: Theme.of(context).textTheme.bodyLarge),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFD6E6F0), width: 3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12) // Rounded corners
                    ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                backgroundColor: Colors.white,
              ),
              onPressed: () {
                context.localBackgroundProvider.selectImageFormGallery(context);
              },
              child: Row(
                children: [
                  SvgPicture.asset(DIcons.selectGallery),
                  SizedBox(width: DSizes.spaceBtwItems),
                  Text(AppLocalizations.of(context)!.selectFromGallery,
                      style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.black)),
                ],
              ),
            )
          ],
        ),
      ],
    );
  }
}
