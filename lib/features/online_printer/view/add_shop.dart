import 'package:badges/badges.dart' as badges;
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../route/route_name.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../helper/func.dart';
import '../provider/shop_provider.dart';
import 'auth_webview.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AddShop extends StatefulWidget {
  const AddShop({super.key});

  @override
  State<AddShop> createState() => _AddShopState();
}

class _AddShopState extends State<AddShop> {
  bool isLoading = false;
  String? selectedCountry;
  List<dynamic> matchedShops = [];
  final ValueNotifier<String?> _selectedTikTokCountry = ValueNotifier<String?>(null);

  bool _hasPrinter = false;

  final Map<String, String> tiktokRegionMap = {
    'Malaysia 🇲🇾': 'MY',
    'Singapore 🇸🇬': 'SG',
    'Thailand 🇹🇭': 'TH',
    'Vietnam 🇻🇳': 'VN',
    'Philippines 🇵🇭': 'PH',
    'Indonesia 🇮🇩': 'ID',
  };

  @override
  void initState() {
    _checkPrinterStatus();
    super.initState();
  }

  Future<void> _checkPrinterStatus() async {
    final device = await LocalData.getLocalData<String>('thermalDevice');
    if (mounted) {
      setState(() {
        _hasPrinter = device != null;
      });
    }
  }

  Future<void> handleShopeeAuthRedirect() async {
    final authUrl =
        'https://grozziie.zjweiting.com:3091/shopee-open-shop/auth/url-generate/by-state?state=${LocalData.userEmail}';

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AuthWebView(
          url: authUrl,
          platform: "shopee",
        ),
      ),
    );

    if (result != null && result['shop_id'] != null) {
      final shopId = result['shop_id'].toString();
      final code = result['code'].toString();
      await context.read<ShopProvider>().addShopeeShop(shopId, code);
    } else {
      DSnackBar.errorSnackBar(title: 'Shopee ${AppLocalizations.of(context)!.authorizationFailedOrCanceled}');
    }
  }

  Future<void> handleLazadaAuthRedirect() async {
    final authUrl =
        'https://auth.lazada.com/oauth/authorize?response_type=code&force_auth=true&redirect_uri=https://grozziie.zjweiting.com:3091/lazada-open-shop/dynamic&client_id=134155&state=${LocalData.userEmail}';

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AuthWebView(
          url: authUrl,
          platform: "lazada",
        ),
      ),
    );

    if (result != null && result['state'] != null && result['account'] != null) {
      final userEmail = result['state'];
      final accountId = result['account'];
      await context.read<ShopProvider>().addLazadaShop(userEmail, accountId);
    } else {
      DSnackBar.errorSnackBar(title: 'Lazada ${AppLocalizations.of(context)!.authorizationFailedOrCanceled}');
    }
  }

  Future<void> handleTikTokAuthRedirect(String country) async {
    final authUrl = 'https://services.tiktokshop.com/open/authorize?service_id=7525737223036126981&state=${LocalData.userEmail}';
    // final authUrl =
    //     'https://partner.tiktokshop.com/v2_sandbox/config?activeTab=manage_account&region=$country';
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AuthWebView(
          url: authUrl,
          platform: 'tiktok',
        ),
      ),
    );

    if (result != null && result['open_id'] != null) {
      final openId = result['open_id'];
      final email = result['state'] ?? LocalData.userEmail ?? '';

      //DSnackBar.successSnackBar(title: '✅ TikTok Authorized: ${result['open_id']} | State: ${result['state']}');
      await context.read<ShopProvider>().addTikTokShop(email, openId);
    } else {
      DSnackBar.errorSnackBar(title: 'Tiktok ${AppLocalizations.of(context)!.authorizationFailedOrCanceled}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () async {
            await Navigator.pushNamed(context, RouteNames.mainScreen);
          },
        ),
        title: Text(AppLocalizations.of(context)!.addShop,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 20.sp, color: Colors.black87)),
        actions: [
          badges.Badge(
            position: badges.BadgePosition.topEnd(top: 6, end: 6),
            showBadge: !_hasPrinter,
            badgeStyle: const badges.BadgeStyle(
              badgeColor: Colors.transparent,
              padding: EdgeInsets.zero,
            ),
            badgeContent: const Icon(Icons.info, color: Colors.red, size: 18),
            child: IconButton(
              icon: const Icon(Icons.print, color: Colors.black),
              onPressed: () async {
                connectPrinter(
                  context: context,
                  deviceKey: 'thermalDevice',
                  deviceNameKey: 'thermalDeviceName',
                  printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                  type: 'THERMAL',
                  dashboardRoute: RouteNames.mainScreen,
                  onConnected: () {
                    setState(() {
                      _hasPrinter = true;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 80),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    AppLocalizations.of(context)!.connectYourOnlineStore,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: DColors.primary,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildAuthButton(
                    icon: Image.asset('assets/home/shopeeIcon.png', width: 24, height: 24),
                    label: "${AppLocalizations.of(context)!.authorize} Shopee",
                    color: const Color(0xFFFFEBE5),
                    onPressed: handleShopeeAuthRedirect,
                  ),
                  const SizedBox(height: 18),
                  _buildAuthButton(
                    icon: Image.asset('assets/home/lazadaIcon.png', width: 24, height: 24),
                    label: "${AppLocalizations.of(context)!.authorize} Lazada",
                    color: const Color(0xFFFFF4EB),
                    onPressed: handleLazadaAuthRedirect,
                  ),
                  const SizedBox(height: 18),
                  _buildAuthButton(
                    icon: Image.asset('assets/home/titokIcon.png', width: 24, height: 24),
                    label: "${AppLocalizations.of(context)!.authorize} TikTok",
                    color: const Color(0xFFF2F2F2),
                    onPressed: () async {
                      await _showTikTokCountryDialog(context);
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ),
      ),
    );
  }

  Future<void> _showTikTokCountryDialog(BuildContext context) async {
    final List<String> countries = [
      'Malaysia 🇲🇾',
      /* 'Singapore 🇸🇬',
      'Thailand 🇹🇭',
      'Vietnam 🇻🇳',
      'Philippines 🇵🇭',
      'Indonesia 🇮🇩',*/
    ];

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ValueListenableBuilder<String?>(
              valueListenable: _selectedTikTokCountry,
              builder: (context, selectedCountry, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.selectYourTiktokCountry,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// ✅ Updated DropdownButton2 (new API)
                    DropdownButtonHideUnderline(
                      child: DropdownButton2<String>(
                        isExpanded: true,
                        hint: Text(
                          AppLocalizations.of(context)!.chooseACountry,
                          style: TextStyle(fontSize: 15, color: Colors.black54),
                        ),
                        valueListenable: _selectedTikTokCountry,
                        items: countries
                            .map((country) => DropdownItem<String>(
                                  value: country,
                                  child: Text(
                                    country,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          _selectedTikTokCountry.value = value;
                        },
                        buttonStyleData: ButtonStyleData(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F7F7),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE0E0E0)),
                          ),
                        ),
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 250,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.white,
                          ),
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(Icons.arrow_drop_down_rounded, color: Colors.black54),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: selectedCountry != null ? DColors.primary : Color(0xFFF2F2F2),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: selectedCountry == null
                            ? null
                            : () {
                                Navigator.pop(context, selectedCountry);
                              },
                        child: Text(
                          AppLocalizations.of(context)!.confirm,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ).then((selectedCountry) {
      if (selectedCountry != null) {
        final region = tiktokRegionMap[selectedCountry]!;
        handleTikTokAuthRedirect(region);
        _selectedTikTokCountry.value = null;
      }
    });
  }

  Widget _buildAuthButton({
    required Widget icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 3,
        shadowColor: color.withOpacity(0.4),
      ),
    );
  }
}
