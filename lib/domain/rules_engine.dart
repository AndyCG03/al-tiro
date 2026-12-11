import 'models.dart';

/// Pure civil-date rules. No network, localization or device time-zone assumptions.
///
/// Fuentes (documentacion/BASE_NORMATIVA.md):
/// - CDMX: Gaceta 19 jun 2014 (Hoy No Circula) y Gaceta 28 may 2019 (PCAA).
/// - Toluca/Tianguistenco: Gaceta Edoméx 30 jun 2025.
/// - Valle de México (Edoméx): material oficial de sma.edomex.gob.mx.
/// - Contingencias: comunicados de la CAMe (avisos y [ContingencyDay]).
class RulesEngine {
  const RulesEngine();

  /// Horario general del programa: 05:00–22:00.
  static const dayStart = 300, dayEnd = 1320;

  /// Exenciones que, además del calendario, valen durante una contingencia
  /// (PCAA CDMX 2019, XII.1; Edoméx 2025, SEXTO).
  static const contingencyProof = {
    Exemption.disability,
    Exemption.schoolTransport,
    Exemption.funeral,
    Exemption.emergency,
    Exemption.autoregulation,
  };

  int digitFor(String plate, {required bool firstGroup}) {
    final groups = RegExp(r'\d+').allMatches(plate).toList();
    if (groups.isEmpty) {
      return 0;
    } // Letters-only plates: blue / even.
    final group = (firstGroup ? groups.first : groups.last).group(0)!;
    return int.parse(group[group.length - 1]);
  }

  /// Holograma con el que se compara un aviso de contingencia de la CAMe.
  ///
  /// Los comunicados aplican a quien no porta holograma, a placas foráneas y a
  /// placas sólo de letras «la misma restricción que a los vehículos que portan
  /// holograma 2» (se publica como `none` junto a `two`). Los hologramas 0 y 00
  /// vigentes cuentan «sin importar la entidad federativa». Motocicletas
  /// conservan su holograma capturado.
  Hologram contingencyHologram(Vehicle vehicle, {required bool recognized}) {
    final h = vehicle.hologram;
    if (vehicle.kind == VehicleKind.motorcycle || h == Hologram.exempt) {
      return h;
    }
    final lettersOnly = !RegExp(r'\d').hasMatch(vehicle.plate);
    if (lettersOnly || h == Hologram.none) return Hologram.none;
    if (h == Hologram.zero || h == Hologram.doubleZero) return h;
    return recognized ? h : Hologram.none;
  }

  CirculationResult evaluate({
    required Vehicle vehicle,
    required DateTime date,
    required RulePolicy policy,
    NoticeFeed feed = const NoticeFeed(),
    required DateTime now,
  }) {
    final d = civilDate(date);
    final confirmed = feed.isFresh(d, policy.region, now);
    final advisories = <String>[];
    String? contingencySource;
    CirculationResult result(
      Decision decision,
      String reason, [
      List<TimeWindow> windows = const [],
      List<OfficialNotice> notices = const [],
    ]) => CirculationResult(
      ordinary: decision,
      windows: windows,
      reason: reason,
      policy: policy,
      noticesConfirmed: confirmed,
      noticeTitles: notices.map((n) => n.title).toList(),
      notices: notices,
      advisories: List.unmodifiable(advisories),
      contingencySource: contingencySource,
    );
    if (!policy.enabled ||
        d.isBefore(policy.from) ||
        d.isAfter(policy.through)) {
      return result(Decision.review, 'policyReview');
    }
    if (vehicle.isPermit || vehicle.kind == VehicleKind.special) {
      return result(Decision.review, 'specialReview');
    }

    // Exenciones declaradas: sólo las que reconoce la zona; las demás piden
    // revisión en lugar de exentar (nunca se presume una exención).
    for (final e in Exemption.values) {
      if (!vehicle.exemptions.contains(e)) continue;
      if (!policy.exemptions.contains(e)) {
        return result(Decision.review, 'exemptionReview');
      }
      // PCAA XII.1: escolar y funerario, «con holograma de verificación
      // vigente»; sin vigencia se revisa como cualquier constancia.
      if ((e == Exemption.schoolTransport || e == Exemption.funeral) &&
          vehicle.hologram != Hologram.none &&
          (vehicle.validUntil == null ||
              d.isAfter(civilDate(vehicle.validUntil!)))) {
        return result(
          Decision.review,
          vehicle.validUntil == null ? 'missingValidity' : 'expiredVerification',
        );
      }
      if (contingencyProof.contains(e) ||
          e == Exemption.antique /* sólo Toluca/Tianguistenco, SEXTO X */ ) {
        advisories.add('${e.name}Proof');
        return result(Decision.allowed, '${e.name}Exempt');
      }
    }

    final taxi = vehicle.kind == VehicleKind.taxi;
    final cargo = vehicle.kind == VehicleKind.cargo;
    if (taxi && policy.taxiStartMinute == null) {
      return result(Decision.review, 'serviceReview');
    }
    if (cargo && !policy.cargoOrdinary) {
      return result(Decision.review, 'serviceReview');
    }

    final digit = digitFor(vehicle.plate, firstGroup: policy.firstNumericGroup);
    final recognized =
        policy.recognized.contains(vehicle.issuer) ||
        (policy.zeroOnly.contains(vehicle.issuer) &&
            [Hologram.doubleZero, Hologram.zero].contains(vehicle.hologram));
    final asHologram = contingencyHologram(vehicle, recognized: recognized);
    final notices = confirmed
        ? feed.items
              .where(
                (n) => n.matches(
                  vehicle,
                  d,
                  policy.region,
                  digit,
                  hologram: asHologram,
                ),
              )
              .toList()
        : <OfficialNotice>[];
    final contingency =
        confirmed &&
            feed.contingency != null &&
            feed.contingency!.region == policy.region &&
            dateKey(feed.contingency!.date) == dateKey(d)
        ? feed.contingency
        : null;
    final contingencyDay =
        contingency != null ||
        (confirmed &&
            feed.items.any(
              (n) =>
                  n.kind == 'restriction' &&
                  n.region == policy.region &&
                  !d.isBefore(civilDate(n.from)) &&
                  !d.isAfter(civilDate(n.until)),
            ));
    if (notices.any((n) => n.kind == 'suspension') &&
        notices.any((n) => n.kind == 'restriction')) {
      return result(Decision.review, 'conflictingNotices', [], notices);
    }
    if (notices.any((n) => n.kind == 'suspension')) {
      // Only a full-day suspension may clear the ordinary calendar automatically.
      if (notices.any((n) => n.startMinute != 0 || n.endMinute != 1440)) {
        return result(Decision.review, 'specialReview', [], notices);
      }
      return result(Decision.allowed, 'officialSuspension', [], notices);
    }

    // Ventanas extraordinarias según el tipo de vehículo.
    var extra = <TimeWindow>[];
    var cargoNeedsReview = false;
    if (cargo) {
      // Los incisos por holograma del comunicado son «de uso particular»; la
      // carga tiene su propio inciso (06:00–10:00, placa local y federal),
      // salvo perecederos en unidad refrigerada (PCAA XII.1).
      if (contingencyDay && !vehicle.refrigeratedPerishables) {
        if (contingency?.hasCargoWindow == true) {
          contingencySource = contingency!.sourceUrl;
          extra.add(
            TimeWindow(
              contingency.cargoStartMinute!,
              contingency.cargoEndMinute!,
              'cargoContingency',
            ),
          );
        } else {
          cargoNeedsReview = true;
        }
      }
      if (contingencyDay && vehicle.refrigeratedPerishables) {
        advisories.add('refrigeratedProof');
      }
      // El PCAA (XI) también enumera hologramas sin distinguir el uso: si un
      // aviso por holograma coincidiera, una persona debe confirmarlo.
      if (contingencyDay &&
          !vehicle.refrigeratedPerishables &&
          notices.any((n) => n.kind == 'restriction')) {
        cargoNeedsReview = true;
      }
    } else {
      final restrictions = notices.where((n) => n.kind == 'restriction');
      if (taxi) {
        // Inciso 7 del comunicado: taxis restringidos de 10:00 a 22:00.
        if (restrictions.isNotEmpty && contingency?.hasTaxiWindow != true) {
          return result(Decision.review, 'serviceReview', [], notices);
        }
        if (restrictions.isNotEmpty) contingencySource = contingency!.sourceUrl;
        extra = restrictions
            .map(
              (n) => TimeWindow(
                contingency!.taxiStartMinute!,
                contingency.taxiEndMinute!,
                'extraordinary',
              ),
            )
            .take(1)
            .toList();
      } else if (vehicle.kind == VehicleKind.motorcycle) {
        // Los incisos de Fase I son para autos particulares y unidades sin
        // holograma (antiguos, demostración, permisos); la restricción de
        // motocicletas es de Fase II (PCAA XI), que siempre se revisa a mano.
        if (contingencyDay) advisories.add('motorcycleContingency');
      } else {
        extra = restrictions
            .map(
              (n) => TimeWindow(n.startMinute, n.endMinute, 'extraordinary'),
            )
            .toList();
      }
    }
    final scoped = cargo || vehicle.kind == VehicleKind.motorcycle
        ? <OfficialNotice>[]
        : notices;

    if (vehicle.kind == VehicleKind.motorcycle) {
      return result(
        extra.isEmpty ? Decision.allowed : Decision.restricted,
        'motorcycleExempt',
        extra,
        scoped,
      );
    }
    if (vehicle.hologram != Hologram.none &&
        (vehicle.validUntil == null ||
            d.isAfter(civilDate(vehicle.validUntil!)))) {
      // Distinguir tres situaciones para poder explicarlas al usuario:
      // sin vigencia capturada, constancia ya vencida hoy, o vencimiento
      // futuro anterior a la fecha consultada.
      final reason = vehicle.validUntil == null
          ? 'missingValidity'
          : civilDate(vehicle.validUntil!).isBefore(civilDate(now))
          ? 'expiredVerification'
          : 'validityEnds';
      return result(Decision.review, reason, extra, scoped);
    }
    final foreign = vehicle.hologram == Hologram.none || !recognized;
    if (foreign && (policy.foreignReview || taxi)) {
      return result(Decision.review, 'foreignReview', extra, scoped);
    }
    if (cargo && vehicle.federalPlates) {
      // Placas federales: el calendario ordinario no las trata expresamente;
      // la ventana de contingencia sí (placa «local y federal»).
      return result(Decision.review, 'federalCargoReview', extra, scoped);
    }
    if (cargo &&
        vehicle.cargoWeight == CargoWeight.heavy &&
        policy.region == Region.cdmx) {
      advisories.add('heavyCargoRoutes');
    }
    if (!foreign &&
        [
          Hologram.zero,
          Hologram.doubleZero,
          Hologram.exempt,
        ].contains(vehicle.hologram)) {
      if (cargoNeedsReview) {
        return result(Decision.review, 'cargoContingencyReview', extra);
      }
      return result(
        extra.isEmpty ? Decision.allowed : Decision.restricted,
        cargo && extra.isNotEmpty ? 'cargoContingency' : 'hologramExempt',
        extra,
        scoped,
      );
    }

    // Calendario ordinario. Taxis: desde la hora de su zona (Edoméx: 10:00) y,
    // en días de contingencia en CDMX, pueden circular de 5:00 a 10:00
    // (PCAA XII.1).
    var start = taxi ? policy.taxiStartMinute! : dayStart;
    if (taxi && contingencyDay) {
      start = start < (contingency?.taxiStartMinute ?? 600)
          ? (contingency?.taxiStartMinute ?? 600)
          : start;
    }
    final windows = <TimeWindow>[...extra];
    var reason = 'ordinaryAllowed';
    if (policy.weekdays[d.weekday]?.contains(digit) == true) {
      windows.add(TimeWindow(start, dayEnd, 'weekday'));
      reason = 'weekday';
    }
    if (d.weekday == DateTime.saturday) {
      final ordinal = ((d.day - 1) ~/ 7) + 1;
      final lettersOnly = !RegExp(r'\d').hasMatch(vehicle.plate);
      if (foreign ||
          vehicle.hologram == Hologram.two ||
          (lettersOnly && policy.lettersOnlyEverySaturday)) {
        windows.add(TimeWindow(start, dayEnd, 'everySaturday'));
        reason = 'everySaturday';
      } else if (ordinal == 5 && policy.fifthSaturdayReview) {
        return result(Decision.review, 'fifthSaturdayReview', extra, scoped);
      } else if (ordinal < 5 && (digit.isOdd == ordinal.isOdd)) {
        windows.add(TimeWindow(start, dayEnd, 'alternateSaturday'));
        reason = 'alternateSaturday';
      }
    }
    if (foreign &&
        d.weekday <= DateTime.friday &&
        !windows.any((w) => w.startMinute <= 300 && w.endMinute >= 660)) {
      windows.add(const TimeWindow(300, 660, 'foreignMorning'));
      reason = 'foreignMorning';
    }
    windows.sort(
      (a, b) => a.startMinute != b.startMinute
          ? a.startMinute.compareTo(b.startMinute)
          : a.endMinute != b.endMinute
          ? a.endMinute.compareTo(b.endMinute)
          : a.reason.compareTo(b.reason),
    );
    if (cargoNeedsReview) {
      return result(Decision.review, 'cargoContingencyReview', windows);
    }
    return result(
      windows.isEmpty ? Decision.allowed : Decision.restricted,
      extra.isNotEmpty
          ? (cargo ? 'cargoContingency' : 'extraordinary')
          : reason,
      windows,
      scoped,
    );
  }
}
