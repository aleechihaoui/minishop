import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:minishop/data/products_data.dart';
import 'package:minishop/main.dart';
import 'package:minishop/store.dart';
import 'package:minishop/theme/app_typography.dart';
import 'package:minishop/widgets/product_tile.dart';

// Petit écran : une erreur de mise en page ferait échouer le test
void _smallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    AppTypography.useGoogleFonts = false;
    store
      ..themeMode = ThemeMode.light
      ..tab = 0
      ..shopCategory = null;
    store.cart.clear();
    store.favorites.clear();
    store.recent.clear();
    store.orders.clear();
    store.promo = null;
    store.lastSpin = null;
    store.boxes.clear();
    store.reviews.clear();
    store.chat.clear();
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('parcours onglets, favori et panier ($mode)', (tester) async {
      _smallScreen(tester);
      // sans les animations en boucle, pumpAndSettle peut se terminer
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      store.themeMode = mode;

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle(); // fin du splash
      expect(find.text('Le souk tunisien dans ta poche'), findsOneWidget);

      for (final onglet in ['Box', 'Favoris', 'Compte', 'Boutique']) {
        await tester.tap(find.text(onglet).last);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byTooltip('Ajouter aux favoris').first);
      await tester.pumpAndSettle();
      expect(store.favorites.length, 1);

      await tester.tap(find.byType(ProductTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajouter au panier'));
      await tester.pumpAndSettle();
      expect(store.cartCount, 1);
      expect(store.recent, isNotEmpty);

      await tester.tap(find.byTooltip('Mon panier').last);
      await tester.pumpAndSettle();

      // glisser pour supprimer, puis annuler
      await tester.drag(find.byType(Dismissible), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(store.cart, isEmpty);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(store.cartCount, 1);
      // on attend la disparition du message
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // commande : le formulaire vide est refusé, puis accepté
      await tester.tap(find.text('Commander'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmer la commande'));
      await tester.pumpAndSettle();
      expect(find.text('Entrez votre nom'), findsOneWidget);
      expect(store.orders, isEmpty);

      final champs = find.byType(TextFormField);
      await tester.enterText(champs.at(0), 'Amira Ben Ali');
      await tester.enterText(champs.at(1), '22123456');
      await tester.enterText(champs.at(2), '12 rue de la Kasbah');
      final liste = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(liste);
      await tester.pumpAndSettle();
      await tester.tap(liste);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ariana').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmer la commande'));
      await tester.pumpAndSettle();
      expect(store.orders.length, 1);
      expect(store.cart, isEmpty);

      await tester.ensureVisible(find.text('Suivre ma commande'));
      await tester.tap(find.text('Suivre ma commande'));
      await tester.pumpAndSettle();
      expect(find.text('Préparée'), findsOneWidget);
    });
  }

  testWidgets('box, chat, roue et avis', (tester) async {
    _smallScreen(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    Future<void> touch(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> back() async {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    // box : retirer un article, ajouter au panier
    await touch(find.text('Box').last);
    await touch(find.text('Box Nouvel An'));
    await touch(find.byTooltip('Retirer').first);
    await touch(find.byTooltip('Remplacer').first);
    expect(find.text('Remplacer par…'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // ferme la feuille
    await tester.pumpAndSettle();
    await touch(find.textContaining('Ajouter la box'));
    expect(store.boxes.single.productIds.length, 3);
    await back();

    // on laisse disparaître le message qui cache le champ de saisie
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // chat : une question, la réponse arrive après "écrit…"
    await touch(find.byTooltip('Parler à Si Lamine'));
    await tester.enterText(find.byType(TextField), 'harissa');
    await tester.tap(find.byTooltip('Envoyer'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Ajouter au panier'), findsOneWidget);
    await back();

    // roue, depuis l'accueil
    await touch(find.text('Accueil'));
    await touch(find.text('Roue de la chance'));
    await touch(find.text('Tourner la roue'));
    expect(store.canSpin, isFalse);
    await back();

    // avis sur un produit
    await touch(find.text('Boutique').last);
    await touch(find.byType(ProductTile).first);
    await touch(find.byTooltip('5 étoile(s)'));
    await touch(find.text('Publier mon avis'));
    expect(store.reviews.length, 1);
  });

  testWidgets('les animations se jouent sans erreur', (tester) async {
    _smallScreen(tester);
    await tester.pumpWidget(const MyApp());
    // on avance image par image : splash, puis fond animé
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Découvrir'), findsOneWidget);
  });

  test('le panier ne dépasse jamais le stock', () {
    const stock = 2;
    final rare = products.firstWhere((p) => p.stock == stock);
    for (var i = 0; i < 5; i++) {
      store.addToCart(rare);
    }
    expect(store.quantity(rare.id), stock);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('carte des régions : une ville ouvre ses produits ($mode)', (
      tester,
    ) async {
      _smallScreen(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      store.themeMode = mode;

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Le souk par région'),
        100,
        scrollable: find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Le souk par région'));
      await tester.pumpAndSettle();

      // un point par ville qui a des produits
      final villes = {for (final p in products) p.origin};
      for (final v in villes) {
        expect(find.bySemanticsLabel(RegExp('^$v, ')), findsOneWidget);
      }

      await tester.tap(find.bySemanticsLabel(RegExp('^Nabeul, ')));
      await tester.pumpAndSettle();
      final nabeul = products.where((p) => p.origin == 'Nabeul');
      expect(find.text(nabeul.first.title), findsOneWidget);
    });
  }
}
