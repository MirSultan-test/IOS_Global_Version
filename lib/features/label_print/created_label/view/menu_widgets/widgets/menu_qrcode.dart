import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../common_function/label_inputfield_dialog.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class MenuQrcode extends StatelessWidget {
  const MenuQrcode({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      verticalPadding: 8,
      menu: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.content, style: context.bodyLarge),
            InkWell(
              onTap: () => inputFieldDialog(
                context: context,
                inputControllers: qrcodeControllers,
                selectIndex: selectedQRCodeIndex,
                listCodes: qrCodes,
                onChanged: (value) {
                  context.qrCodeProvider.updateQrcodeInputData(value);
                },
              ),
              child: Container(
                height: 36.h,
                width: 200.w,
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(8))),
                child: Center(
                    child: (qrCodes.isNotEmpty && selectedQRCodeIndex < qrCodes.length)
                        ? Text(qrCodes[selectedQRCodeIndex], style: context.bodyLarge)
                        : Text('5678', style: context.bodyLarge)),
              ),
            )
          ],
        ),
        SizedBox(height: DSizes.spaceBtwItems.h),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppLocalizations.of(context)!.encoding} ${AppLocalizations.of(context)!.type}',
                style: context.bodyLarge),
            Container(
              height: 36.h,
              width: 200.w,
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(8))),
              child: Center(
                child: Text(AppLocalizations.of(context)!.qrCode, style: context.bodyLarge),
              ),
            )
          ],
        ),
        SizedBox(height: DSizes.spaceBtwItems.h),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.alignment, style: context.bodyLarge),

            // Move left
            IconButton(
              onPressed: () => context.commonProvider.alignmentLeft(
                  index: selectedQRCodeIndex,
                  currentOffset: qrCodeOffsets,
                  saveCurrentWidgetState: () => context.qrCodeProvider.saveCurrentQrcodeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_left),
            ),

            // Move right
            IconButton(
              onPressed: () => context.commonProvider.alignmentRight(
                  index: selectedQRCodeIndex,
                  currentOffset: qrCodeOffsets,
                  saveCurrentWidgetState: () => context.qrCodeProvider.saveCurrentQrcodeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_right),
            ),

            // Move to the top
            IconButton(
              onPressed: () => context.commonProvider.alignmentTop(
                  index: selectedQRCodeIndex,
                  currentOffset: qrCodeOffsets,
                  saveCurrentWidgetState: () => context.qrCodeProvider.saveCurrentQrcodeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_up),
            ),

            // Move to the bottom
            IconButton(
              onPressed: () => context.commonProvider.alignmentBottom(
                  index: selectedQRCodeIndex,
                  currentOffset: qrCodeOffsets,
                  saveCurrentWidgetState: () => context.qrCodeProvider.saveCurrentQrcodeState()),
              icon: const Icon(CupertinoIcons.arrowtriangle_down),
            ),
          ],
        ),
      ],
    );
  }
}
