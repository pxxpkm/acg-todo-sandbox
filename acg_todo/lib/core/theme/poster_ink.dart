import 'package:flutter/material.dart';

/// Inks for the illustrated night sky and foil prints.
abstract final class PosterInk {
  static const sky = Color(0xff0c101e);
  static const dusk = Color(0xff303351);
  static const gold = Color(0xffffd590);
  static const paper = Color(0xfffff1d4);
  static const prints = [
    [Color(0xff082238), Color(0xff22777e), Color(0xffacd7c3)],
    [Color(0xff171537), Color(0xff594c92), Color(0xffedb3ab)],
    [Color(0xff40182e), Color(0xffad4c49), Color(0xffffb568)],
  ];
}
