import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:gymflow_mobile/app.dart';
import 'package:gymflow_mobile/features/auth/providers/auth_provider.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Affiche l’écran de démarrage GymFlow', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const GymFlowApp(),
      ),
    );

    expect(find.text('GYMFLOW'), findsOneWidget);
    expect(find.text('Votre salle, sous contrôle.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(
      find.text(
        'Réveil du serveur en cours. La première connexion peut prendre jusqu’à 60 secondes.',
      ),
      findsOneWidget,
    );
  });
}
