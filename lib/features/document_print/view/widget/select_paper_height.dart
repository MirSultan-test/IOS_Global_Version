import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SelectedPaperHeight<T> extends StatelessWidget {
  const SelectedPaperHeight({
    super.key,
    required this.context,
    required this.provider,
    required this.showPickerDialog,
    required this.selectedPaperHeight,
  });

  final BuildContext context;
  final T provider;
  final Function(BuildContext) showPickerDialog;
  final String selectedPaperHeight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showPickerDialog(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image(
                width: 24.w,
                height: 24.h,
                image: const AssetImage('assets/icons/pdf_f/paper_size.png'),
              ),
              SizedBox(width: 12.w),
              Text(
                AppLocalizations.of(context)!.selectedPaper,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          Row(
            children: [
              Text(
                selectedPaperHeight,
                style: const TextStyle(color: Colors.black54),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: Colors.black54,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
