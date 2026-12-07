import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_snowfall/simple_snowfall.dart';

void main() {
  testWidgets('Snowfall playground renders and switches presets', (tester) async {
    await tester.pumpWidget(const SimpleSnowfallExampleApp());
    await tester.pump(const Duration(milliseconds: 32));

    expect(find.text('Simple Snowfall v2.0'), findsOneWidget);
    expect(find.byType(SnowfallWidget), findsOneWidget);

    await tester.tap(find.text('Blizzard'));
    await tester.pump(const Duration(milliseconds: 32));

    expect(find.text('Flakes: 260'), findsOneWidget);
  });
}
