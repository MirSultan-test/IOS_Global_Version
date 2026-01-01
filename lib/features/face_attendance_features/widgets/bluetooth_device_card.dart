import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../utility/constants/colors.dart';
import '../../../utility/constants/icon_string.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class bluetoothDeviceCard extends StatelessWidget {
  final String name;
  final String mac;
  final bool isConnected;
  final VoidCallback onTap;

  const bluetoothDeviceCard({
    super.key,
    required this.name,
    required this.mac,
    required this.isConnected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SvgPicture.asset(DIcons.telephone,height:40.h),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style:  TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.sp,
                    color: DColors.fBlack

                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${AppLocalizations.of(context)?.macAddress}: $mac',
                  style:  TextStyle(
                    fontSize: 10.sp,
                    color: DColors.fBlack,
                    fontWeight: FontWeight.normal
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor:
              DColors.primary.withOpacity(0.05),
              foregroundColor:
              DColors.primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              isConnected ? '${AppLocalizations.of(context)?.disconnect}' : '${AppLocalizations.of(context)?.connect}',
              style:  TextStyle(fontSize:12.sp,fontWeight: FontWeight.w600,color:DColors.primary,),
            ),
          )
        ],
      ),
    );
  }
}