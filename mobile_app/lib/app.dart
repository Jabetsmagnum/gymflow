import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/initialisation_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/membre_espace/screens/membre_shell.dart';
import 'features/reception/screens/reception_shell.dart';
import 'features/shell/screens/main_shell.dart';
import 'features/splash/screens/splash_screen.dart';

class GogymApp extends StatelessWidget {
  const GogymApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      title: 'GOGYM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.sombre,
      darkTheme: AppTheme.sombre,
      themeMode: ThemeMode.dark,
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: switch (auth.etat) {
        EtatAuth.initialisation => const SplashScreen(),
        EtatAuth.deconnecte => auth.configurationRequise
            ? const InitialisationScreen()
            : const LoginScreen(),
        EtatAuth.connecte => auth.estAdmin
            ? const MainShell()
            : auth.estReceptionniste
                ? const ReceptionShell()
                : const MembreShell(),
      },
    );
  }
}
