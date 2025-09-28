import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:client_leger/services/forms/text_form_validtor.dart';
import 'package:client_leger/services/user-account/user-account.dart';
import 'package:client_leger/utils/constants/error/error_messages.dart';
import 'package:client_leger/widgets/forms/error-handler.dart';
import 'package:client_leger/widgets/forms/text-form-fields.dart';
import 'package:client_leger/utils/constants/decoration/box-decoration.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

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
  late final UserAccountService _userAccountService;

  String email = '';
  String password = '';
  int maxEmailLength = 100;
  int maxPasswordLength = 20;
  bool _obscurePassword = true;
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final serverUrl = dotenv.env['SERVER_URL'] ?? 'http://localhost:3000';
    print("🔥 SERVER_URL utilisé = $serverUrl"); // 👈 Debug ici

    _userAccountService = UserAccountService(
      authService: _auth,
      httpClient: http.Client(),
      serverBaseUrl: serverUrl,
    );
  }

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
                            nMaxCharacter: maxEmailLength,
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
                                TextFormValidator.handleMaxLengthInput(
                                  value,
                                  (err) => _errors.lengthEmailError = err,
                                  maxEmailLength,
                                );

                                email = value;
                              });
                            },
                            onSpaceTyped: () {
                              setState(() {
                                _errors.spaceEmailError =
                                    "Espace détecté. Ce champ n'accepte pas les espaces.";
                              });
                            },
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
                            nMaxCharacter: maxPasswordLength,
                            validator: (val) => TextFormValidator.validateInput(
                              val,
                              8,
                              maxPasswordLength,
                              'mot de passe',
                            ),
                            onChanged: (value) {
                              setState(() {
                                _errors.spacePasswordError = '';

                                TextFormValidator.handleMaxLengthInput(
                                  value,
                                  (err) => _errors.lengthPasswordError = err,
                                  maxPasswordLength,
                                );

                                password = value;
                              });
                            },
                            onSpaceTyped: () {
                              setState(() {
                                _errors.spacePasswordError =
                                    "Espace détecté. Ce champ n'accepte pas les espaces.";
                              });
                            },
                            obscureText: _obscurePassword,
                            focusNode: _passwordFocusNode,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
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
                            try {
                              print('ON EST LA thbgrvfedcsxazbrgvfecds');
                              await _userAccountService.signIn(email, password);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MenuPage(),
                                ),
                              );
                            } catch (e) {
                              setState(() {
                                _errors.authenticationError =
                                    'Connexion impossible, vérifiez vos identifiants ou créez un compte';
                              });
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
