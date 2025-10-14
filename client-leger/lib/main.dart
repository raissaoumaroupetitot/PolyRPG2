import 'package:client_leger/screens/authenticate/authenticate.dart';
import 'package:client_leger/utils/constants/assets/background-images.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  binding.deferFirstFrame();

  // Run independent tasks in parallel
  await Future.wait([Firebase.initializeApp(), dotenv.load(fileName: ".env")]);

  // Lock to landscape
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(_App(binding: binding));
}

class _App extends StatefulWidget {
  const _App({required this.binding});
  final WidgetsBinding binding;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Parallel preloading and first-frame release
      await Future.wait([precacheImage(BackgroundImages.background, context)]);
      widget.binding.allowFirstFrame();
    });
  }

  @override
  Widget build(BuildContext context) =>
      MaterialApp(debugShowCheckedModeBanner: false, home: Authenticate());
}
