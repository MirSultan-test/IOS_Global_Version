import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import '../../../../utility/constants/image_string.dart';
import 'package:provider/provider.dart';
import 'package:com.grozziie.printer/features/authentication/splash/provider/splash_provider.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {
  @override
  void initState() {
    //context.chatProvider.updateChatHistory(0);
    context.chatProvider.updateChatHistoryAll();
    context.chatProvider.connectWebSocket();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: ChangeNotifierProvider(
      create: (context) => SplashProvider(),
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(DImages.sPlashBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: Consumer<SplashProvider>(
          builder: (context, splashProvider, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Text widget
                splashProvider.isConnected
                    ? Text(splashProvider.appVersionUi)
                    : Text(
                        'No Internet ${splashProvider.appVersionUi}',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),

                // Padding for the button or loading indicator
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: splashProvider.isConnected
                        ? CircularProgressIndicator(backgroundColor: Colors.grey.shade200, strokeWidth: 4)
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ));
  }
}
