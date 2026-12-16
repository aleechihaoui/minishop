import 'package:flutter/material.dart';

// Les 6 box composées par la boutique
class BoxTemplate {
  final String id;
  final String name;
  final String tagline;
  final IconData icon;
  final List<int> productIds; // composition d'origine

  const BoxTemplate(
    this.id,
    this.name,
    this.tagline,
    this.icon,
    this.productIds,
  );
}

const List<BoxTemplate> boxTemplates = [
  BoxTemplate(
    'nouvelan',
    'Box Nouvel An',
    'Pour commencer l\'année en beauté',
    Icons.celebration_outlined,
    [17, 20, 9, 4],
  ),
  BoxTemplate(
    'ramadan',
    'Box Ramadan',
    'La table du ftour, prête à servir',
    Icons.nights_stay_outlined,
    [11, 10, 14, 13],
  ),
  BoxTemplate(
    'aid',
    'Box Aïd',
    'Douceurs et parfums de fête',
    Icons.mosque_outlined,
    [19, 20, 16, 9],
  ),
  BoxTemplate(
    'mariage',
    'Box Mariage & Outia',
    'Le trousseau de la mariée',
    Icons.favorite_outline,
    [8, 21, 16, 20],
  ),
  BoxTemplate(
    'sud',
    'Box Saveurs du Sud',
    'L\'oasis dans votre cuisine',
    Icons.wb_sunny_outlined,
    [11, 12, 10, 6],
  ),
  BoxTemplate(
    'jasmin',
    'Box Jasmin',
    'Un moment de bien-être',
    Icons.spa_outlined,
    [17, 21, 8, 12],
  ),
];

BoxTemplate boxById(String id) => boxTemplates.firstWhere((b) => b.id == id);
