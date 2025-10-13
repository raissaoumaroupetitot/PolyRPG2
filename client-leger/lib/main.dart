// import 'package:client_leger/screens/authenticate/authenticate.dart';
import 'package:client_leger/screens/authenticate/authenticate.dart';
import 'package:client_leger/utils/constants/assets/background-images.dart';
// import 'package:client_leger/screens/menu/menu.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await dotenv.load(fileName: ".env");

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) {
          // précharge une seule fois l'image au démarrage
          precacheImage(BackgroundImages.background, context);
          return Authenticate();
        },
      ),
    ),
  );
}
