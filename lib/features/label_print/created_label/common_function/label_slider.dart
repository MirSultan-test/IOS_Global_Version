import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';

class LabelSlider extends StatefulWidget {
  final String titleText;
  final double minValue;
  final double maxValue;
  final double initialValue;
  final void Function(double) onChanged;
  final void Function(double)? onChangeEnd;
  final String conditionFlag;

  const LabelSlider({
    super.key,
    required this.titleText,
    this.minValue = 10.0,
    this.maxValue = 100.0,
    required this.initialValue,
    required this.onChanged,
    this.onChangeEnd,
    this.conditionFlag = '',
  });

  @override
  State<LabelSlider> createState() => _LabelSliderState();
}

class _LabelSliderState extends State<LabelSlider> {
  void _showInputDialog() {
    if (widget.conditionFlag == "table") {
      if (!context.tableProvider.checkSelectCell()) return;
    }

    final controller = TextEditingController(text: widget.initialValue.toStringAsFixed(1));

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
                    final parsed = double.tryParse(controller.text);
                    if (parsed != null) {
                      widget.onChanged(parsed.clamp(widget.minValue, widget.maxValue));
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
    final clampedValue = widget.initialValue.clamp(widget.minValue, widget.maxValue);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(widget.titleText, style: Theme.of(context).textTheme.bodyLarge),
        Flexible(
          child: Slider(
            min: widget.minValue,
            max: widget.maxValue,
            value: clampedValue,
            activeColor: DColors.primary,
            inactiveColor: Colors.grey.shade200,
            onChanged: widget.onChanged,
            onChangeEnd: widget.onChangeEnd,
          ),
        ),
        GestureDetector(
          onTap: _showInputDialog,
          child: Container(
            width: 60,
            height: 30,
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey),
                borderRadius: const BorderRadius.all(Radius.circular(4))),
            child: Center(
              child: Text(widget.initialValue.toStringAsFixed(1), style: const TextStyle(color: Colors.black)),
            ),
          ),
        ),
      ],
    );
  }
}
