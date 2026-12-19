import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staggered_ui/staggered_ui.dart';

void main() {
  testWidgets('StaggeredGrid builds cells and settles its animation',
      (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: StaggeredGrid(
          itemCount: 4,
          stagger: const StaggerCurve(
            itemDuration: Duration(milliseconds: 100),
            staggerDelay: Duration(milliseconds: 50),
          ),
          itemBuilder: (context, index) => Text('cell $index'),
        ),
      ),
    );

    expect(find.text('cell 0'), findsOneWidget);
    expect(find.text('cell 3'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
