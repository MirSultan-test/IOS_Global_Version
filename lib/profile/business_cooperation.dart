import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import '../default/app_bar.dart';

class BusinessCooperation extends StatefulWidget {
  static const String routeName = '/businessScreen';
  const BusinessCooperation({super.key});

  @override
  State<BusinessCooperation> createState() => _BusinessCooperationState();
}

class _BusinessCooperationState extends State<BusinessCooperation> {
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
    Uri fullUrl = Uri.parse('https://grozziieget.zjweiting.com:8033/tht/businessCooperation');
    var res = await http.get(
      fullUrl,
      headers: {
        'Content-type': 'application/json',
        'Accept': 'application/json',
      },
    );
    var body = json.decode(res.body);
    resultText = body[0]['businessCooperation'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.businessCooperation, context),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(15.0),
              child: Text('''$resultText'''),
            ),
    );
  }
}
