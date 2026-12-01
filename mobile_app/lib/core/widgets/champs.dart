import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Champ de formulaire étiqueté, cohérent avec la charte sombre.
class ChampTexte extends StatelessWidget {
  const ChampTexte({
    super.key,
    required this.libelle,
    this.controleur,
    this.indice,
    this.icone,
    this.typeClavier,
    this.formatteurs,
    this.obscur = false,
    this.suffixe,
    this.lignes = 1,
    this.validateur,
    this.onChanged,
    this.texteCapitalisation,
    this.actif = true,
  });

  final String libelle;
  final TextEditingController? controleur;
  final String? indice;
  final IconData? icone;
  final TextInputType? typeClavier;
  final List<TextInputFormatter>? formatteurs;
  final bool obscur;
  final Widget? suffixe;
  final int lignes;
  final String? Function(String?)? validateur;
  final ValueChanged<String>? onChanged;
  final TextCapitalization? texteCapitalisation;
  final bool actif;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          libelle,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.texteSecondaire,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controleur,
          obscureText: obscur,
          keyboardType: typeClavier,
          inputFormatters: formatteurs,
          maxLines: lignes,
          enabled: actif,
          validator: validateur,
          onChanged: onChanged,
          textCapitalization: texteCapitalisation ?? TextCapitalization.none,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: indice,
            prefixIcon: icone == null ? null : Icon(icone, size: 20),
            suffixIcon: suffixe,
          ),
        ),
      ],
    );
  }
}

/// Champ de recherche arrondi utilisé dans les listes.
class ChampRecherche extends StatelessWidget {
  const ChampRecherche({
    super.key,
    required this.controleur,
    required this.indice,
    this.onChanged,
    this.onEffacer,
  });

  final TextEditingController controleur;
  final String indice;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEffacer;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controleur,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: indice,
        prefixIcon: const Icon(Icons.search_rounded, size: 22),
        suffixIcon: controleur.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Effacer la recherche',
                onPressed: onEffacer,
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
