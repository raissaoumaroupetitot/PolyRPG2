import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:client_leger/services/forms/text-form-fields.dart';
import 'package:client_leger/utils/constants/decoration/box-decoration.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';

class SignIn extends StatefulWidget {
  SignIn({required this.toggleView});
  final Function toggleView;
  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _auth = AuthService();
  final double inputWidth = 500;
  final double heightBetweenInputs = 40;
  String email = '';
  String password = '';
  String error = '';
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/backgrounds/title_page_bgd18.jpg"),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(color: Colors.white),
          elevation: 0.0,
          centerTitle: true,
          title: Text(
            "Se connecter",
            style: TextStyle(
              fontFamily: FontFamily.PAPYRUS,
              fontWeight: FontWeight.bold,
              fontSize: 25.0,
              color: Colors.white,
            ),
          ),
        ),
        body: Container(
          padding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 50.0),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Image.asset(
                      "assets/images/logo/Age_Of_Mythology.png",
                      width: 500,
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                    SizedBox(height: heightBetweenInputs),
                    SizedBox(
                      width: inputWidth,
                      child: CustomTextField(
                        hintText: 'Courriel*',
                        validator: (val) => val!.isEmpty
                            ? 'Veuillez entrer une adresse courriel'
                            : null,
                        onChanged: (value) {
                          setState(() => email = value);
                        },
                      ),
                    ),
                    SizedBox(height: heightBetweenInputs),
                    SizedBox(
                      width: inputWidth,
                      child: CustomTextField(
                        hintText: 'Mot de passe*',
                        validator: (val) => val!.length < 6
                            ? 'Le mot de passe doit contenir au moins 6 caractères'
                            : null,
                        onChanged: (value) {
                          setState(() => password = value);
                        },
                        obscureText: true,
                      ),
                    ),
                    SizedBox(height: heightBetweenInputs),

                    Container(
                      decoration: kAuthenticationButtonDecoration,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            dynamic result = await _auth
                                .signInWithEmailAndPassword(email, password);
                            if (result == null) {
                              setState(() {
                                error =
                                    'Connexion impossible, vérifiez vos identifiants ou créez un compte';
                              });
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => (MenuPage()),
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 24,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),

                        child: Text(
                          "Se connecter",
                          style: TextStyle(
                            color: Colors.black,
                            fontFamily: FontFamily.PAPYRUS,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: heightBetweenInputs / 2),
                    TextButton.icon(
                      label: Text(
                        'Pas de compte ? S\'inscrire',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: FontFamily.PAPYRUS,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                          decorationThickness: 1.5,
                        ),
                      ),
                      onPressed: () {
                        widget.toggleView();
                      },
                    ),
                    SizedBox(height: 12.0),
                    Text(
                      error,
                      style: TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
