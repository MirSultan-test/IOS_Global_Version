import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utility/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
class PopupConfirmation extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;
  final bool enabled;

  const PopupConfirmation({
    Key? key,
    required this.value,
    required this.onChanged,
    this.label,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? () => onChanged(!value) : null, // toggle value on tap
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label ?? "${AppLocalizations.of(context)?.faceConfirmation}",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeColor: DColors.white,
            activeTrackColor: DColors.primary,
            inactiveThumbColor: DColors.primary,
            inactiveTrackColor: DColors.white,
            thumbIcon: WidgetStateProperty.resolveWith<Icon?>(
                  (states) {
                if (states.contains(WidgetState.selected)) {
                  return Icon(Icons.check, color: DColors.primary);
                } else {
                  return Icon(Icons.close, color: Colors.white);
                }
              },
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
