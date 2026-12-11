import 'models.dart';

/// Municipios y alcaldías de cada zona del programa.
///
/// - CDMX: las 16 alcaldías.
/// - Valle de México (Edoméx): 18 municipios conurbados según la Secretaría
///   del Medio Ambiente del Estado de México (sma.edomex.gob.mx/hoynocircula).
/// - Toluca y Tianguistenco: artículo PRIMERO del acuerdo publicado en la
///   Gaceta del Gobierno del Estado de México el 30 de junio de 2025.
///
/// Elegir el municipio no geolocaliza al usuario: sólo ayuda a elegir la zona.
const zoneMunicipalities = <Region, List<String>>{
  Region.cdmx: [
    'Álvaro Obregón',
    'Azcapotzalco',
    'Benito Juárez',
    'Coyoacán',
    'Cuajimalpa de Morelos',
    'Cuauhtémoc',
    'Gustavo A. Madero',
    'Iztacalco',
    'Iztapalapa',
    'La Magdalena Contreras',
    'Miguel Hidalgo',
    'Milpa Alta',
    'Tláhuac',
    'Tlalpan',
    'Venustiano Carranza',
    'Xochimilco',
  ],
  Region.valleMexico: [
    'Atizapán de Zaragoza',
    'Chalco',
    'Chicoloapan',
    'Chimalhuacán',
    'Coacalco de Berriozábal',
    'Cuautitlán',
    'Cuautitlán Izcalli',
    'Ecatepec de Morelos',
    'Huixquilucan',
    'Ixtapaluca',
    'La Paz',
    'Naucalpan de Juárez',
    'Nezahualcóyotl',
    'Nicolás Romero',
    'Tecámac',
    'Tlalnepantla de Baz',
    'Tultitlán',
    'Valle de Chalco Solidaridad',
  ],
  Region.toluca: [
    'Almoloya de Juárez',
    'Calimaya',
    'Chapultepec',
    'Lerma',
    'Metepec',
    'Mexicaltzingo',
    'Ocoyoacac',
    'Otzolotepec',
    'Rayón',
    'San Antonio la Isla',
    'San Mateo Atenco',
    'Temoaya',
    'Tenango del Valle',
    'Toluca',
    'Xonacatlán',
    'Zinacantepec',
  ],
  Region.tianguistenco: [
    'Almoloya del Río',
    'Atizapán',
    'Capulhuac',
    'Texcalyacac',
    'Tianguistenco',
    'Xalatlaco',
  ],
};

/// Sin acentos ni mayúsculas, para buscar «tlalne» o «alvaro».
String foldText(String s) {
  const from = 'áéíóúüñÁÉÍÓÚÜÑ';
  const to = 'aeiouunAEIOUUN';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = from.indexOf(ch);
    b.write(i < 0 ? ch : to[i]);
  }
  return b.toString().toLowerCase().trim();
}

typedef ZoneMatch = ({Region region, String municipality});

/// Coincidencias por nombre de municipio; «Atizapán» aparece en dos zonas
/// (Atizapán de Zaragoza en el Valle de México y Atizapán en Tianguistenco).
List<ZoneMatch> searchMunicipalities(String query) {
  final q = foldText(query);
  return [
    for (final entry in zoneMunicipalities.entries)
      for (final m in entry.value)
        if (q.isEmpty || foldText(m).contains(q))
          (region: entry.key, municipality: m),
  ];
}

Region? regionOfMunicipality(String municipality) {
  for (final entry in zoneMunicipalities.entries) {
    if (entry.value.contains(municipality)) return entry.key;
  }
  return null;
}
