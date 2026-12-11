import 'package:al_tiro/app.dart';
import 'package:al_tiro/application/app_controller.dart';
import 'package:al_tiro/data/repositories.dart';
import 'package:al_tiro/domain/models.dart';
import 'package:al_tiro/presentation/vehicle_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;

/// El formulario debe evitar errores de captura antes de que cambien el cálculo.
Future<void> reveal(WidgetTester tester, Finder target) async {
  final list = find
      .descendant(
        of: find.byKey(const Key('vehicle-form-list')),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(target, 200, scrollable: list);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tz_data.initializeTimeZones();
    await initializeDateFormatting('es');
  });

  Future<AppController> open(WidgetTester tester, {Region? region}) async {
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final a = AppController(BundledRepository());
    await tester.runAsync(() => a.initialize());
    await tester.runAsync(() => a.saveProfile('Ana'));
    await tester.runAsync(() => a.finishTutorial());
    await tester.runAsync(
      () => a.saveVehicle(
        Vehicle(
          id: 'v1',
          name: 'Mío',
          plate: 'A26-BCD',
          modelYear: 2016,
          origin: 'CDMX',
          issuer: 'CDMX',
          hologram: Hologram.one,
          kind: VehicleKind.car,
          validUntil: DateTime(2027, 6, 30),
        ),
      ),
    );
    if (region != null) await tester.runAsync(() => a.setRegion(region));
    await tester.pumpWidget(AlTiroApp(controller: a));
    await tester.pumpAndSettle();
    openVehicleForm(tester.element(find.byType(Scaffold).first), a);
    await tester.pumpAndSettle();
    return a;
  }

  testWidgets('a duplicated plate is rejected (ignoring dashes and case)', (
    tester,
  ) async {
    await open(tester);
    await reveal(tester, find.widgetWithText(TextFormField, 'Placa'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Placa'),
      'a26 bcd',
    );
    await reveal(tester, find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Ya tienes otro vehículo con esta placa.'), findsOneWidget);
  });

  testWidgets('taxi in Valle de México warns that it will need confirmation', (
    tester,
  ) async {
    await open(tester, region: Region.valleMexico);
    await tester.tap(find.text('Taxi'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('no hay una regla revisada para taxis'),
      findsOneWidget,
    );
  });

  testWidgets('an exemption the zone does not provide is flagged', (
    tester,
  ) async {
    await open(tester);
    await reveal(tester, find.text('Exenciones'));
    await tester.tap(find.text('Exenciones'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Placas de auto antiguo'));
    await tester.tap(find.text('Placas de auto antiguo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No prevista en Ciudad de México'), findsOneWidget);
  });

  testWidgets('choosing and leaving the reefer artwork keeps cargo data honest', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Carga'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Refrigerado'));
    await tester.tap(find.text('Refrigerado'));
    await tester.pumpAndSettle();
    final toggle = find.descendant(
      of: find.widgetWithText(
        SwitchListTile,
        'Transporta perecederos en unidad refrigerada',
      ),
      matching: find.byType(Switch),
    );
    await reveal(tester, toggle);
    expect(tester.widget<Switch>(toggle).value, isTrue);
    await reveal(tester, find.text('Caja seca'));
    await tester.tap(find.text('Caja seca'));
    await tester.pumpAndSettle();
    await reveal(tester, toggle);
    expect(tester.widget<Switch>(toggle).value, isFalse);
  });
}
