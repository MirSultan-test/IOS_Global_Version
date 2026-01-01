import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../common_function/label_primary_menu.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';

class MenuImage extends StatelessWidget {
  const MenuImage({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menu: [
        SizedBox(height: DSizes.spaceBtwItems),

        /// gallery section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppLocalizations.of(context)!.selectImageFromGallery}:',
                style: Theme.of(context).textTheme.bodyLarge),
            PrimaryButton(
              width: 120.h,
              height: DSizes.buttonHeight,
              onPressed: () => context.imageTakeProvider.selectImageFormGallery(context),
              tittleText: Text(AppLocalizations.of(context)!.gallery),
            )
          ],
        ),
        SizedBox(height: DSizes.spaceBtwItems),

        /// Camera section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppLocalizations.of(context)!.selectImageFromPhone}:',
                style: Theme.of(context).textTheme.bodyLarge),
            PrimaryButton(
              width: 120.h,
              height: DSizes.buttonHeight,
              onPressed: () => context.imageTakeProvider.selectImageFormCamera(context),
              tittleText: Text(AppLocalizations.of(context)!.camera),
            )
          ],
        ),

        /// Alignment section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),

            // Move left
            IconButton(
              onPressed: () => context.commonProvider.alignmentLeft(
                  index: selectedImageIndex,
                  currentOffset: imageOffsets,
                  saveCurrentWidgetState: () => context.imageTakeProvider.saveCurrentImageState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_left),
            ),

            // Move right
            IconButton(
              onPressed: () => context.commonProvider.alignmentRight(
                  index: selectedImageIndex,
                  currentOffset: imageOffsets,
                  saveCurrentWidgetState: () => context.imageTakeProvider.saveCurrentImageState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_right),
            ),

            // Move to the top
            IconButton(
              onPressed: () => context.commonProvider.alignmentTop(
                  index: selectedImageIndex,
                  currentOffset: imageOffsets,
                  saveCurrentWidgetState: () => context.imageTakeProvider.saveCurrentImageState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_up),
            ),

            // Move to the bottom
            IconButton(
              onPressed: () => context.commonProvider.alignmentBottom(
                  index: selectedImageIndex,
                  currentOffset: imageOffsets,
                  saveCurrentWidgetState: () => context.imageTakeProvider.saveCurrentImageState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_down),
            ),
          ],
        ),
      ],
    );
  }
}
