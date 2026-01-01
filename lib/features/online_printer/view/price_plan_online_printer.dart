/*
import 'dart:convert';
import 'package:com.grozziie.printer/features/online_printer/view/payment_model_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_service_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_info_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_webview.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/authentication/security/views/security_and_password.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../face_attendance_features/widgets/upgraded_option_card.dart';

class SupportedCountry {
  final String code;
  final String name;
  final String flag;
  final String currency;

  const SupportedCountry({
    required this.code,
    required this.name,
    required this.flag,
    this.currency = 'USD',
  });

  static const List<SupportedCountry> all = [
    SupportedCountry(code: 'MY', name: 'Malaysia', flag: '🇲🇾', currency: 'MYR'),
    SupportedCountry(code: 'SG', name: 'Singapore', flag: '🇸🇬', currency: 'SGD'),
    SupportedCountry(code: 'TH', name: 'Thailand', flag: '🇹🇭', currency: 'THB'),
    SupportedCountry(code: 'PH', name: 'Philippines', flag: '🇵🇭', currency: 'PHP'),
    SupportedCountry(code: 'ID', name: 'Indonesia', flag: '🇮🇩', currency: 'IDR'),
    SupportedCountry(code: 'VN', name: 'Vietnam', flag: '🇻🇳', currency: 'VND'),
    SupportedCountry(code: 'CN', name: 'China', flag: '🇨🇳', currency: 'CNY'),
    SupportedCountry(code: 'JP', name: 'Japan', flag: '🇯🇵', currency: 'JPY'),
    SupportedCountry(code: 'BR', name: 'Brazil', flag: '🇧🇷', currency: 'BRL'),
  ];

  static SupportedCountry? findByCode(String code) {
    try {
      return all.firstWhere((c) => c.code.toUpperCase() == code.toUpperCase());
    } catch (e) {
      return null;
    }
  }
}

class PricingPlansOnlineScreen extends StatefulWidget {
  final List<PaymentModelOnline> options; // Can be empty list
  final String platform;
  final String? shopName;
  final String? country; // Initial country (optional)
  final VoidCallback? onPaymentSuccess;

  const PricingPlansOnlineScreen({
    Key? key,
    this.options = const [],
    this.platform = 'lazada',
    this.shopName,
    this.country,
    this.onPaymentSuccess,
  }) : super(key: key);

  @override
  State<PricingPlansOnlineScreen> createState() => _PricingPlansOnlineScreenState();
}

class _PricingPlansOnlineScreenState extends State<PricingPlansOnlineScreen> {
  int selectedPlanIndex = -1;
  bool isLoading = false;
  bool isFetchingPlans = false;
  PaymentRecordOnline? currentPaymentRecord;

  // Country selection
  SupportedCountry? selectedCountry;
  List<PaymentModelOnline> pricingPlans = [];

  @override
  void initState() {
    super.initState();
    _initializeCountryAndPlans();
  }

  /// Initialize with saved country or show selection
  Future<void> _initializeCountryAndPlans() async {
    setState(() => isLoading = true);

    try {
      // Try to get country from widget parameter
      String? savedCountryCode = widget.country;

      if (savedCountryCode != null && savedCountryCode.isNotEmpty) {
        final country = SupportedCountry.findByCode(savedCountryCode);
        if (country != null) {
          selectedCountry = country;
          await _fetchPlansForCountry(country.code);
        }
      }

      // Also check current payment
      await _checkCurrentPayment();
    } catch (e) {
      debugPrint('Error initializing: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Fetch pricing plans for selected country
  Future<void> _fetchPlansForCountry(String countryCode) async {
    setState(() => isFetchingPlans = true);

    try {
      final plans = await PaymentServiceOnline.instance.fetchPricingPlans(
        countryCode: countryCode,
        platform: widget.platform,
      );

      setState(() {
        pricingPlans = plans;
      });

      debugPrint('Fetched ${plans.length} plans for $countryCode/${widget.platform}');
    } catch (e) {
      debugPrint('Error fetching plans: $e');
      DSnackBar.errorSnackBar(title: 'Failed to load pricing plans');
    } finally {
      setState(() => isFetchingPlans = false);
    }
  }

  Future<void> _checkCurrentPayment() async {
    try {
      final email = _getCurrentUserEmail();
      final result = await PaymentServiceOnline.instance.checkPaymentValidity(
        email: email,
        platform: widget.platform,
        shopName: widget.shopName,
      );

      if (result.isValid && result.record != null) {
        setState(() {
          currentPaymentRecord = result.record;
        });
      }
    } catch (e) {
      debugPrint('Error checking current payment: $e');
    }
  }

  String _getCurrentUserEmail() {
    return LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty
        ? LocalData.alternateEmail
        : LocalData.userEmail;
  }

  Future<void> _refreshProfileDetails() async {
    // Implement profile refresh if needed
  }

  /// Show country selection bottom sheet
  Future<void> _showCountrySelector() async {
    final selected = await showModalBottomSheet<SupportedCountry>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CountrySelectionSheet(
        currentCountry: selectedCountry,
      ),
    );

    if (selected != null && selected.code != selectedCountry?.code) {
      setState(() {
        selectedCountry = selected;
        pricingPlans = []; // Clear old plans
        selectedPlanIndex = -1;
      });
      await _fetchPlansForCountry(selected.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.chooseYourPlan,
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Country Selector Card
                  _buildCountrySelectorCard(),
                  const SizedBox(height: 20),

                  // Show current subscription if exists
                  if (currentPaymentRecord != null) ...[
                    _buildCurrentSubscriptionCard(),
                    const SizedBox(height: 24),
                    Text(
                      'Upgrade or Renew',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Loading plans indicator
                  if (isFetchingPlans)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Loading pricing plans...'),
                          ],
                        ),
                      ),
                    )
                  // No country selected message
                  else if (selectedCountry == null)
                    _buildSelectCountryPrompt()
                  // No plans available
                  else if (pricingPlans.isEmpty)
                    _buildNoPlansMessage()
                  // Plan cards (filter out FreeTrial)
                  else
                    ...pricingPlans
                        .where((plan) =>
                            !plan.packageName.toLowerCase().contains('freetrial') &&
                            !plan.packageName.toLowerCase().contains('free trial'))
                        .toList()
                        .asMap()
                        .entries
                        .map((entry) {
                      final index = entry.key;
                      final plan = entry.value;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: PricingPlanCard(
                          buyPlanName: plan.packageName,
                          planName: plan.packageName,
                          duration:
                              "${plan.duration} ${AppLocalizations.of(context)!.months} ${AppLocalizations.of(context)!.plan}",
                          price: plan.amount.toString(),
                          priceSubtext: "/${plan.duration} ${AppLocalizations.of(context)!.months}",
                          isSelected: selectedPlanIndex == index,
                          features: plan.facilities,
                          onTap: () => _onPlanTapped(index, plan),
                        ),
                      );
                    }).toList(),
                ],
              ),
            ),
    );
  }

  /// Country selector card widget
  Widget _buildCountrySelectorCard() {
    return InkWell(
      onTap: _showCountrySelector,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                selectedCountry?.flag ?? '🌍',
                style: const TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Your Country',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selectedCountry?.name ?? 'Tap to select',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.blue.shade700,
            ),
          ],
        ),
      ),
    );
  }

  /// Prompt to select country
  Widget _buildSelectCountryPrompt() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.public,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Please Select Your Country',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select your country above to view available pricing plans',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showCountrySelector,
            icon: const Icon(Icons.flag),
            label: const Text('Select Country'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// No plans available message
  Widget _buildNoPlansMessage() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.info_outline,
            size: 64,
            color: Colors.orange.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No Plans Available',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No pricing plans are currently available for ${selectedCountry?.name ?? 'your country'}. Please try another country or contact support.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _showCountrySelector,
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Change Country'),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSubscriptionCard() {
    final record = currentPaymentRecord!;
    final remainingDays = record.remainingDays;
    final isExpiringSoon = remainingDays <= 7;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpiringSoon ? Colors.orange.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpiringSoon ? Colors.orange : Colors.green,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isExpiringSoon ? Icons.warning_amber : Icons.check_circle,
                color: isExpiringSoon ? Colors.orange : Colors.green,
              ),
              const SizedBox(width: 8),
              Text(
                'Current Subscription',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Platform', record.shopPlatform.toUpperCase()),
          _buildInfoRow('Shop', record.shopName),
          _buildInfoRow('Expires', _formatDate(record.paymentExpireTime)),
          _buildInfoRow(
            'Remaining',
            '$remainingDays ${AppLocalizations.of(context)!.days}',
            valueColor: isExpiringSoon ? Colors.orange : Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: Colors.black54),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  Future<void> _onPlanTapped(int index, PaymentModelOnline plan) async {
    debugPrint('Plan tapped: ${plan.packageName}');

    // Ensure country is selected
    if (selectedCountry == null) {
      DSnackBar.informationSnackBar(title: 'Please select your country first');
      await _showCountrySelector();
      return;
    }

    // Check email verification first
    if (!LocalData.emailVerified) {
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.pleaseVerifyYourEmailFirst,
      );
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => SecurityAndPassword()),
      );
      await _refreshProfileDetails();
      return;
    }

    setState(() {
      selectedPlanIndex = index;
    });

    try {
      final email = _getCurrentUserEmail();
      final shopName = widget.shopName ?? _getDefaultShopName();
      final countryCode = selectedCountry!.code;

      // Encode email for URL (base64)
      final encodedEmail = _encodeEmail(email);

      // Format duration for URL (e.g., "3" -> "03 Months")
      final durationForUrl = _formatDurationForUrl(plan.duration);

      debugPrint('========== PAYMENT DEBUG ==========');
      debugPrint('Email: $email');
      debugPrint('Encoded Email: $encodedEmail');
      debugPrint('Duration: $durationForUrl');
      debugPrint('Amount: ${plan.amount}');
      debugPrint('Package ID: ${plan.id}');
      debugPrint('Country: $countryCode');
      debugPrint('Platform: ${widget.platform}');
      debugPrint('Shop Name: $shopName');
      debugPrint('===================================');

      // Navigate to Payment WebView
      final result = await Navigator.push<PaymentWebViewResult>(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentWebView(
            duration: durationForUrl,
            amount: plan.amount.toString(),
            packageId: plan.id.toString(),
            encodedEmail: encodedEmail,
            country: countryCode.toLowerCase(),
            platform: widget.platform.toLowerCase(),
            shopName: shopName,
          ),
        ),
      );

      debugPrint('Payment WebView Result: $result');

      // Handle result from WebView
      if (result != null && result.success) {
        debugPrint('Payment successful from WebView!');

        // Show loading while saving to server
        if (mounted) {
          CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.loading);
        }

        // Add payment record to server
        final serverSuccess = await PaymentServiceOnline.instance.addPaymentRecord(
          email: email,
          shopPlatform: widget.platform,
          shopName: shopName,
          selectedPlan: plan,
        );

        if (mounted) {
          Navigator.pop(context);
        }

        if (serverSuccess) {
          debugPrint('Server record saved successfully');
          if (mounted) {
            DSnackBar.informationSnackBar(
              title: AppLocalizations.of(context)!.paymentSuccessful ?? 'Payment Successful',
            );
          }

          // Callback for payment success
          widget.onPaymentSuccess?.call();

          // Return to previous screen
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context, true);
          }
        } else {
          debugPrint('Warning: Payment successful but server record failed to save');
          // Payment was successful but server save failed - still show success
          if (mounted) {
            DSnackBar.informationSnackBar(
              title: AppLocalizations.of(context)!.paymentSuccessful ?? 'Payment Successful',
            );
            widget.onPaymentSuccess?.call();
            if (Navigator.canPop(context)) {
              Navigator.pop(context, true);
            }
          }
        }
      } else if (result != null && !result.success) {
        // Payment cancelled or failed
        debugPrint('Payment failed or cancelled: ${result.errorMessage}');
        if (mounted) {
          DSnackBar.errorSnackBar(
            title:
                result.errorMessage ?? AppLocalizations.of(context)!.paymentError ?? 'Payment was cancelled',
          );
        }
      } else {
        // User closed WebView without completing payment (result is null)
        debugPrint('Payment WebView closed without result');
      }
    } catch (e) {
      debugPrint('Error during payment: $e');
      if (mounted) {
        DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.paymentError ?? 'An error occurred',
        );
      }
    }
  }

  /// Format duration for URL (e.g., "3" -> "03 Months", "12" -> "12 Months")
  /// Format duration for URL (e.g., "3" -> "3month", "12" -> "12month")
  String _formatDurationForUrl(String duration) {
    final months = int.tryParse(duration) ?? 1;
    return '${months}month';
  }

  String _getDefaultShopName() {
    switch (widget.platform.toLowerCase()) {
      case 'tiktok':
        return LocalData.tiktokOpenId ?? '';
      case 'shopee':
        return LocalData.shopeeShopId ?? '';
      case 'lazada':
        return LocalData.lazadaAccountId ?? '';
      default:
        return '';
    }
  }

  /// Encode email for URL parameter
  /// First URL-encode the email, then base64 encode it
  String _encodeEmail(String email) {
    // Step 1: URL encode the email (handles @ and other special chars)
    final urlEncoded = Uri.encodeComponent(email);
    // Step 2: Base64 encode the result
    final base64Encoded = base64Encode(utf8.encode(urlEncoded));
    return base64Encoded;
  }
}

/// Country selection bottom sheet
class _CountrySelectionSheet extends StatefulWidget {
  final SupportedCountry? currentCountry;

  const _CountrySelectionSheet({this.currentCountry});

  @override
  State<_CountrySelectionSheet> createState() => _CountrySelectionSheetState();
}

class _CountrySelectionSheetState extends State<_CountrySelectionSheet> {
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<SupportedCountry> get filteredCountries {
    if (searchQuery.isEmpty) return SupportedCountry.all;
    final query = searchQuery.toLowerCase();
    return SupportedCountry.all.where((c) {
      return c.name.toLowerCase().contains(query) || c.code.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Select Your Country',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search country...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => searchQuery = '');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: (value) => setState(() => searchQuery = value),
              ),
            ),

            const SizedBox(height: 8),

            // Country list
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = filteredCountries[index];
                  final isSelected = widget.currentCountry?.code == country.code;

                  return ListTile(
                    leading: Text(
                      country.flag,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(
                      country.name,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(country.code),
                    trailing: isSelected ? Icon(Icons.check_circle, color: Colors.green.shade600) : null,
                    onTap: () => Navigator.pop(context, country),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    tileColor: isSelected ? Colors.blue.shade50 : null,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
*/

import 'dart:convert';
import 'package:com.grozziie.printer/features/online_printer/view/payment_model_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_service_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_info_online.dart';
import 'package:com.grozziie.printer/features/online_printer/view/payment_webview.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/authentication/security/views/security_and_password.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../utility/local_storage/local_data.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../utility/constants/colors.dart';
import '../../face_attendance_features/widgets/upgraded_option_card.dart';
import 'online_printer_home.dart';

class PricingPlansOnlineScreen extends StatefulWidget {
  final String platform;
  final String shopName;
  final String? shopDisplayName;
  final VoidCallback? onPaymentSuccess;

  const PricingPlansOnlineScreen({
    Key? key,
    required this.platform,
    required this.shopName,
    this.shopDisplayName,
    this.onPaymentSuccess,
  }) : super(key: key);

  @override
  State<PricingPlansOnlineScreen> createState() => _PricingPlansOnlineScreenState();
}

class _PricingPlansOnlineScreenState extends State<PricingPlansOnlineScreen> {
  static const String kCountryCode = 'MY';

  int selectedPlanIndex = -1;
  bool isLoading = false;
  PaymentRecordOnline? currentPaymentRecord;
  List<PaymentModelOnline> pricingPlans = [];

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() => isLoading = true);

    try {
      await _fetchPlans();
      await _checkCurrentPayment();
    } catch (e) {
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchPlans() async {
    try {
      final plans = await PaymentServiceOnline.instance.fetchPricingPlans(
        countryCode: kCountryCode,
        platform: widget.platform,
      );

      setState(() {
        pricingPlans = plans;
      });
    } catch (e) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.transferFailedStep);
    }
  }

  Future<void> _checkCurrentPayment() async {
    try {
      final email = _getCurrentUserEmail();
      final result = await PaymentServiceOnline.instance.checkPaymentValidity(
        email: email,
        platform: widget.platform,
        shopName: widget.shopName,
      );

      if (result.isValid && result.record != null) {
        setState(() {
          currentPaymentRecord = result.record;
        });
      }
    } catch (e) {}
  }

  String _getCurrentUserEmail() {
    return LocalData.emailVerified && LocalData.alternateEmail.isNotEmpty
        ? LocalData.alternateEmail
        : LocalData.userEmail;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.chooseYourPlan,
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Show current subscription if exists
                  if (currentPaymentRecord != null) ...[
                    _buildCurrentSubscriptionCard(),
                    const SizedBox(height: 24),
                    Text(
                      AppLocalizations.of(context)!.upgradeOrRenew,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // No plans available
                  if (pricingPlans.isEmpty)
                    _buildNoPlansMessage()
                  // Plan cards (filter out FreeTrial)
                  else
                    ...pricingPlans
                        .where((plan) =>
                            !plan.packageName.toLowerCase().contains('freetrial') &&
                            !plan.packageName.toLowerCase().contains('free trial'))
                        .toList()
                        .asMap()
                        .entries
                        .map((entry) {
                      final index = entry.key;
                      final plan = entry.value;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: PricingPlanCard(
                          buyPlanName: plan.packageName,
                          planName: plan.packageName,
                          duration:
                              "${plan.duration} ${AppLocalizations.of(context)!.months} ${AppLocalizations.of(context)!.plan}",
                          price: plan.amount.toString(),
                          priceSubtext: "/${plan.duration} ${AppLocalizations.of(context)!.months}",
                          isSelected: selectedPlanIndex == index,
                          features: plan.facilities,
                          onTap: () => _onPlanTapped(index, plan),
                        ),
                      );
                    }).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildNoPlansMessage() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.info_outline,
            size: 64,
            color: Colors.orange.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noPlansAvailable,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.noPricingPlansAvailable,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSubscriptionCard() {
    final record = currentPaymentRecord!;
    final remainingDays = record.remainingDays;
    final isExpiringSoon = remainingDays <= 7;

    // FIX: Use selectedOption for TikTok display name
    final displayShopName = widget.shopDisplayName ?? record.shopName;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpiringSoon ? Colors.orange.shade50 : DColors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpiringSoon ? Colors.orange : DColors.primary,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isExpiringSoon ? Icons.warning_amber : Icons.check_circle,
                color: isExpiringSoon ? Colors.orange : DColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.currentSubscription,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow(AppLocalizations.of(context)!.platform, record.shopPlatform.toUpperCase()),
          _buildInfoRow(AppLocalizations.of(context)!.shop, displayShopName),
          _buildInfoRow(AppLocalizations.of(context)!.expireIn, _formatDate(record.paymentExpireTime)),
          _buildInfoRow(
            AppLocalizations.of(context)!.remaining,
            '$remainingDays ${AppLocalizations.of(context)!.days}',
            valueColor: isExpiringSoon ? Colors.orange : DColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: Colors.black54),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  Future<void> _onPlanTapped(int index, PaymentModelOnline plan) async {
    if (!LocalData.emailVerified) {
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.pleaseVerifyYourEmailFirst,
      );
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => SecurityAndPassword()),
      );
      return;
    }

    setState(() {
      selectedPlanIndex = index;
    });

    try {
      final email = _getCurrentUserEmail();
      final shopName = widget.shopName;
      final encodedEmail = _encodeEmail(email);
      final durationForUrl = '${int.tryParse(plan.duration) ?? 1}${AppLocalizations.of(context)!.months}';

      debugPrint('========== PAYMENT DEBUG ==========');
      debugPrint('Email: $email');
      debugPrint('Platform: ${widget.platform}');
      debugPrint('Shop Name: $shopName');
      debugPrint('===================================');

      final result = await Navigator.push<PaymentWebViewResult>(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentWebView(
            duration: durationForUrl,
            amount: plan.amount.toString(),
            packageId: plan.id.toString(),
            encodedEmail: encodedEmail,
            country: kCountryCode.toLowerCase(),
            platform: widget.platform.toLowerCase(),
            shopName: shopName,
          ),
        ),
      );

      if (result != null && result.success) {
        if (mounted) {
          CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.loading);
        }

        await PaymentServiceOnline.instance.addPaymentRecord(
          email: email,
          shopPlatform: widget.platform,
          shopName: shopName,
          selectedPlan: plan,
        );

        if (mounted) Navigator.pop(context);

        if (mounted) {
          DSnackBar.informationSnackBar(
            title: AppLocalizations.of(context)!.paymentSuccessful,
          );
          widget.onPaymentSuccess?.call();
          if (Navigator.canPop(context)) {
            Navigator.pop(context, true);
          }
        }
      } else if (result != null && !result.success) {
        if (mounted) {
          DSnackBar.errorSnackBar(
            title: result.errorMessage ?? AppLocalizations.of(context)!.paymentWasCancelled,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.paymentError,
        );
      }
    }
  }

  String _getDefaultShopName() {
    switch (widget.platform.toLowerCase()) {
      case 'tiktok':
        return LocalData.tiktokOpenId;
      case 'shopee':
        return LocalData.shopeeShopId;
      case 'lazada':
        return LocalData.lazadaAccountId;
      default:
        return '';
    }
  }

  String _encodeEmail(String email) {
    final urlEncoded = Uri.encodeComponent(email);
    final base64Encoded = base64Encode(utf8.encode(urlEncoded));
    return base64Encoded;
  }
}
