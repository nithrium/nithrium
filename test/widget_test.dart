import 'package:flutter_test/flutter_test.dart';
import 'package:nithrium_portfolio/main.dart';

void main() {
  testWidgets('Portfolio app renders home page', (WidgetTester tester) async {
    await tester.pumpWidget(const NithriumPortfolioApp());
    expect(find.text('Nitin Mahadev'), findsWidgets);
  });
}
