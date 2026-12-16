import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/governorates.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import '../utils/cart_utils.dart';
import '../widgets/totals_summary.dart';
import 'confirmation_screen.dart';

// Formulaire de livraison, paiement à la livraison
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  String? governorate;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  void _confirm() {
    // validate() lance tous les validator du formulaire
    if (!form.currentState!.validate()) return;
    HapticFeedback.heavyImpact();
    final order = store.placeOrder(
      name: name.text.trim(),
      phone: phone.text,
      address: address.text.trim(),
      governorate: governorate!,
    );
    // on ne peut pas revenir au formulaire avec le bouton retour
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ConfirmationScreen(order: order)),
      (route) => route.isFirst,
    );
  }

  InputDecoration _field(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.m),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    const espace = SizedBox(height: AppSpacing.m);

    return Scaffold(
      appBar: AppBar(title: const Text('Livraison')),
      body: Form(
        key: form,
        // Column : tous les champs restent construits, donc validés
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            children: [
              TextFormField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _field('Nom complet', Icons.person_outline),
                validator: (v) =>
                    (v ?? '').trim().length < 3 ? 'Entrez votre nom' : null,
              ),
              espace,
              TextFormField(
                controller: phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                ],
                decoration: _field('Téléphone', Icons.phone_outlined),
                validator: (v) => isTunisianPhone(v ?? '')
                    ? null
                    : 'Numéro tunisien à 8 chiffres',
              ),
              espace,
              TextFormField(
                controller: address,
                minLines: 1,
                maxLines: 3,
                decoration: _field('Adresse', Icons.home_outlined),
                validator: (v) => (v ?? '').trim().length < 8
                    ? 'Entrez une adresse complète'
                    : null,
              ),
              espace,
              DropdownButtonFormField<String>(
                initialValue: governorate,
                isExpanded: true,
                decoration: _field('Gouvernorat', Icons.map_outlined),
                items: [
                  for (final g in governorates)
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
                onChanged: (v) => governorate = v,
                validator: (v) =>
                    v == null ? 'Choisissez un gouvernorat' : null,
              ),
              espace,
              const Card(
                child: ListTile(
                  leading: Icon(Icons.payments_outlined),
                  title: Text('Paiement à la livraison'),
                  subtitle: Text('En espèces, à la réception du colis'),
                ),
              ),
              espace,
              TotalsSummary(totals: store.totals),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: FilledButton(
            onPressed: _confirm,
            child: const Text('Confirmer la commande'),
          ),
        ),
      ),
    );
  }
}
