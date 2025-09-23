import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/utils/constants/inputs/input-decoration.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final String? Function(String?) validator;
  final Function(String) onChanged;
  final bool obscureText;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.validator,
    required this.onChanged,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: const TextStyle(
        color: Colors.white,
        fontFamily: FontFamily.PAPYRUS,
        fontWeight: FontWeight.bold,
      ),
      cursorColor: Colors.white,
      obscureText: obscureText,
      decoration: textInputDecoration.copyWith(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: FontFamily.PAPYRUS,
          fontWeight: FontWeight.bold,
          color: Color.fromARGB(255, 165, 165, 165),
        ),
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}
