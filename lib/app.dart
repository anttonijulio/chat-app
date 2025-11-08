import 'package:chat_app/build_config.dart';
import 'package:flutter/material.dart';

import 'screen/chat_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat Reply Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const ChatScreen(),
      builder: BuildConfig.isStaging
          ? (context, child) {
              return Banner(
                message: "Staging",
                location: BannerLocation.topEnd,
                child: child,
              );
            }
          : null,
    );
  }
}
