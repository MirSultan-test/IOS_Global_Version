import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter/material.dart';

const String rightTimeText = 'Success!';

//imagePath

const String rightTimeImagePath = 'assets/image/popup.png';

const Color txtColor = Colors.black87;
const Color headerColor = Colors.redAccent;

final txtHeadlineStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
  color: DColors.grey,
);

const txtHeadline2Style = TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87);

const txtHeadline3Style = TextStyle(
  fontSize: 18,
  letterSpacing: 0.2,
  //fontWeight: FontWeight.bold,
  color: Colors.white,
);

const txtThinStyle = TextStyle(
  fontSize: 14,
  letterSpacing: 0.2,
  overflow: TextOverflow.visible,
  color: Colors.white,
);
final txtBigStyle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.bold,
  color: Colors.black87,
);

final txtOrderSlipStyle = TextStyle(
  fontSize: 16,
  letterSpacing: 0.2,
  overflow: TextOverflow.ellipsis,
  //fontWeight: FontWeight.bold,
  color: Colors.grey.shade700,
);

final txtProductHeadlineStyle = TextStyle(
  color: Colors.black87,
  fontSize: 14,
);

final txtProductFocusStyle = TextStyle(
  color: Colors.black87,
  fontWeight: FontWeight.w700,
  fontSize: 20,
);

const txtProfileHeaderStyle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w400,
);

TextStyle txtRightStyle = const TextStyle(
  fontSize: 16,
  color: Colors.black54,
);

final alertHeadStyle = TextStyle(
  overflow: TextOverflow.clip,
  letterSpacing: 0,
  fontWeight: FontWeight.w500,
  fontSize: 18,
  color: DColors.primary,
);

final popUpHeader = TextStyle(
    fontSize: 24,
    //letterSpacing: 1.2,
    fontWeight: FontWeight.bold,
    color: Colors.orange);

const txtDateStyle = TextStyle(
  fontSize: 18,
  letterSpacing: 0.4,
  //fontWeight: FontWeight.bold,
  color: Colors.black54,
);

final txtLeaveTypeStyle = TextStyle(
  fontSize: 16,
  letterSpacing: 0.1,
  fontWeight: FontWeight.w600,
  color: DColors.primary,
);
const txtLeaveStyle = TextStyle(
  fontSize: 16,

  fontWeight: FontWeight.w500,
  //color: HexColor('154F9B'),
);

const txtNoticeStyle = TextStyle(fontSize: 18, color: Colors.black87, overflow: TextOverflow.ellipsis);

const txtTableStyle = TextStyle(
  overflow: TextOverflow.clip,
  letterSpacing: 0,
  fontSize: 14,
  color: Colors.grey,
);

const txtTableResultStyle = TextStyle(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.bold);

const txtHeadline4Style = TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black87);

Text cacheText() => const Text(
      '''To clear the cache on your device, follow these steps:
Open your browser settings. The location of the settings may vary depending on the browser you are using, but you can typically access them by clicking the three dots or lines in the top right corner of the browser window.
Look for an option that says "Clear browsing data" or something similar. Click on this option to proceed.
Select the data you want to clear. You may be given options to clear your browsing history, cookies, and cached images and files. Make sure the "Cached images and files" option is selected.
Choose a time range. You can clear the cache for the past hour, day, week, or month, or you can clear all cached data.
Click "Clear data" or "Clear browsing data" to confirm the action. This will clear the cache data from your browser.''',
      textAlign: TextAlign.justify,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w300,
      ),
    );

Text helpText() => const Text(
      '''To clear the cache on your device, follow these steps:
Open your browser settings. The location of the settings may vary depending on the browser you are using, but you can typically access them by clicking the three dots or lines in the top right corner of the browser window.
Look for an option that says "Clear browsing data" or something similar. Click on this option to proceed.
Select the data you want to clear. You may be given options to clear your browsing history, cookies, and cached images and files. Make sure the "Cached images and files" option is selected.
Choose a time range. You can clear the cache for the past hour, day, week, or month, or you can clear all cached data.
Click "Clear data" or "Clear browsing data" to confirm the action. This will clear the cache data from your browser.To clear the cache on your device, follow these steps:
Open your browser settings. The location of the settings may vary depending on the browser you are using, but you can typically access them by clicking the three dots or lines in the top right corner of the browser window.
Look for an option that says "Clear browsing data" or something similar. Click on this option to proceed.
Select the data you want to clear. You may be given options to clear your browsing history, cookies, and cached images and files. Make sure the "Cached images and files" option is selected.
Choose a time range. You can clear the cache for the past hour, day, week, or month, or you can clear all cached data.
Click "Clear data" or "Clear browsing data" to confirm the action. This will clear the cache data from your browser.''',
      textAlign: TextAlign.justify,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w300,
      ),
    );
