import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:client_leger/services/forms/text_form_validtor.dart';
import 'package:client_leger/utils/constants/error/error_messages.dart';
import 'package:client_leger/widgets/forms/error-handler.dart';
import 'package:client_leger/widgets/forms/text-form-fields.dart';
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
  final ErrorMessages _errors = ErrorMessages();

  String email = '';
  String password = '';
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomTextField(
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            nMaxCharacter: 100,
                            hintText: 'Courriel*',
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Veuillez entrer une adresse courriel';
                              }
                              final RegExp emailRegex = RegExp(
                                r'^[^@]+@[^@]+\.[^@]+',
                              );
                              if (!emailRegex.hasMatch(val)) {
                                return 'Veuillez entrer une adresse valide';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              _errors.spaceEmailError = '';

                              setState(() {
                                _errors.spaceEmailError = '';
                                if (value.length >= 100) {
                                  _errors.lengthEmailError =
                                      TextFormValidator.validateLengthInput(
                                        100,
                                      );
                                } else {
                                  _errors.lengthEmailError = '';
                                }
                                email = value;
                              });
                            },
                            onSpaceTyped: () {
                              setState(() {
                                _errors.spaceEmailError =
                                    "Espace détecté. Ce champ n'accepte pas les espaces.";
                              });
                            },
                            // onMaxLength: () {
                            //   setState(() {
                            //     _errors.lengthEmailError =
                            //         TextFormValidator.validateLengthInput(100);
                            //   });
                            // },
                            focusNode: _emailFocusNode,
                          ),
                          if (_errors.spaceEmailError.isNotEmpty)
                            ErrorHandler(error: _errors.spaceEmailError),
                          if (_errors.lengthEmailError.isNotEmpty)
                            ErrorHandler(error: _errors.lengthEmailError),
                        ],
                      ),
                    ),
                    SizedBox(height: heightBetweenInputs),
                    SizedBox(
                      width: inputWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomTextField(
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            hintText: 'Mot de passe*',
                            nMaxCharacter: 20,
                            validator: (val) => TextFormValidator.validateInput(
                              val,
                              8,
                              20,
                              'mot de passe',
                            ),
                            onChanged: (value) {
                              setState(() {
                                _errors.spacePasswordError = '';

                                if (value.length >= 20) {
                                  _errors.lengthPasswordError =
                                      TextFormValidator.validateLengthInput(20);
                                } else {
                                  _errors.lengthPasswordError = '';
                                }

                                password = value;
                              });
                            },
                            onSpaceTyped: () {
                              setState(() {
                                _errors.spacePasswordError =
                                    "Espace détecté. Ce champ n'accepte pas les espaces.";
                              });
                            },
                            // onMaxLength: () {
                            //   setState(() {
                            //     _errors.lengthPasswordError =
                            //         TextFormValidator.validateLengthInput(20);
                            //   });
                            // },
                            obscureText: true,
                            focusNode: _passwordFocusNode,
                          ),
                          if (_errors.spacePasswordError.isNotEmpty)
                            ErrorHandler(error: _errors.spacePasswordError),
                          if (_errors.lengthPasswordError.isNotEmpty)
                            ErrorHandler(error: _errors.lengthPasswordError),
                        ],
                      ),
                    ),
                    SizedBox(height: heightBetweenInputs),

                    Container(
                      decoration: kAuthenticationButtonDecoration,
                      child: ElevatedButton(
                        onPressed: () async {
                          setState(() {
                            _errors.clearSpaceErrors();
                            _errors.clearLengthErrors();
                          });
                          if (_formKey.currentState!.validate()) {
                            dynamic result = await _auth
                                .signInWithEmailAndPassword(email, password);
                            if (result == null) {
                              setState(() {
                                _errors.authenticationError =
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
                      _errors.authenticationError,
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
