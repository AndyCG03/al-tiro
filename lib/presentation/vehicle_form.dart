import 'package:flutter/material.dart';

import '../application/app_controller.dart';
import '../domain/models.dart';
import '../l10n/app_text.dart';
import 'widgets.dart';
import 'vehicle_art.dart';
import 'hologram_guide.dart';

const states = <String, String>{
  'CDMX': 'Ciudad de México',
  'MX': 'Estado de México',
  'AGU': 'Aguascalientes',
  'BC': 'Baja California',
  'BCS': 'Baja California Sur',
  'CAM': 'Campeche',
  'CHIS': 'Chiapas',
  'CHIH': 'Chihuahua',
  'COAH': 'Coahuila',
  'COL': 'Colima',
  'DGO': 'Durango',
  'GTO': 'Guanajuato',
  'GRO': 'Guerrero',
  'HGO': 'Hidalgo',
  'JAL': 'Jalisco',
  'MIC': 'Michoacán',
  'MOR': 'Morelos',
  'NAY': 'Nayarit',
  'NL': 'Nuevo León',
  'OAX': 'Oaxaca',
  'PUE': 'Puebla',
  'QRO': 'Querétaro',
  'QROO': 'Quintana Roo',
  'SLP': 'San Luis Potosí',
  'SIN': 'Sinaloa',
  'SON': 'Sonora',
  'TAB': 'Tabasco',
  'TAM': 'Tamaulipas',
  'TLAX': 'Tlaxcala',
  'VER': 'Veracruz',
  'YUC': 'Yucatán',
  'ZAC': 'Zacatecas',
  'OTHER': 'Otra entidad / extranjero',
};

Future<void> openVehicleForm(
  BuildContext c,
  AppController a, [
  Vehicle? vehicle,
]) => Navigator.of(c).push<void>(
  MaterialPageRoute(
    builder: (_) => VehicleForm(controller: a, vehicle: vehicle),
  ),
);

class VehicleForm extends StatefulWidget {
  const VehicleForm({super.key, required this.controller, this.vehicle});
  final AppController controller;
  final Vehicle? vehicle;
  @override
  State<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.vehicle?.name ?? '');
  late String _insurer = widget.vehicle?.insurer ?? '';
  late String _policyNumber = widget.vehicle?.policyNumber ?? '';
  late String _assistancePhone = widget.vehicle?.assistancePhone ?? '';
  late final _plate = TextEditingController(text: widget.vehicle?.plate ?? '');
  late final _year = TextEditingController(
    text: widget.vehicle?.modelYear.toString() ?? '',
  );
  late String origin = widget.vehicle?.origin ?? 'CDMX',
      issuer = widget.vehicle?.issuer ?? 'CDMX';
  late Hologram hologram = widget.vehicle?.hologram ?? Hologram.one;
  late VehicleKind kind = widget.vehicle?.kind ?? VehicleKind.car;
  late VehicleAppearance appearance =
      widget.vehicle?.displayAppearance ?? VehicleAppearance.hatchback;
  late DateTime? validUntil = widget.vehicle?.validUntil,
      lastVerified = widget.vehicle?.lastVerified;
  late bool permit = widget.vehicle?.isPermit ?? false;
  late CargoWeight cargoWeight =
      widget.vehicle?.cargoWeight ?? CargoWeight.light;
  late bool refrigerated = widget.vehicle?.refrigeratedPerishables ?? false,
      federal = widget.vehicle?.federalPlates ?? false;
  late Set<Exemption> exemptions = {...?widget.vehicle?.exemptions};

  /// Aviso cuando la zona elegida no tiene regla revisada para el tipo.
  String? _zoneWarning(AppText t) {
    final policy = widget.controller.snapshot?.policy;
    if (policy == null) return null;
    final zone = t(regionKey(widget.controller.region));
    if (kind == VehicleKind.taxi && policy.taxiStartMinute == null) {
      return t('zoneTaxiReview').replaceAll('{zone}', zone);
    }
    if (kind == VehicleKind.cargo && !policy.cargoOrdinary) {
      return t('zoneCargoReview').replaceAll('{zone}', zone);
    }
    return null;
  }

  void setKind(VehicleKind value) => setState(() {
    kind = value;
    final allowed = appearancesByKind[value]!;
    if (!allowed.contains(appearance)) appearance = allowed.first;
  });
  bool saving = false, dateError = false;
  String? dateProblem;

  /// Aviso no bloqueante: SEDEMA indica 2 años de exención para 00 y 6 meses
  /// para 0; una vigencia mucho mayor suele ser un error de captura.
  bool get validityLooksLong {
    if (validUntil == null || lastVerified == null) {
      return false;
    }
    final months = switch (hologram) {
      Hologram.doubleZero => 24,
      Hologram.zero => 6,
      _ => null,
    };
    if (months == null) {
      return false;
    }
    final limit = DateTime(
      lastVerified!.year,
      lastVerified!.month + months,
      lastVerified!.day + 31,
    );
    return validUntil!.isAfter(limit);
  }

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> pickDate(bool expiry) async {
    final today = civilDate(widget.controller.now);
    final chosen = await showDatePicker(
      context: context,
      initialDate: (expiry ? validUntil : lastVerified) ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (chosen != null && mounted) {
      setState(() {
        if (expiry) {
          validUntil = chosen;
          dateError = false;
        } else {
          lastVerified = chosen;
        }
      });
    }
  }

  Future<void> save() async {
    final needsDate =
        !permit &&
        [VehicleKind.car, VehicleKind.taxi, VehicleKind.cargo].contains(kind) &&
        hologram != Hologram.none;
    setState(() => dateError = needsDate && validUntil == null);
    final today = civilDate(widget.controller.now);
    final t = AppText.of(context);
    String? problem;
    if (lastVerified != null && lastVerified!.isAfter(today)) {
      problem = t('lastVerifiedFuture');
    } else if (validUntil != null &&
        lastVerified != null &&
        validUntil!.isBefore(lastVerified!)) {
      problem = t('validityBeforeVerified');
    }
    setState(() => dateProblem = problem);
    if (!_form.currentState!.validate() || dateError || problem != null) {
      return;
    }
    setState(() => saving = true);
    final vehicle = Vehicle(
      id:
          widget.vehicle?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      plate: _plate.text.trim().toUpperCase(),
      modelYear: int.parse(_year.text),
      origin: origin,
      issuer: issuer,
      hologram: hologram,
      kind: kind,
      appearance: appearance,
      validUntil: validUntil,
      lastVerified: lastVerified,
      isPermit: permit,
      insurer: _insurer.trim(),
      policyNumber: _policyNumber.trim(),
      assistancePhone: _assistancePhone.trim(),
      cargoWeight: cargoWeight,
      refrigeratedPerishables: kind == VehicleKind.cargo && refrigerated,
      federalPlates: kind == VehicleKind.cargo && federal,
      exemptions: exemptions,
    );
    await widget.controller.saveVehicle(vehicle);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c);
    Widget field(Widget child) =>
        Padding(padding: const EdgeInsets.only(bottom: 18), child: child);
    return Scaffold(
      appBar: AppBar(title: const BrandMark(size: 54), toolbarHeight: 72),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: ListView(
                key: const Key('vehicle-form-list'),
                padding: const EdgeInsets.all(24),
                children: [
                  PageHeading(
                    t(widget.vehicle == null ? 'carForm' : 'editCar'),
                    t('formBody'),
                  ),
                  VehicleKindPicker(value: kind, onChanged: setKind),
                  if (_zoneWarning(t) case final warning?)
                    _Notice(warning),
                  const SizedBox(height: 22),
                  if (appearancesByKind[kind]!.length > 1) ...[
                    VehicleArtPicker(
                      value: appearance,
                      options: appearancesByKind[kind]!,
                      onChanged: (v) => setState(() {
                        final was = appearance == VehicleAppearance.reefer;
                        appearance = v;
                        if (kind == VehicleKind.cargo) {
                          if (v == VehicleAppearance.reefer) {
                            refrigerated = true;
                          } else if (was) {
                            refrigerated = false;
                          }
                        }
                      }),
                    ),
                    const SizedBox(height: 22),
                  ],
                  if (kind == VehicleKind.cargo) ...[
                    _CargoDetails(
                      weight: cargoWeight,
                      refrigerated: refrigerated,
                      federal: federal,
                      onWeight: (w) => setState(() => cargoWeight = w),
                      onRefrigerated: (v) => setState(() => refrigerated = v),
                      onFederal: (v) => setState(() => federal = v),
                    ),
                    const SizedBox(height: 22),
                  ],
                  field(
                    TextFormField(
                      controller: _name,
                      maxLength: 35,
                      decoration: InputDecoration(
                        labelText: t('name'),
                        counterText: '',
                        prefixIcon: const Icon(Icons.drive_eta_outlined),
                      ),
                      validator: (s) =>
                          s == null || s.trim().isEmpty ? t('required') : null,
                    ),
                  ),
                  field(
                    TextFormField(
                      controller: _plate,
                      maxLength: 12,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: t('plate'),
                        helperText: t('sample'),
                        counterText: '',
                      ),
                      validator: (s) {
                        final plate = (s ?? '').trim().toUpperCase();
                        if (plate.isEmpty) return t('required');
                        if (plate.length < 2 ||
                            !RegExp(r'^[A-Z0-9 -]+$').hasMatch(plate)) {
                          return t('invalidPlate');
                        }
                        // Misma placa en otro vehículo: casi siempre un duplicado.
                        String norm(String p) =>
                            p.toUpperCase().replaceAll(RegExp(r'[ -]'), '');
                        final dup = widget.controller.vehicles.any(
                          (v) =>
                              v.id != widget.vehicle?.id &&
                              norm(v.plate) == norm(plate),
                        );
                        return dup ? t('duplicatePlate') : null;
                      },
                    ),
                  ),
                  field(
                    TextFormField(
                      controller: _year,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      decoration: InputDecoration(
                        labelText: t('model'),
                        counterText: '',
                      ),
                      validator: (s) {
                        final n = int.tryParse(s ?? '');
                        return n == null ||
                                n < 1900 ||
                                n > widget.controller.now.year + 1
                            ? t('invalidYear')
                            : null;
                      },
                    ),
                  ),
                  field(
                    DropdownButtonFormField<String>(
                      initialValue: origin,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: t('origin')),
                      items: states.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(
                                e.key == 'OTHER' ? t('allStates') : e.value,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (s) => setState(() => origin = s!),
                    ),
                  ),
                  field(
                    DropdownButtonFormField<String>(
                      initialValue: issuer,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: t('issuer'),
                        helperText: t('issuerInfo'),
                        helperMaxLines: 3,
                      ),
                      items: states.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(
                                e.key == 'OTHER' ? t('allStates') : e.value,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (s) => setState(() => issuer = s!),
                    ),
                  ),
                  Text(t('hologram'), style: Theme.of(c).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  const SizedBox(height: 12),
                  HologramPicker(
                    value: hologram,
                    onChanged: (h) => setState(() => hologram = h),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => openHologramGuide(
                        c,
                        onSelected: (h) => setState(() => hologram = h),
                      ),
                      icon: const Icon(Icons.auto_stories_outlined, size: 18),
                      label: Text(t('viewGuide')),
                    ),
                  ),
                  field(
                    OutlinedButton.icon(
                      onPressed: () => pickDate(true),
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        '${t('validUntil')}: ${validUntil == null ? t('chooseDate') : dateKey(validUntil!)}',
                      ),
                    ),
                  ),
                  if (dateError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        t('validityRequired'),
                        style: TextStyle(color: Theme.of(c).colorScheme.error),
                      ),
                    ),
                  if (validUntil != null &&
                      civilDate(
                        validUntil!,
                      ).isBefore(civilDate(widget.controller.now)))
                    _Notice(t('validityExpiredHint')),
                  _HelpText(t('validUntilHelp')),
                  field(
                    OutlinedButton.icon(
                      onPressed: () => pickDate(false),
                      icon: const Icon(Icons.history),
                      label: Text(
                        '${t('lastVerified')}: ${lastVerified == null ? '—' : dateKey(lastVerified!)}',
                      ),
                    ),
                  ),
                  _HelpText(t('lastVerifiedHelp')),
                  if (dateProblem != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        dateProblem!,
                        style: TextStyle(color: Theme.of(c).colorScheme.error),
                      ),
                    ),
                  if (validityLooksLong)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        t('validityLongHint'),
                        style: TextStyle(
                          color: Theme.of(c).colorScheme.tertiary,
                        ),
                      ),
                    ),
                  if (widget.vehicle != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(t('docsVerificationTip')),
                    ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t('permit')),
                    value: permit,
                    onChanged: (v) => setState(() => permit = v),
                  ),
                  const SizedBox(height: 8),
                  _ExemptionsPicker(
                    zoneExemptions: widget.controller.snapshot?.policy.exemptions,
                    zoneName: t(regionKey(widget.controller.region)),
                    value: exemptions,
                    onChanged: (v) => setState(() => exemptions = v),
                  ),
                  const SizedBox(height: 8),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    maintainState: true,
                    initiallyExpanded:
                        _insurer.isNotEmpty ||
                        _assistancePhone.isNotEmpty ||
                        _policyNumber.isNotEmpty,
                    title: Text(t('vehicleAssistance')),
                    children: [
                      field(
                        TextFormField(
                          initialValue: _insurer,
                          maxLength: 80,
                          decoration: InputDecoration(labelText: t('insurer')),
                          onChanged: (value) => _insurer = value,
                        ),
                      ),
                      field(
                        TextFormField(
                          initialValue: _policyNumber,
                          maxLength: 80,
                          decoration: InputDecoration(
                            labelText: t('policyNumber'),
                          ),
                          onChanged: (value) => _policyNumber = value,
                        ),
                      ),
                      field(
                        TextFormField(
                          initialValue: _assistancePhone,
                          maxLength: 25,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: t('assistancePhone'),
                          ),
                          onChanged: (value) => _assistancePhone = value,
                          validator: (value) {
                            final phone = (value ?? '').replaceAll(
                              RegExp(r'[ ()-]'),
                              '',
                            );
                            return phone.isEmpty ||
                                    RegExp(r'^\+?\d{7,15}$').hasMatch(phone)
                                ? null
                                : t('invalidAssistancePhone');
                          },
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: saving ? null : save,
                    icon: const Icon(Icons.check),
                    label: Text(t('save')),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpText extends StatelessWidget {
  const _HelpText(this.text);
  final String text;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        color: Theme.of(c).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class _CargoDetails extends StatelessWidget {
  const _CargoDetails({
    required this.weight,
    required this.refrigerated,
    required this.federal,
    required this.onWeight,
    required this.onRefrigerated,
    required this.onFederal,
  });
  final CargoWeight weight;
  final bool refrigerated, federal;
  final ValueChanged<CargoWeight> onWeight;
  final ValueChanged<bool> onRefrigerated, onFederal;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('cargoDetails'), style: Theme.of(c).textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<CargoWeight>(
              segments: [
                ButtonSegment(
                  value: CargoWeight.light,
                  label: Text(t('cargoLight')),
                  icon: const Icon(Icons.local_shipping_outlined),
                ),
                ButtonSegment(
                  value: CargoWeight.heavy,
                  label: Text(t('cargoHeavy')),
                  icon: const Icon(Icons.fire_truck_outlined),
                ),
              ],
              selected: {weight},
              onSelectionChanged: (v) => onWeight(v.first),
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.ac_unit),
            title: Text(t('refrigeratedPerishables')),
            subtitle: Text(t('refrigeratedHelp')),
            isThreeLine: true,
            value: refrigerated,
            onChanged: onRefrigerated,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.flag_outlined),
            title: Text(t('federalPlates')),
            subtitle: Text(t('federalHelp')),
            value: federal,
            onChanged: onFederal,
          ),
        ],
      ),
    );
  }
}

const _exemptionIcons = <Exemption, IconData>{
  Exemption.disability: Icons.accessible_forward,
  Exemption.autoregulation: Icons.eco_outlined,
  Exemption.schoolTransport: Icons.school_outlined,
  Exemption.funeral: Icons.local_florist_outlined,
  Exemption.emergency: Icons.emergency_outlined,
  Exemption.antique: Icons.history_edu_outlined,
};

class _ExemptionsPicker extends StatelessWidget {
  const _ExemptionsPicker({
    required this.value,
    required this.onChanged,
    required this.zoneExemptions,
    required this.zoneName,
  });
  final Set<Exemption>? zoneExemptions;
  final String zoneName;
  final Set<Exemption> value;
  final ValueChanged<Set<Exemption>> onChanged;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: value.isNotEmpty,
      title: Text(t('exemptionsTitle')),
      subtitle: Text(
        value.isEmpty
            ? t('exemptionsBody')
            : value.map((e) => t('ex_${e.name}')).join(' · '),
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      childrenPadding: const EdgeInsets.only(bottom: 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in Exemption.values)
              FilterChip(
                avatar: Icon(_exemptionIcons[e], size: 18),
                label: Text(t('ex_${e.name}')),
                selected: value.contains(e),
                onSelected: (on) =>
                    onChanged(on ? {...value, e} : ({...value}..remove(e))),
              ),
          ],
        ),
        for (final e in value)
          if (zoneExemptions != null && !zoneExemptions!.contains(e))
            _Notice(
              '${t('ex_${e.name}')}: ${t('exemptionNotInZone').replaceAll('{zone}', zoneName)}',
            ),
      ],
    );
  }
}

/// Aviso en línea, no bloqueante, para prevenir errores de captura.
class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;
  @override
  Widget build(BuildContext c) {
    final scheme = Theme.of(c).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 18, color: scheme.tertiary),
            const SizedBox(width: 8),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
