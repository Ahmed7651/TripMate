import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/views/auth_screen.dart';

void main() {
  testWidgets('TripMate displays the authentication screen',
          (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: AuthScreen(
              onSubmit: (email, password, isRegister) async {},
            ),
          ),
        );

        expect(find.text('TripMate'), findsOneWidget);
        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.text('Sign In'), findsOneWidget);
      });

  testWidgets('Authentication rejects empty credentials',
          (tester) async {
        bool submitted = false;

        await tester.pumpWidget(
          MaterialApp(
            home: AuthScreen(
              onSubmit: (email, password, isRegister) async {
                submitted = true;
              },
            ),
          ),
        );

        await tester.ensureVisible(find.text('Sign In'));
        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        expect(find.text('Enter a valid email address'), findsOneWidget);
        expect(find.text('Enter your password'), findsOneWidget);
        expect(submitted, isFalse);
      });
}