import 'package:flutter/material.dart';

// Palette "Poste tunisienne" : papier ancien, encre, rouge du drapeau,
// bleu des portes de Sidi Bou Saïd. Toutes les couleurs de l'app sont ici.
abstract final class AppColors {
  static const bleu = Color(0xFF1F4E8C); // porte de Sidi Bou Saïd
  static const rouge = Color(0xFFC1272D); // drapeau
  static const terracotta = Color(0xFFB85C38);
  static const or = Color(0xFFC99A3B);
  static const olive = Color(0xFF5B6B33);
  static const oliveClair = Color(0xFFB7C27F); // lisible sur fond sombre
  static const sepia = Color(0xFF7A5C3E); // traits, cachets

  // Papier
  static const chaux = Color(0xFFF3E7CF); // fond : papier ancien
  static const papier = Color(0xFFFBF5E8); // cartes et timbres

  // Mode sombre "Nuit de Carthage" : brun très foncé, chaleureux
  static const nuit = Color(0xFF16130F);
  static const nuitCarte = Color(0xFF241E17);

  static const encre = Color(0xFF1C2B4A); // texte : encre bleu nuit
  static const blanc = Color(0xFFFFFFFF);
  static const noir = Color(0xFF000000);
  static const rupture = Color(0xFF6B6459);

  // Teintes de chaque catégorie, façon gravure ancienne
  static const Map<String, List<Color>> categories = {
    'artisanat': [Color(0xFFD9B26F), Color(0xFF9A6A2E)],
    'poterie': [Color(0xFF3F6FA8), Color(0xFF1C3F70)], // céramique bleue
    'textile': [Color(0xFFC9503F), Color(0xFF7E2420)], // margoum rouge
    'terroir': [Color(0xFF9AA35E), Color(0xFF55602C)],
    'épices': [Color(0xFFD0583A), Color(0xFF8A2A1C)],
    'parfums': [Color(0xFFB792A8), Color(0xFF6E4A64)],
    'douceurs': [Color(0xFFDDAA6A), Color(0xFF9C5E2C)],
  };

  // Dégradé de chaque box
  static const Map<String, List<Color>> boxes = {
    'nouvelan': [Color(0xFF3B4A8C), Color(0xFF151C3D)],
    'ramadan': [Color(0xFF2E7D73), Color(0xFF12403D)],
    'aid': [Color(0xFFD4A53C), Color(0xFF8F6516)],
    'mariage': [Color(0xFFC25B7A), Color(0xFF7A2847)],
    'sud': [Color(0xFFC8643B), Color(0xFF7C2F18)],
    'jasmin': [Color(0xFF6F9A7C), Color(0xFF39604A)],
  };

  static List<Color> categorie(String nom) => categories[nom] ?? [bleu, encre];
}
