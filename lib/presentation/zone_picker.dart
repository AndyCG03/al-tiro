import 'package:flutter/material.dart';

import '../application/app_controller.dart';
import '../domain/models.dart';
import '../domain/zones.dart';
import '../l10n/app_text.dart';
import 'widgets.dart';

/// Botón de zona para Inicio: muestra la zona y el municipio elegidos y abre
/// el buscador por alcaldía o municipio.
class ZoneButton extends StatelessWidget {
  const ZoneButton(this.controller, {super.key});
  final AppController controller;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    final place = controller.municipality.isEmpty
        ? t(regionKey(controller.region))
        : '${controller.municipality} · ${t(regionKey(controller.region))}';
    return Semantics(
      button: true,
      label: '${t('where')}: $place. ${t('zoneChange')}',
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openZonePicker(c, controller),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('where'),
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          place,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.unfold_more),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> openZonePicker(BuildContext c, AppController controller) =>
    showModalBottomSheet<void>(
      context: c,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: .88,
        child: _ZoneSheet(controller),
      ),
    );

class _ZoneSheet extends StatefulWidget {
  const _ZoneSheet(this.controller);
  final AppController controller;
  @override
  State<_ZoneSheet> createState() => _ZoneSheetState();
}

class _ZoneSheetState extends State<_ZoneSheet> {
  String query = '';

  void choose(Region region, [String? municipality]) {
    widget.controller.setRegion(region, municipality: municipality);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    final matches = searchMunicipalities(query);
    final grouped = <Region, List<String>>{};
    for (final m in matches) {
      grouped.putIfAbsent(m.region, () => []).add(m.municipality);
    }
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(c).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('zoneTitle'), style: Theme.of(c).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(t('zoneHelp'), style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 14),
          TextField(
            autofocus: false,
            decoration: InputDecoration(
              labelText: t('zoneSearch'),
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: matches.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Text(t('zoneNotFound')),
                  )
                : ListView(
                    children: [
                      for (final region in Region.values)
                        if (grouped[region] case final list?) ...[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              region == widget.controller.region
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: scheme.primary,
                            ),
                            title: Text(
                              t(regionKey(region)),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(
                              '${zoneMunicipalities[region]!.length} ${t('zoneMunicipalities')}',
                            ),
                            onTap: () => choose(region),
                          ),
                          for (final m in list)
                            ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.only(left: 40),
                              title: Text(m),
                              trailing:
                                  m == widget.controller.municipality &&
                                      region == widget.controller.region
                                  ? Icon(Icons.check, color: scheme.primary)
                                  : null,
                              onTap: () => choose(region, m),
                            ),
                          const Divider(),
                        ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
