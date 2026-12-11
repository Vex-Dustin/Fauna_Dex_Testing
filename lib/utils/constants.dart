import 'package:flutter/material.dart';

/// true  -> foto hewan berupa PNG transparan (cutout), tampil gaya Pokéball
/// false -> foto biasa (JPG), dipotong membulat
const bool kCutoutImages = false;

const animalGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  childAspectRatio: 0.76,
);