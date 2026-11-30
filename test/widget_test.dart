import 'package:flutter_test/flutter_test.dart';
import 'package:brandcollab_app/main.dart';

void main() {
  testWidgets('Aplikasi BrandCollab berjalan normal', (WidgetTester tester) async {
    await tester.pumpWidget(const BrandCollabApp());
    expect(find.byType(BrandCollabApp), findsOneWidget);
  });
}