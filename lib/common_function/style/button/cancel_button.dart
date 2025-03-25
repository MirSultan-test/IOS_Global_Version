import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CancelButton extends StatelessWidget {
  final double width;
  final double height;
  final String? tittle;
  final VoidCallback? onPressed;

  const CancelButton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.tittle,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        style: ButtonStyle(
            backgroundColor:
                MaterialStateProperty.all<Color>(primaryBlue.withAlpha(50))),
        onPressed: onPressed ?? () => Navigator.pop(context),
        child: Text(tittle ?? AppLocalizations.of(context)!.cancel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .labelLarge!
                .copyWith(color: primaryBlue)),
      ),
    );
  }
}
