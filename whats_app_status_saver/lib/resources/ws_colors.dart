import 'package:flutter/material.dart';

class WSColors {
  static const lightGreenColor = Color(0xff79AC78);
  static const darkGreenColor = Color(0xff1fa845);
  static const deepGreenColor = Color(0xff0e7a3a);

  //Page backgrounds behind cards/tiles
  static const pageBackgroundLight = Color(0xfff3f6f4);
  static const pageBackgroundDark = Color(0xff121212);
  static const surfaceDark = Color(0xff1e1e1e);

  static const lightGreenMaterialColor = MaterialColor(0xff79AC78, <int, Color>{
    50: Color.fromRGBO(121, 172, 120, .1),
    100: Color.fromRGBO(121, 172, 120, .2),
    200: Color.fromRGBO(121, 172, 120, .3),
    300: Color.fromRGBO(121, 172, 120, .4),
    400: Color.fromRGBO(121, 172, 120, .5),
    500: Color.fromRGBO(121, 172, 120, .6),
    600: Color.fromRGBO(121, 172, 120, .7),
    700: Color.fromRGBO(121, 172, 120, .8),
    800: Color.fromRGBO(121, 172, 120, .9),
    900: Color.fromRGBO(121, 172, 120, 1),
  });

  static const whiteMaterialColor = MaterialColor(0xFFFFFF, <int, Color>{
    50: Color.fromRGBO(255, 255, 255, .1),
    100: Color.fromRGBO(255, 255, 255, .2),
    200: Color.fromRGBO(255, 255, 255, .3),
    300: Color.fromRGBO(255, 255, 255, .4),
    400: Color.fromRGBO(255, 255, 255, .5),
    500: Color.fromRGBO(255, 255, 255, .6),
    600: Color.fromRGBO(255, 255, 255, .7),
    700: Color.fromRGBO(255, 255, 255, .8),
    800: Color.fromRGBO(255, 255, 255, .9),
    900: Color.fromRGBO(255, 255, 255, 1),
  });
}
