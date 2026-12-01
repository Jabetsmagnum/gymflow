import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'features/acces/providers/acces_provider.dart';
import 'features/alertes/providers/alertes_provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/membres/providers/membres_provider.dart';
import 'features/membre_espace/providers/espace_provider.dart';
import 'features/plans/providers/plans_provider.dart';
import 'features/utilisateurs/providers/utilisateurs_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Intl.defaultLocale = 'fr_FR';
  await initializeDateFormatting('fr_FR');
  ApiClient.instance.initialiser();

  final authProvider = AuthProvider();
  ApiClient.instance.onUnauthorized = authProvider.deconnexionAutomatique;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => MembresProvider()),
        ChangeNotifierProvider(create: (_) => PlansProvider()),
        ChangeNotifierProvider(create: (_) => AlertesProvider()),
        ChangeNotifierProvider(create: (_) => AccesProvider()),
        ChangeNotifierProvider(create: (_) => EspaceProvider()),
        ChangeNotifierProvider(create: (_) => UtilisateursProvider()),
      ],
      child: const GymFlowApp(),
    ),
  );

  // La restauration de session se fait après l'affichage : le splash screen
  // reste visible pendant le réveil éventuel du serveur Render.
  authProvider.initialiser();
}
