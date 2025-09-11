import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/common_function/label_menu_button.dart';

class LabelPrimaryMenu extends StatelessWidget {
  final EdgeInsetsGeometry menuPadding;
  final double menuSpacing;
  final List<Widget> rowHeaderList;
  final List<Widget> menu;
  final List<Widget>? bottomMenu;
  final ScrollPhysics scrollPhysics;

  const LabelPrimaryMenu({
    super.key,
    this.menuPadding = EdgeInsets.zero,
    this.menuSpacing = 0,
    required this.rowHeaderList,
    required this.menu,
    this.bottomMenu,
    this.scrollPhysics = const AlwaysScrollableScrollPhysics(),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// Header section
        Container(
          height: 68.h,
          decoration: BoxDecoration(
              color: DColors.sInfoBackground,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))),
          child: Stack(children: [
            Align(alignment: Alignment.topCenter, child: Image.asset('assets/icons/rectangle.png')),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  LabelMenuButton(
                      imagePath: 'assets/icons/template.png',
                      title: AppLocalizations.of(context)!.template,
                      onPressed: () => context.commonProvider.clearAllContainerBorder()),
                  SizedBox(width: 4.w),
                  Container(width: 2, color: DColors.grey),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: rowHeaderList),
                  )
                ],
              ),
            ),
          ]),
        ),

        /// menu Button
        Expanded(
          child: SingleChildScrollView(
            physics: scrollPhysics,
            child: Padding(
              padding: menuPadding,
              child: Column(
                children: menu,
              ),
            ),
          ),
        ),

        /// Bottom Menu (Optional)
        if (bottomMenu != null && bottomMenu!.isNotEmpty)
          Container(
            height: 44.h,
            decoration: BoxDecoration(color: DColors.white, border: Border(top: BorderSide(color: DColors.grey, width: 2.0))),
            child: Row(
              children: bottomMenu!,
            ),
          ),
      ],
    );
  }
}
