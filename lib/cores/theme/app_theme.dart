// import 'package:flutter/material.dart';
// import 'package:madira/cores/consts/colors.dart';

// class AppTheme {
//   static OutlineInputBorder _border([Color color = CommonColor.cBorderColor]) =>
//       OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10.0),
//         borderSide: BorderSide(color: color, width: 1.2),
//       );

//   // 🌞 LIGHT THEME
//   static ThemeData lightTheme = ThemeData(
//     brightness: Brightness.light,
//     useMaterial3: true,
//     scaffoldBackgroundColor: CommonColor.cScaffoldBackgroundColor,
//     cardColor: CommonColor.cCardColor,
//   iconTheme: const IconThemeData(
//       color: CommonColor.cBlack,
//     ),
//     colorScheme: ColorScheme.light(
//       primary: CommonColor.cPrimaryColor,
//       secondary: CommonColor.cSecondaryColor,
//       error: CommonColor.cErrorColor,
//     ),

//     floatingActionButtonTheme: const FloatingActionButtonThemeData(
//       backgroundColor: CommonColor.cGreenColor,
//       foregroundColor: Colors.white,
//       elevation: 4.0,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.all(Radius.circular(14.0)),
//       ),
//     ),

//     appBarTheme: const AppBarTheme(
//       backgroundColor: CommonColor.cPrimaryColor,
//       titleTextStyle: TextStyle(
//         color: Colors.white,
//         fontSize: 20,
//         fontWeight: FontWeight.w600,
//       ),
//       iconTheme: IconThemeData(color: Colors.white, size: 22),
//       elevation: 1,
//     ),

//     textTheme: const TextTheme(
//       displayLarge: TextStyle(
//         fontSize: 28,
//         fontWeight: FontWeight.bold,
//         color: CommonColor.cTextPrimary,
//       ),
//       titleMedium: TextStyle(
//         fontSize: 20,
//         fontWeight: FontWeight.w600,
//         color: CommonColor.cTextPrimary,
//       ),
//       bodyLarge: TextStyle(
//         fontSize: 18,
//         fontWeight: FontWeight.w500,
//         color: CommonColor.cTextPrimary,
//       ),
//       bodyMedium: TextStyle(
//         fontSize: 16,
//         fontWeight: FontWeight.w400,
//         color: CommonColor.cTextSecondary,
//       ),
//       bodySmall: TextStyle(
//         fontSize: 14,
//         fontWeight: FontWeight.w400,
//         color: CommonColor.cTextTertiary,
//       ),
//       labelSmall: TextStyle(fontSize: 12, color: CommonColor.cTextTertiary),
//     ),

//     inputDecorationTheme: InputDecorationTheme(
//       border: _border(),
//       enabledBorder: _border(),
//       focusedBorder: _border(CommonColor.cAccentColor),
//       errorBorder: _border(CommonColor.cErrorColor),
//       contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//       labelStyle: const TextStyle(
//         color: CommonColor.cTextSecondary,
//         fontSize: 14,
//       ),
//       hintStyle: const TextStyle(
//         color: CommonColor.cTextTertiary,
//         fontSize: 14,
//       ),
//     ),

//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: CommonColor.cElevatedButtonColor,
//         foregroundColor: Colors.white,
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10.0),
//         ),
//         textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
//       ),
//     ),

//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: OutlinedButton.styleFrom(
//         side: const BorderSide(color: CommonColor.cOutlinedButtonColor),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10.0),
//         ),
//         foregroundColor: CommonColor.cOutlinedButtonColor,
//       ),
//     ),


//     bottomNavigationBarTheme: const BottomNavigationBarThemeData(
//       backgroundColor: CommonColor.cBottomNavColor,
//       selectedItemColor: CommonColor.cPrimaryColor,
//       unselectedItemColor: CommonColor.cTextSecondary,
//       showUnselectedLabels: true,
//       type: BottomNavigationBarType.fixed,
//     ),
//   );

//   // 🌙 DARK THEME
//   static ThemeData darkTheme = ThemeData(
//     brightness: Brightness.dark,
//     useMaterial3: true,
//     scaffoldBackgroundColor: CommonColor.cDarkBackground,
//     cardColor: CommonColor.cDarkCard,
//     iconTheme: const IconThemeData(
//       color: CommonColor.cWhiteColor,
//     ),
//     colorScheme: ColorScheme.dark(
//       primary: CommonColor.cPrimaryColor,
//       secondary: CommonColor.cSecondaryColor,
//       error: CommonColor.cErrorColor,
//     ),

//     appBarTheme: const AppBarTheme(
//       backgroundColor: CommonColor.cDarkCard,
//       titleTextStyle: TextStyle(
//         color: CommonColor.cDarkText,
//         fontSize: 20,
//         fontWeight: FontWeight.w600,
//       ),
//       iconTheme: IconThemeData(color: Colors.white, size: 22),
//     ),

//     textTheme: const TextTheme(
//       displayLarge: TextStyle(
//         fontSize: 28,
//         fontWeight: FontWeight.bold,
//         color: CommonColor.cDarkText,
//       ),
//       titleMedium: TextStyle(
//         fontSize: 20,
//         fontWeight: FontWeight.w600,
//         color: CommonColor.cDarkText,
//       ),
//       bodyLarge: TextStyle(
//         fontSize: 18,
//         fontWeight: FontWeight.w500,
//         color: CommonColor.cDarkText,
//       ),
//       bodyMedium: TextStyle(
//         fontSize: 16,
//         fontWeight: FontWeight.w400,
//         color: CommonColor.cDarkSecondaryText,
//       ),
//       bodySmall: TextStyle(
//         fontSize: 14,
//         fontWeight: FontWeight.w400,
//         color: CommonColor.cDarkSecondaryText,
//       ),
//       labelSmall: TextStyle(
//         fontSize: 12,
//         color: CommonColor.cDarkSecondaryText,
//       ),
//     ),

//     inputDecorationTheme: InputDecorationTheme(
//       border: _border(CommonColor.cDarkBorder),
//       focusedBorder: _border(CommonColor.cAccentColor),
//       errorBorder: _border(CommonColor.cErrorColor),
//       labelStyle: const TextStyle(
//         color: CommonColor.cDarkSecondaryText,
//         fontSize: 14,
//       ),
//       hintStyle: const TextStyle(
//         color: CommonColor.cDarkSecondaryText,
//         fontSize: 14,
//       ),
//       contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//     ),

//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: CommonColor.cAccentColor,
//         foregroundColor: Colors.white,
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10.0),
//         ),
//         textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
//       ),
//     ),

//     bottomNavigationBarTheme: const BottomNavigationBarThemeData(
//       backgroundColor: CommonColor.cDarkBottomNavColor,
//       selectedItemColor: CommonColor.cSecondaryColor,
//       unselectedItemColor: CommonColor.cDarkSecondaryText,
//       showUnselectedLabels: true,
//       type: BottomNavigationBarType.fixed,
//     ),
//   );
// }
