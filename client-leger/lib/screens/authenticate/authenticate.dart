import 'package:client_leger/screens/authenticate/register.dart';
import 'package:client_leger/screens/authenticate/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/assets/background-images.dart';

class Authenticate extends StatefulWidget {
  @override
  State<Authenticate> createState() => _Authenticate();
}

class _Authenticate extends State<Authenticate> {
  bool showSignIn = true;

  // Shared background provider reused for both SignIn and Register
  ImageProvider? _bgProvider;

  void toggleView() {
    setState(() => showSignIn = !showSignIn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pxWidth =
        (MediaQuery.of(context).size.width *
                MediaQuery.of(context).devicePixelRatio)
            .round(); // Speed up loading by pre-resizing the image.

    final provider = ResizeImage(BackgroundImages.background, width: pxWidth);

    if (_bgProvider == null) {
      _bgProvider = provider;
      precacheImage(_bgProvider!, context);
    } else {
      // If orientation or size changes, update and precache the new variant
      if (_bgProvider is ResizeImage &&
          ((_bgProvider as ResizeImage).width != pxWidth)) {
        _bgProvider = provider;
        precacheImage(_bgProvider!, context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Single shared background for both views
        if (_bgProvider != null)
          Image(
            image: _bgProvider!,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.low,
          )
        else
          const ColoredBox(color: Colors.black),

        IndexedStack(
          index: showSignIn ? 0 : 1,
          children: [
            SignIn(toggleView: toggleView),
            Register(toggleView: toggleView),
          ],
        ),
      ],
    );
  }
}
