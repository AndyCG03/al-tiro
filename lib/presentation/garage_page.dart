import 'package:flutter/material.dart';

import '../application/app_controller.dart';
import '../l10n/app_text.dart';
import '../domain/models.dart';
import 'vehicle_form.dart';
import 'widgets.dart';
import 'brand_components.dart';
import 'vehicle_portrait.dart';
import 'documents_page.dart';
import 'maintenance_page.dart';

class GaragePage extends StatelessWidget {
  const GaragePage({super.key, required this.controller});
  final AppController controller;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandSectionHeader(t('cars'), t('yourCars')),
        if (controller.vehicles.isEmpty)
          EmptyGarage(add: () => openVehicleForm(c, controller)),
        ...controller.vehicles.map(
          (v) => Padding(
            key: ValueKey(v.id),
            padding: const EdgeInsets.only(bottom: 18),
            child: Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      VehiclePortrait(controller: controller, vehicle: v),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.name,
                              style: Theme.of(c).textTheme.titleLarge,
                            ),
                            Text('${v.modelYear} · ${t(v.kind.name)}'),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (action) async {
                          if (action == 'edit') {
                            openVehicleForm(c, controller, v);
                          } else if (action == 'removePhoto') {
                            final messenger = ScaffoldMessenger.of(c);
                            try {
                              await controller.removeVehiclePhoto(v.id);
                            } catch (_) {
                              if (c.mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(t('vehiclePhotoError')),
                                  ),
                                );
                              }
                            }
                          } else {
                            final remove = await showDialog<bool>(
                              context: c,
                              builder: (ctx) => AlertDialog(
                                title: Text(t('deleteCar')),
                                content: Text(t('deleteBody')),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: Text(t('cancel')),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: Text(t('delete')),
                                  ),
                                ],
                              ),
                            );
                            if (remove == true) {
                              controller.removeVehicle(v.id);
                            }
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(t('edit'))),
                          if (v.photoPath.isNotEmpty)
                            PopupMenuItem(
                              value: 'removePhoto',
                              child: Text(t('removeVehiclePhoto')),
                            ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(t('delete')),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const RoadDivider(),
                  Plate(v.plate),
                  const SizedBox(height: 12),
                  Text(
                    '${states[v.origin]} · ${t('hologram')}: ${holoLabel(c, v.hologram)}',
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${t('validUntil')}: ${v.validUntil == null ? '—' : dateKey(v.validUntil!)}',
                  ),
                  _ValidityStatus(v, controller.now),
                  if (v.lastVerified != null) ...[
                    const SizedBox(height: 5),
                    Text('${t('lastVerified')}: ${dateKey(v.lastVerified!)}'),
                  ],
                  _ProfileChips(v),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ActionTile(
                        icon: Icons.folder_open_outlined,
                        label: t(
                          'documentsCount',
                        ).replaceAll('{n}', '${v.documents.length}'),
                        onTap: () => openVehicleDocuments(c, controller, v.id),
                      ),
                      const SizedBox(width: 8),
                      _ActionTile(
                        icon: Icons.support_agent_outlined,
                        label: t('assistanceAndServices'),
                        onTap: () => _openAssistance(c, v),
                      ),
                      const SizedBox(width: 8),
                      _ActionTile(
                        icon: Icons.build_outlined,
                        label: t('maintenance'),
                        onTap: () => Navigator.of(c).push<void>(
                          MaterialPageRoute(
                            builder: (_) => MaintenancePage(
                              controller: controller,
                              vehicleId: v.id,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: controller.active?.id == v.id
                        ? Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Theme.of(c).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 20,
                                  color: Theme.of(c).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  t('activeCar'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Theme.of(
                                      c,
                                    ).colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : OutlinedButton.icon(
                            onPressed: () => controller.select(v.id),
                            icon: const Icon(Icons.circle_outlined, size: 20),
                            label: Text(t('selectCar')),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (controller.vehicles.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => openVehicleForm(c, controller),
              icon: const Icon(Icons.add),
              label: Text(t('addCar')),
            ),
          ),
      ],
    );
  }

  Future<void> _openAssistance(BuildContext c, Vehicle v) {
    final t = AppText.of(c);
    return showModalBottomSheet<void>(
      context: c,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheet) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('assistanceAndServices'),
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
            if (v.insurer.isNotEmpty)
              ListTile(title: Text(t('insurer')), subtitle: Text(v.insurer)),
            if (v.policyNumber.isNotEmpty)
              ListTile(
                title: Text(t('policyNumber')),
                subtitle: Text(v.policyNumber),
              ),
            if (v.assistancePhone.isNotEmpty)
              ListTile(
                title: Text(t('callAssistance')),
                subtitle: Text(v.assistancePhone),
                leading: const Icon(Icons.phone_outlined),
                onTap: () => openOfficial(
                  c,
                  Uri(
                    scheme: 'tel',
                    path: v.assistancePhone.replaceAll(RegExp(r'[ ()-]'), ''),
                  ).toString(),
                ),
              ),
            if (v.insurer.isEmpty &&
                v.policyNumber.isEmpty &&
                v.assistancePhone.isEmpty)
              TextButton(
                onPressed: () {
                  Navigator.of(sheet).pop();
                  openVehicleForm(c, controller, v);
                },
                child: Text(t('addAssistance')),
              ),
            if (v.origin == 'CDMX' || v.origin == 'MX') ...[
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: Text(t('verificationAppointment')),
                onTap: () => openOfficial(
                  c,
                  v.origin == 'CDMX'
                      ? 'https://citasverificentros.cdmx.gob.mx/'
                      : 'https://citaverificacion.edomex.gob.mx/RegistroCitas/registroVehiculoParticular?opcion=opcionesCita',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: Text(t('vehicleFees')),
                onTap: () => openOfficial(
                  c,
                  v.origin == 'CDMX'
                      ? 'https://data.finanzas.cdmx.gob.mx/consulta_adeudos'
                      : 'https://pagosytramites.edomex.gob.mx/controlv/Recaudacion/centro.jsp',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Estado de la vigencia en lenguaje claro: cuántos días faltan o cuánto
/// lleva vencida la constancia. Complementa la fecha cruda.
class _ValidityStatus extends StatelessWidget {
  const _ValidityStatus(this.vehicle, this.now);
  final Vehicle vehicle;
  final DateTime now;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c);
    final until = vehicle.validUntil;
    if (until == null && vehicle.hologram == Hologram.none) {
      return const SizedBox.shrink();
    }
    final days = until == null
        ? null
        : civilDate(until).difference(civilDate(now)).inDays;
    final (text, bad) = days == null
        ? (t('validNone'), true)
        : days < 0
        ? (t('validExpired').replaceAll('{n}', '${-days}'), true)
        : days == 0
        ? (t('validToday'), false)
        : (t('validOk').replaceAll('{n}', '$days'), false);
    final scheme = Theme.of(c).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Icon(
            bad ? Icons.error_outline : Icons.check_circle_outline,
            size: 18,
            color: bad ? scheme.error : scheme.primary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: bad ? scheme.error : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Datos que cambian las reglas (peso, refrigeración, placas federales y
/// exenciones), visibles sin abrir el formulario.
class _ProfileChips extends StatelessWidget {
  const _ProfileChips(this.v);
  final Vehicle v;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    final chips = <(IconData, String)>[
      if (v.kind == VehicleKind.cargo) ...[
        (
          Icons.local_shipping_outlined,
          t(v.cargoWeight == CargoWeight.heavy ? 'cargoHeavy' : 'cargoLight'),
        ),
        if (v.refrigeratedPerishables) (Icons.ac_unit, t('reefer')),
        if (v.federalPlates) (Icons.flag_outlined, t('federalPlates')),
      ],
      for (final e in v.exemptions) (Icons.verified_outlined, t('ex_${e.name}')),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final (icon, label) in chips)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 15, color: scheme.onSecondaryContainer),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) {
    final scheme = Theme.of(c).colorScheme;
    return Expanded(
      child: Material(
        color: scheme.surfaceContainerHighest.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: scheme.primary),
                  const SizedBox(height: 6),
                  // Una sola palabra larga se reduce en lugar de partirse.
                  if (!label.contains(' '))
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
