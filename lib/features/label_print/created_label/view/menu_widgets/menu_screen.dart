import 'package:com.grozziie.printer/features/label_print/created_label/view/menu_widgets/widgets/menu_local_background.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/menu_widgets/widgets/menu_multiselect.dart';
import 'widgets/menu_line.dart';
import 'widgets/menu_text.dart';
import 'widgets/menu_table.dart';
import 'widgets/menu_emoji.dart';
import 'widgets/menu_image.dart';
import 'widgets/menu_shape.dart';
import 'widgets/menu_qrcode.dart';
import 'click_option.dart';
import 'package:flutter/material.dart';
import 'widgets/menu_barcode.dart';
import 'widgets/menu_background.dart';
import 'widgets/menu_serial_number.dart';
import '../../../../../../utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/menu_widgets/widgets/menu_date.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  Widget _chooseContainer() {
    if (showTextEditingContainerFlag) {
      return MenuText();
    } else if (showBarcodeContainerFlag) {
      return MenuBarcode();
    } else if (showQrcodeContainerFlag) {
      return MenuQrcode();
    } else if (showTableContainerFlag) {
      return MenuTable();
    } else if (showImageContainerFlag) {
      return MenuImage();
    } else if (showDateContainerFlag) {
      return MenuDate();
    } else if (showEmojiContainerFlag) {
      return MenuEmoji();
    } else if (showSerialContainerFlag) {
      return MenuSerialNumber();
    } else if (showShapeContainerFlag) {
      return MenuShape();
    } else if (showLineContainerFlag) {
      return MenuLine();
    } else if (showBackgroundImageContainerFlag) {
      return MenuBackgroundImage();
    } else if (showLocalBackgroundImageContainerFlag) {
      return MenuLocalBackgroundImages();
    }else if (showMultiSelectContainerFlag) {
      return MenuMultiselect();
    } else {
      return  MenuOptionButton();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _chooseContainer(),
      ),
    );
  }
}
