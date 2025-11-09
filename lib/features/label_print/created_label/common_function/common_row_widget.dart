import 'package:flutter/material.dart';
import '../../../../utility/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class CommonRowWidget extends StatefulWidget {
  const CommonRowWidget({
    super.key,
    required this.labelText,
    required this.iconPathLeft,
    required this.iconPathRight,
    required this.removeIconPath,
    required this.onPressLeft,
    required this.onPressRight,
    required this.onPressRemove,
  });

  final String labelText;
  final String iconPathLeft;
  final String iconPathRight;
  final String removeIconPath;
  final void Function(int count)? onPressLeft;
  final void Function(int count)? onPressRight;
  final VoidCallback? onPressRemove;

  @override
  State<CommonRowWidget> createState() => _CommonRowWidgetState();
}

class _CommonRowWidgetState extends State<CommonRowWidget> {
  int currentValue = 1;

  void _showInputDialog() {
    if (!context.tableProvider.checkSelectCell()) return;
    final controller = TextEditingController(text: currentValue.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          alignment: Alignment.bottomCenter,
          insetPadding: const EdgeInsets.all(4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(10)),
              border: Border.all(color: Colors.black12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: TextFormField(
                    controller: controller,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    maxLines: 1,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final parsed = int.tryParse(controller.text);
                    if (parsed != null && parsed > 0) {
                      setState(() {
                        currentValue = parsed;
                      });
                    }
                    Navigator.pop(context);
                  },
                  child: Text(
                    AppLocalizations.of(context)!.confirm,
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(color: DColors.primary),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                    width: 60,
                    child:
                        Text(widget.labelText, maxLines: 1, style: context.bodyLarge.copyWith(overflow: TextOverflow.ellipsis))),
                Expanded(
                    child: Row(
                  children: [
                    IconButton(
                      onPressed: () => widget.onPressLeft?.call(currentValue),
                      icon: ImageIcon(AssetImage(widget.iconPathLeft)),
                    ),
                    SizedBox(width: 6.w),
                    GestureDetector(
                      onTap: _showInputDialog,
                      child: Container(
                        width: 60.w,
                        height: 30.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey),
                          borderRadius: const BorderRadius.all(Radius.circular(4)),
                        ),
                        child: Center(child: Text(currentValue.toString(), style: const TextStyle(color: Colors.black))),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    IconButton(
                      onPressed: () => widget.onPressRight?.call(currentValue),
                      icon: ImageIcon(AssetImage(widget.iconPathRight)),
                    ),
                  ],
                ))
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Row(
            children: [
              Text(AppLocalizations.of(context)!.removed, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.bodyLarge),
              SizedBox(width: 10.w),
              IconButton(onPressed: widget.onPressRemove, icon: ImageIcon(AssetImage(widget.removeIconPath))),
            ],
          ),
        ),
      ],
    );
  }
}
