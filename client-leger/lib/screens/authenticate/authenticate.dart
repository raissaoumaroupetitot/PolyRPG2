import 'package:client_leger/screens/authenticate/register.dart';
import 'package:client_leger/screens/authenticate/sign_in.dart';
import 'package:flutter/material.dart';

class Authenticate extends StatefulWidget {
  @override
  State<Authenticate> createState() => _Authenticate();
}

class _Authenticate extends State<Authenticate> {
  bool showSignIn = true;
  void toggleView() {
    setState(() => showSignIn = !showSignIn);
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: showSignIn ? 0 : 1,
      children: [
        SignIn(toggleView: toggleView),
        Register(toggleView: toggleView),
      ],
    );
  }
}
