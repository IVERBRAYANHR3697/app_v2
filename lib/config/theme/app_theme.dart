import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const colorSeed = AppColors.azulAviacionOscuro;
const scaffoldBackgroundColor = Color(0xFFF8F7F7);

class AppTheme {
  ThemeData getTheme() => ThemeData(

    colorSchemeSeed: colorSeed,


    textTheme: TextTheme(
      titleLarge: GoogleFonts.poppins().copyWith(
        fontSize: 40,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: GoogleFonts.poppins().copyWith(
        fontSize: 30,
        fontWeight: FontWeight.bold,
      ),
      titleSmall: GoogleFonts.poppins().copyWith(fontSize: 20),
    ),


    scaffoldBackgroundColor: scaffoldBackgroundColor,

 
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          GoogleFonts.poppins().copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    ),


    appBarTheme: AppBarTheme(
      color: scaffoldBackgroundColor,
      titleTextStyle: GoogleFonts.poppins().copyWith(
        fontSize: 25,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    ),
  );
}
