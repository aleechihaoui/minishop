import 'package:flutter/material.dart';

import '../store.dart';
import '../widgets/souk_nav_bar.dart';
import 'account_screen.dart';
import 'box_screen.dart';
import 'chat_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'shop_screen.dart';

// Les 5 onglets de l'application
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int index = store.tab;
  late final Set<int> visited = {index}; // construit à la 1re visite

  @override
  void initState() {
    super.initState();
    store.addListener(_onStore);
  }

  @override
  void dispose() {
    store.removeListener(_onStore);
    super.dispose();
  }

  // On ne reconstruit que si l'onglet a changé
  void _onStore() {
    if (store.tab == index) return;
    setState(() {
      index = store.tab;
      visited.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final onglets = <Widget>[
      HomeScreen(active: index == 0),
      const ShopScreen(),
      const BoxScreen(),
      const FavoritesScreen(),
      const AccountScreen(),
    ];

    return Scaffold(
      extendBody: true, // le contenu passe derrière la barre floutée
      floatingActionButton: FloatingActionButton(
        tooltip: 'Parler à Si Lamine',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatScreen()),
        ),
        child: siLamineAvatar,
      ),
      // IndexedStack garde l'état de chaque onglet
      body: IndexedStack(
        index: index,
        children: [
          for (var i = 0; i < onglets.length; i++)
            visited.contains(i) ? onglets[i] : const SizedBox(),
        ],
      ),
      bottomNavigationBar: SoukNavBar(index: index, onSelected: store.goToTab),
    );
  }
}
