import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';

import '../../../utility/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PricingPlanCard extends StatefulWidget {
  final String planName;
  final String duration;
  final String price;
  final String priceSubtext;
  final bool isSelected;
  final String? buyPlanName;
  final List<String> features;
  final VoidCallback onTap;

  const PricingPlanCard({
    Key? key,
    required this.planName,
    required this.duration,
    required this.price,
    required this.priceSubtext,
    required this.isSelected,
    required this.onTap,
    required this.features,
    this.buyPlanName,
  }) : super(key: key);

  @override
  State<PricingPlanCard> createState() => _PricingPlanCardState();
}

class _PricingPlanCardState extends State<PricingPlanCard> {
  // Regular expression to detect URLs
  static final RegExp urlRegExp = RegExp(
    r'https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)',
    caseSensitive: false,
  );

  List<InlineSpan> _buildTextSpans(String text) {
    final List<InlineSpan> spans = [];
    final matches = urlRegExp.allMatches(text);

    int currentIndex = 0;

    for (final match in matches) {
      // Add text before the link
      if (match.start > currentIndex) {
        spans.add(
          TextSpan(
            text: text.substring(currentIndex, match.start),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: widget.isSelected
                  ? Colors.white.withOpacity(0.95)
                  : Colors.grey[700],
              height: 1.4,
            ),
          ),
        );
      }

      // Add the link with special styling and long press
      final linkText = match.group(0)!;
      spans.add(
        TextSpan(
          text: linkText,
          style: TextStyle(
            fontSize: 14,
            fontWeight: widget.isSelected?FontWeight.w700:FontWeight.w500,
            color: widget.isSelected?DColors.white:Colors.blue,
            decoration: TextDecoration.underline,
            height: 1.4,
          ),
          recognizer: LongPressGestureRecognizer()
            ..onLongPress = () {
              Clipboard.setData(ClipboardData(text: linkText));
              DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.linkCopied);
            },
        ),
      );

      currentIndex = match.end;
    }

    // Add remaining text after the last link
    if (currentIndex < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(currentIndex),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: widget.isSelected
                ? Colors.white.withOpacity(0.95)
                : Colors.grey[700],
            height: 1.4,
          ),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: widget.isSelected
            ? LinearGradient(
          colors: [DColors.primary, DColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : null,
        color: widget.isSelected ? null : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (widget.isSelected
              ? Colors.transparent
              : DColors.primary.withOpacity(0.2)),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.isSelected
                ? DColors.primary.withOpacity(0.3)
                : Colors.black.withOpacity(0.08),
            blurRadius: widget.isSelected ? 20 : 10,
            offset: Offset(0, widget.isSelected ? 8 : 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Plan Name with Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.planName,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: widget.isSelected ? Colors.white : DColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Duration
          Text(
            widget.duration,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: widget.isSelected
                  ? Colors.white.withOpacity(0.9)
                  : Colors.grey[600],
            ),
          ),

          const SizedBox(height: 24),

          // Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '\$',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: widget.isSelected ? Colors.white : DColors.primary,
                  ),
                ),
              ),
              Text(
                widget.price,
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                  color: widget.isSelected ? Colors.white : DColors.primary,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  widget.priceSubtext,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: widget.isSelected
                        ? Colors.white.withOpacity(0.85)
                        : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Features Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? Colors.white.withOpacity(0.15)
                  : DColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.featuresText,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: widget.isSelected
                        ? Colors.white.withOpacity(0.9)
                        : DColors.primary.withOpacity(0.8),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                ...widget.features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 18,
                        color: widget.isSelected
                            ? Colors.white
                            : DColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            children: _buildTextSpans(feature),
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action Button
          !widget.planName.contains('FreeTrial')
              ? InkWell(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: widget.isSelected ? Colors.white : DColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isSelected)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(
                        Icons.check_circle,
                        size: 20,
                        color: widget.isSelected
                            ? DColors.primary
                            : Colors.white,
                      ),
                    ),
                  Text(
                    widget.isSelected
                        ? t.activePlanText
                        : t.upgradePlanText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: widget.isSelected
                          ? DColors.primary
                          : Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }
}