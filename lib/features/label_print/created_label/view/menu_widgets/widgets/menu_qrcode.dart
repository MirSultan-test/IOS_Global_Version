import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import '../../../common_function/label_inputfield_dialog.dart';
import '../../../../../../utility/constants/global_variable.dart';

class MenuQrcode extends StatelessWidget {
  const MenuQrcode({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menuPadding: EdgeInsets.symmetric(vertical: DSizes.spaceBtwItems),
      menuSpacing: DSizes.spaceBtwItems.h,
      rowHeaderList: [
        LabelMenuButton(
          svgPath: DIcons.delete,
          // imagePath: 'assets/icons/delete_icon.png',
          title: AppLocalizations.of(context)!.delete,
          onPressed: () => context.qrcodeProvider.deleteQRCode(selectedQRCodeIndex),
        ),
      ],
      menu: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.content, style: Theme.of(context).textTheme.bodyLarge),
            InkWell(
              onTap: () => inputFieldDialog(
                context: context,
                inputControllers: qrcodeControllers,
                selectIndex: selectedQRCodeIndex,
                listCodes: qrCodes,
                onChanged: (value) {
                  context.qrcodeProvider.updateQrcodeInputData(value);
                },
              ),
              child: Container(
                height: 36.h,
                width: 200.w,
                decoration:
                    BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(8))),
                child: Center(
                  child: Text(qrCodes[selectedQRCodeIndex], style: Theme.of(context).textTheme.bodyLarge),
                ),
              ),
            )
          ],
        ),
        const SizedBox(height: DSizes.spaceBtwItems),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${AppLocalizations.of(context)!.encoding} ${AppLocalizations.of(context)!.type}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Container(
              height: 36.h,
              width: 200.w,
              decoration:
                  BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(8))),
              child: Center(
                child: Text(AppLocalizations.of(context)!.qrCode, style: Theme.of(context).textTheme.bodyLarge),
              ),
            )
          ],
        )
      ],
    );
  }
}
