import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class HelpScreen extends StatefulWidget {
  static const String routeName = '/helpScreen';
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  var resultText;
  bool isLoading = true;

  @override
  void initState() {
    getBusiness().then((value) {
      setState(() {
        isLoading = false;
      });
    });
    super.initState();
  }

  Future<void> getBusiness() async {
    Uri fullUrl = Uri.parse('https://grozziieget.zjweiting.com:8033/tht/helpCenter');
    var res = await http.get(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    var body = json.decode(res.body);
    resultText = body[0]["helpCenter"];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.profile, context),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(15),
              child: Text('''$resultText'''),
            ),
    );
  }
}
