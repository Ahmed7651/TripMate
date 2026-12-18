import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/main.dart';

void main() {
  testWidgets('TripMate displays its welcome screen', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('TripMate'), findsOneWidget);
    expect(find.text('Welcome to TripMate'), findsOneWidget);
  });
}