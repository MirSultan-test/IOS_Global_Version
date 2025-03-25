import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/utility/constants.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ClearCache extends StatefulWidget {
  static const String routeName = '/cacheScreen';
  const ClearCache({super.key});

  @override
  State<ClearCache> createState() => _ClearCacheState();
}

class _ClearCacheState extends State<ClearCache> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.clearCache, context),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: cacheText(),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    // Add your button action here
                  },
                  child:Text(AppLocalizations.of(context)!.clearCache),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
