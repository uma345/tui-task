// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/app/mobility_app.dart';

import '../../../../fixtures/dashboard_fixture.dart';
import '../../../../fixtures/journey_form_fixture.dart';

void main() {
  testWidgets('swiping reveals destinations and tapping prefills the form', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 850);
    addTearDown(tester.view.reset);
    final cubit = fixtureDashboard();
    await tester.pumpWidget(
      MobilityApp(createDashboard: () => cubit, showTiles: false),
    );
    await tester.pumpAndSettle();

    final page = find.byType(PageView);
    await tester.ensureVisible(page);
    expect(
      find.bySemanticsLabel('Select Alder as destination'),
      findsOneWidget,
    );
    final card = find.bySemanticsLabel('Select Cedar as destination');
    expect(card.hitTestable(), findsNothing);
    await tester.drag(page, const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(card.hitTestable());
    await tester.pumpAndSettle();
    expect(cubit.state.destination, 'Cedar');
    expect(
      tester.widget<TextField>(cityField('Destination')).controller?.text,
      'Cedar',
    );

    final controller = tester.widget<PageView>(page).controller!;
    final currentPage = controller.page;
    expect(currentPage, greaterThan(0));
    cubit.selectDeparture('Alder');
    await cubit.search();
    await tester.pumpAndSettle();
    expect(cubit.state.journey?.totalPrice, 1200);
    expect(tester.widget<PageView>(page).controller?.page, currentPage);
  });
}
