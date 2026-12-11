import 'package:flutter/material.dart';

import '../domain/models.dart';
import '../l10n/app_text.dart';

String vehicleAsset(VehicleAppearance appearance) => switch (appearance) {
  VehicleAppearance.hatchback => 'assets/images/carro_sidarta.png',
  _ => 'assets/images/vehicle_${appearance.name}.png',
};

class VehicleArt extends StatelessWidget {
  const VehicleArt(
    this.appearance, {
    super.key,
    this.width = 104,
    this.height = 68,
  });
  final VehicleAppearance appearance;
  final double width, height;
  @override
  Widget build(BuildContext c) => Container(
    width: width,
    height: height,
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Image.asset(
      vehicleAsset(appearance),
      fit: BoxFit.contain,
      semanticLabel: AppText.of(c)(appearance.name),
    ),
  );
}

class VehicleArtPicker extends StatelessWidget {
  const VehicleArtPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.options = VehicleAppearance.values,
  });
  final VehicleAppearance value;
  final ValueChanged<VehicleAppearance> onChanged;

  /// Ilustraciones que corresponden al tipo de vehículo elegido.
  final List<VehicleAppearance> options;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t('vehicleAppearance'), style: Theme.of(c).textTheme.titleMedium),
        const SizedBox(height: 5),
        Text(
          t('appearanceBody'),
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 126,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: options.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (c, i) {
              final item = options[i],
                  selected = item == value;
              return Semantics(
                selected: selected,
                button: true,
                label: t(item.name),
                child: Material(
                  color: selected ? scheme.primaryContainer : scheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: () => onChanged(item),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 112,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? scheme.primary
                              : scheme.outlineVariant,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          ExcludeSemantics(
                            child: VehicleArt(item, width: 94, height: 68),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (selected) ...[
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 14,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Flexible(
                                child: Text(
                                  t(item.name),
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Ilustración representativa de cada tipo de vehículo.
VehicleAppearance kindArt(VehicleKind kind) => switch (kind) {
  VehicleKind.car => VehicleAppearance.hatchback,
  VehicleKind.motorcycle => VehicleAppearance.moto,
  VehicleKind.taxi => VehicleAppearance.taxi,
  VehicleKind.cargo => VehicleAppearance.truck,
  VehicleKind.special => VehicleAppearance.van,
};

String kindHint(VehicleKind kind) => switch (kind) {
  VehicleKind.car => 'kindCarHint',
  VehicleKind.motorcycle => 'kindMotoHint',
  VehicleKind.taxi => 'kindTaxiHint',
  VehicleKind.cargo => 'kindCargoHint',
  VehicleKind.special => 'kindSpecialHint',
};

/// Selector del tipo de vehículo: tarjetas grandes con ilustración y la regla
/// que cambia, para que el usuario entienda por qué importa.
class VehicleKindPicker extends StatelessWidget {
  const VehicleKindPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final VehicleKind value;
  final ValueChanged<VehicleKind> onChanged;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t('kindTitle'), style: Theme.of(c).textTheme.titleMedium),
        const SizedBox(height: 5),
        Text(t('kindBody'), style: TextStyle(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (c, box) {
            final columns = box.maxWidth >= 520 ? 3 : 2;
            final width = (box.maxWidth - (columns - 1) * 10) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final kind in VehicleKind.values)
                  _KindCard(
                    kind: kind,
                    width: width,
                    selected: kind == value,
                    onTap: () => onChanged(kind),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _KindCard extends StatelessWidget {
  const _KindCard({
    required this.kind,
    required this.width,
    required this.selected,
    required this.onTap,
  });
  final VehicleKind kind;
  final double width;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) {
    final t = AppText.of(c), scheme = Theme.of(c).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: '${t(kind.name)}. ${t(kindHint(kind))}',
      child: SizedBox(
        width: width,
        child: Material(
          color: selected ? scheme.primaryContainer : scheme.surface,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              constraints: const BoxConstraints(minHeight: 150),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: kind == VehicleKind.special
                              ? Container(
                                  height: 62,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.assignment_outlined,
                                    size: 38,
                                    color: Color(0xFF171717),
                                  ),
                                )
                              : VehicleArt(
                                  kindArt(kind),
                                  width: double.infinity,
                                  height: 62,
                                ),
                        ),
                        if (selected)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: scheme.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t(kind.name),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      t(kindHint(kind)),
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
