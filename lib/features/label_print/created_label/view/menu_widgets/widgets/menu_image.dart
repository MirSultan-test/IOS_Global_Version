import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/global_variable.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MenuImage extends StatelessWidget {
  const MenuImage({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menuPadding: const EdgeInsets.all(DSizes.spaceBtwItems),
      menuSpacing: DSizes.spaceBtwItems.h,
      rowHeaderList: [
        LabelMenuButton(
          imagePath: 'assets/icons/rotated_icon.png',
          title: AppLocalizations.of(context)!.rotate,
          onPressed: () => context.commonProvider.rotateFunction(imageCodesContainerRotations, selectedImageIndex),
        ),
        LabelMenuButton(
          svgPath: DIcons.delete,
          // imagePath: 'assets/icons/delete_icon.png',
          title: AppLocalizations.of(context)!.delete,
          onPressed: () => context.imageTakeProvider.deleteImageCode(selectedImageIndex),
        ),
      ],
      menu: [
        /// gallery section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppLocalizations.of(context)!.selectImageFromGallery}:', style: Theme.of(context).textTheme.bodyLarge),
            PrimaryButton(
              width: 120.h,
              height: DSizes.buttonHeight,
              onPressed: () => context.imageTakeProvider.selectImageFormGallery(context),
              tittleText: Text(AppLocalizations.of(context)!.gallery),
            )
          ],
        ),
        const SizedBox(height: DSizes.spaceBtwItems),

        /// Camera section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppLocalizations.of(context)!.selectImageFromPhone}:', style: Theme.of(context).textTheme.bodyLarge),
            PrimaryButton(
              width: 120.h,
              height: DSizes.buttonHeight,
              onPressed: () => context.imageTakeProvider.selectImageFormCamera(context),
              tittleText: Text(AppLocalizations.of(context)!.camera),
            )
          ],
        ),
      ],
    );
  }
}
