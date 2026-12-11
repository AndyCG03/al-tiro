import 'dart:convert';
import 'dart:io';

import 'package:al_tiro/domain/models.dart';
import 'package:al_tiro/domain/rules_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Los mismos vectores que prueba la API en TypeScript: si uno cambia, ambos deben cambiar.
void main() {
  final vectors =
      jsonDecode(File('test/engine_vectors.json').readAsStringSync())
          as Map<String, dynamic>;
  final rules =
      jsonDecode(File('assets/data/rules.json').readAsStringSync())
          as Map<String, dynamic>;
  final policy = RulePolicy.fromJson(
    Map<String, dynamic>.from(
      (rules['policies'] as List).firstWhere((p) => p['region'] == 'cdmx'),
    ),
  );
  final f = vectors['feed'] as Map<String, dynamic>;
  final items = (f['items'] as List)
      .map((n) => OfficialNotice.fromJson(Map<String, dynamic>.from(n)))
      .toList();
  final now = DateTime.parse(vectors['now']).toUtc();
  NoticeFeed feed(bool complete) => NoticeFeed(
    items: items,
    complete: complete,
    region: Region.cdmx,
    forDate: DateTime.parse(f['date']),
    checkedAt: DateTime.parse(f['checkedAt']).toUtc(),
    freshUntil: DateTime.parse(f['freshUntil']).toUtc(),
  );

  for (final c in (vectors['cases'] as List).cast<Map<String, dynamic>>()) {
    test(c['name'], () {
      final v = c['vehicle'] as Map<String, dynamic>;
      final vehicle = Vehicle(
        id: 'v',
        name: 'Auto',
        plate: v['plate'],
        modelYear: 2015,
        origin: v['issuer'],
        issuer: v['issuer'],
        hologram: Hologram.values.byName(v['hologram']),
        kind: VehicleKind.values.byName(v['kind'] ?? 'car'),
        validUntil: DateTime.parse(v['validUntil'] ?? '2027-06-30'),
      );
      final result = const RulesEngine().evaluate(
        vehicle: vehicle,
        date: DateTime.parse(c['date']),
        policy: policy,
        feed: feed(c['feedConfirmed'] != false),
        now: now,
      );
      final expected = c['expect'] as Map<String, dynamic>;
      expect(result.ordinary.name, expected['ordinary']);
      expect(result.reason, expected['reason']);
      expect(result.noticesConfirmed, expected['confirmed']);
      expect(
        result.windows.map((w) => [w.startMinute, w.endMinute, w.reason]),
        expected['windows'],
      );
    });
  }
}
