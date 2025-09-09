import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../common_function/label_menu_button.dart';
import '../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';

class MenuOptionButton extends StatelessWidget {
  const MenuOptionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menuPadding: const EdgeInsets.symmetric(vertical: 12),
      menuSpacing: 12.h,
      rowHeaderList: [],
      menu: [
        /// first option row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LabelMenuButton(
              svgPath: DIcons.text,
              title: AppLocalizations.of(context)!.text,
              onPressed: () => context.textProvider.setTextEditing(true, 'Double Click here'),
            ),
            LabelMenuButton(
              svgPath: DIcons.barCode,
              title: AppLocalizations.of(context)!.barcode,
              onPressed: () => context.barcodeProvider.setShowBarcodeWidget(true, '1234'),
            ),
            LabelMenuButton(
              svgPath: DIcons.qrCode,
              title: AppLocalizations.of(context)!.qrCode,
              onPressed: () => context.qrcodeProvider.setShowQrcodeWidget(true, '5678'),
            ),
            LabelMenuButton(
              svgPath: DIcons.table,
              title: AppLocalizations.of(context)!.table,
              onPressed: () => context.tableProvider.setShowTableWidget(true),
            ),
          ],
        ),

        /// second option row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LabelMenuButton(
              svgPath: DIcons.image_02,
              // imagePath: 'assets/icons/images.png',
              title: AppLocalizations.of(context)!.image,
              onPressed: () => context.imageTakeProvider.setShowImageWidget(true),
            ),
            LabelMenuButton(
              svgPath: DIcons.scan,
              // imagePath: 'assets/icons/scan.png',
              title: AppLocalizations.of(context)!.scan,
              onPressed: () => context.scanProvider.scanTextBarcodeQrcode(context),
            ),
            LabelMenuButton(
              svgPath: DIcons.dateTime,
              // imagePath: 'assets/icons/time.png',
              title: AppLocalizations.of(context)!.time,
              onPressed: () {
                context.timeProvider.setDateTimeWidget(context, true);
              },
            ),
            LabelMenuButton(
              svgPath: DIcons.emoji,
              // imagePath: 'assets/icons/emoji_icon.png',
              title: AppLocalizations.of(context)!.emoji,
              onPressed: () => context.emojiProvider.setEmojiContainer(true),
            ),
          ],
        ),

        /// third option row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LabelMenuButton(
              svgPath: DIcons.slNumber,
              // imagePath: 'assets/icons/serial_number.png',
              title: AppLocalizations.of(context)!.serialNumber,
              onPressed: () => context.serialNumberProvider.setSerialNumberWidget(context, true),
            ),
            LabelMenuButton(
              svgPath: DIcons.shape,
              // imagePath: 'assets/icons/shape.png',
              title: AppLocalizations.of(context)!.shape,
              onPressed: () => context.shapeProvider.setShowFigureWidget(true),
            ),
            LabelMenuButton(
              svgPath: DIcons.line,
              // imagePath: 'assets/icons/line.png',
              title: AppLocalizations.of(context)!.line,
              onPressed: () => context.lineProvider.setShowLineWidget(true),
            ),
            LabelMenuButton(
              svgPath: DIcons.backgroundIcon,
              // imagePath: 'assets/images/background_image.png',
              title: AppLocalizations.of(context)!.backgroundImage,
              onPressed: () => context.backImagesProvider.setBackgroundImageContainerFlag(true),
            ),
          ],
        ),

        /// Fourth option row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LabelMenuButton(
              svgPath: DIcons.localBackgroundIcon,
              title: AppLocalizations.of(context)!.localBackground,
              onPressed: () => context.localBackgroundProvider.setLocalBackgroundImageContainerFlag(true),
            ),
          ],
        ),
      ],
    );
  }
}
