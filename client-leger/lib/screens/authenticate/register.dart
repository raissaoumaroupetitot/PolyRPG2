import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:client_leger/services/forms/text_form_validtor.dart';
import 'package:client_leger/widgets/forms/text-form-fields.dart';
import 'package:client_leger/utils/constants/assets/assets.dart';
import 'package:client_leger/utils/constants/decoration/box-decoration.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/forms/character-grid.dart';
import 'package:flutter/material.dart';

class Register extends StatefulWidget {
  Register({required this.toggleView});
  final Function toggleView;

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final List<String> characters = AppAssets.characters;
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';
  String pseudonym = '';
  String error = '';
  int selectedIndex = 0;
  final double inputWidth = 500;
  final double heightBetweenInputs = 30;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0.0,
        centerTitle: true,
        title: Text(
          'Créer un compte',
          style: TextStyle(
            fontFamily: FontFamily.PAPYRUS,
            fontWeight: FontWeight.bold,
            fontSize: 25.0,
            color: Colors.white,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(4.0),
          child: Container(
            color: Color.fromARGB(255, 255, 207, 147),
            height: 2.0,
          ),
        ),
        flexibleSpace: Container(decoration: kAuthenticateDecoration),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 50.0),
        decoration: kAuthenticateDecoration,
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Text(
                        'Choisissez votre avatar',
                        style: TextStyle(
                          fontFamily: FontFamily.PAPYRUS,
                          fontSize: 25.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(height: 20),

                      SizedBox(
                        width: 400,
                        height: 540,
                        child: CharacterGrid(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          characters: characters,
                          selectedIndex: selectedIndex,
                          onSelect: (index) {
                            setState(() {
                              selectedIndex = index;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 60),
                  Column(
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
                            setState(() => email = value);
                          },
                        ),
                      ),
                      SizedBox(height: heightBetweenInputs),
                      SizedBox(
                        width: inputWidth,
                        child: CustomTextField(
                          hintText: 'Mot de passe*',
                          validator: (val) => TextFormValidator.validateInput(
                            val,
                            8,
                            20,
                            'mot de passe',
                          ),
                          onChanged: (value) {
                            setState(() => password = value);
                          },
                          obscureText: true,
                        ),
                      ),
                      SizedBox(height: heightBetweenInputs),
                      SizedBox(
                        width: inputWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              hintText: 'Pseudonyme*',
                              validator: (val) =>
                                  TextFormValidator.validateInput(
                                    val,
                                    3,
                                    20,
                                    "pseudonyme",
                                  ),
                              onChanged: (value) async {
                                setState(() => pseudonym = value);

                                if (value.isNotEmpty) {
                                  bool taken = await _auth.isPseudonymTaken(
                                    value,
                                  );
                                  setState(() {
                                    error = taken
                                        ? "Ce pseudonyme est déjà pris"
                                        : "";
                                  });
                                }
                              },
                            ),
                            if (error.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  error,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: heightBetweenInputs),
                      Container(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              dynamic result = await _auth.registerUser(
                                email: email,
                                password: password,
                                pseudonym: pseudonym,
                                avatar: characters[selectedIndex],
                              );
                              if (result == null) {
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
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 10, // height padding
                                  horizontal: 40, // width padding
                                ),
                                decoration: kAuthenticationButtonDecoration,
                                child: Text(
                                  "Créer le compte",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontFamily: FontFamily.PAPYRUS,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: heightBetweenInputs / 2,
                              ), // spacing between the two
                              TextButton.icon(
                                label: Text(
                                  'Déjà un compte ? Connexion',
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
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
