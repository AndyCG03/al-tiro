# Base normativa y cobertura

Revisión de fuentes: 22 de octubre de 2026. Esta primera versión es una implementación de referencia con alcance explícito; no constituye una certificación de cumplimiento de todas las disposiciones mexicanas.

## Fuentes primarias consultadas

1. **Gaceta Oficial del Distrito Federal, 19 junio 2014, No. 1882.** Decreto del Programa Hoy No Circula, apartados IV–XI, páginas 8–11. [Documento oficial](https://data.consejeria.cdmx.gob.mx/portal_old/uploads/gacetas/1906201421236d2801b.pdf). Copia en `fuentes/cdmx_2014-06-19.pdf`.
2. **Gaceta del Gobierno del Estado de México, 30 junio 2025**, acuerdo para las zonas metropolitanas del Valle de Toluca y Santiago Tianguistenco, artículos PRIMERO–SEXTO y OCTAVO, páginas 80–82. [Documento oficial](https://legislacion.edomex.gob.mx/sites/legislacion.edomex.gob.mx/files/files/pdf/gct/2025/junio/jun301/jun301c.pdf). Copia en `fuentes/edomex_2025-06-30.pdf`.
3. **Gaceta Oficial de la Ciudad de México, 1 de julio de 2026, No. 1892**, programa de verificación del segundo semestre. [Documento oficial](https://proyectos.sedema.cdmx.gob.mx/datos/storage/app/media/gacetas/GOCDMX_26-07-01_DGCA.pdf). Localizado el 4 de noviembre de 2026. Queda pendiente cotejar sus disposiciones y convenios contra las reglas de la app.
4. **Gaceta Oficial de la Ciudad de México, 28 de mayo de 2019**, Programa para Prevenir y Responder a Contingencias Ambientales Atmosféricas. Sección XI (medidas en transporte) y XII.1–XII.2 (exenciones y aplicaciones específicas), páginas 18–21. [Documento oficial](https://proyectos.sedema.cdmx.gob.mx/datos/storage/app/media/gacetas/GOCDMX_19-05-28_programacontingencias.pdf). Copia en `fuentes/cdmx_pcaa_2019-05-28.pdf`.
5. **Secretaría del Medio Ambiente y Desarrollo Sostenible del Estado de México, programa Hoy No Circula** ([sma.edomex.gob.mx/hoynocircula](https://sma.edomex.gob.mx/hoynocircula)), material oficial de difusión revisado el 11 de diciembre de 2026: 18 municipios conurbados de la ZMVM, calendario, exentos («D», «E», 00, 0, emergencias, escolar, funerario) y ejemplo de placa por la última serie. Es la base de la zona Valle de México mientras se coteja el texto del acuerdo.

La Gaceta CDMX, la Gaceta del Gobierno del Estado de México y el Diario Oficial de la Federación son publicaciones distintas. No existe una sola regla nacional de circulación obtenible únicamente del color de la placa o de los años del auto.

En CDMX, los numerales 14.3 y 14.4 de la Gaceta del 1 de julio de 2026 distinguen el reconocimiento de constancias ordinarias y voluntarias. El origen de la matrícula, la entidad que expidió la constancia y los criterios con que se otorgó pueden cambiar el resultado. El 14.2 también distingue la situación de vehículos nuevos según el tiempo transcurrido desde que se expidió la tarjeta. Antes de ampliar la cobertura hay que capturar esos datos, cotejar convenios y probar cada supuesto. [Gaceta de CDMX, páginas 46–47](https://proyectos.sedema.cdmx.gob.mx/datos/storage/app/media/gacetas/GOCDMX_26-07-01_DGCA.pdf)

## Matriz de implementación

| Supuesto | Implementación | Fundamento |
|---|---|---|
| Un día entre semana, 05:00–22:00 | Sí | CDMX IV.3/IV.4; Edoméx TERCERO, tabla 1 |
| Holograma 1, sábados por paridad | Sí, primero/tercero impares y segundo/cuarto pares | Mismos apartados |
| Holograma 2, todos los sábados | Sí | Mismos apartados |
| Horario matutino de no reconocidos | Sí, 05:00–11:00 entre semana | CDMX V; Edoméx CUARTO |
| 0/00/E reconocidos, exención ordinaria | Sí, con constancia vigente | CDMX IV.2/VII; Edoméx SEGUNDO/SEXTO |
| Guanajuato/Michoacán en Toluca/Tianguistenco | Reconocimiento sólo de 0/00 | Edoméx SEGUNDO |
| Matrícula con varias series numéricas | Primera serie en CDMX; criterio diferenciado por zona | CDMX X; Edoméx TERCERO |
| Sólo letras | Tratamiento viernes/par | CDMX X; tabla mexiquense para matrículas sin número |
| Quinto sábado | Revisión explícita, sin inventar una resolución | Tabla mexiquense remite a CAMe; requiere disposición aplicable |
| Motocicletas, régimen ordinario | Exención ordinaria; avisos se revisan aparte | Transitorio SÉPTIMO CDMX; Edoméx SEXTO XI |
| Taxi, calendario ordinario CDMX | Mismas tablas que particulares, 05:00–22:00 | CDMX I (definición de taxi) y IV.3–IV.4 («particulares, de carga, de transporte colectivo de pasajeros y taxis») |
| Taxi, calendario ordinario Toluca/Tianguistenco | 10:00–22:00 | Edoméx TERCERO («transporte local público de pasajeros») |
| Taxi en contingencia (CDMX/Valle de México) | Restricción del comunicado (10:00–22:00) si su holograma está restringido; su día ordinario empieza a las 10:00 | PCAA 2019 XII.1; comunicado de la CAMe, inciso 7 |
| Taxi en Valle de México (Edoméx), ordinario | Revisión | Sin texto revisado |
| Carga, calendario ordinario | Mismas tablas que particulares (todas las zonas) | CDMX IV.1–IV.4; Edoméx TERCERO; SMA Edoméx |
| Carga en contingencia | 06:00–10:00 sin circular, placa local o federal; otros horarios por holograma piden revisión | PCAA 2019 XI; comunicado, inciso 6 (los incisos 1–3 dicen «de uso particular») |
| Perecederos en unidad refrigerada | Exentos de la contingencia; calendario ordinario igual | PCAA 2019 XII.1 |
| Carga con placas federales | Calendario ordinario en revisión; ventana de contingencia sí aplica | PCAA 2019 XI («placa local y federal») |
| Carga de más de 3.8 t en CDMX | Nota: horarios y vialidades de la Semovi (Centro Histórico, vías primarias); no cambia la decisión | Avisos de la Semovi en la Gaceta CDMX |
| Discapacidad, escolar, funerario, emergencias | Exentos (también en contingencia), con nota del documento a portar | CDMX VII.3, VII.5–VII.7; Edoméx SEXTO II, IV–VI; PCAA XII.1; SMA Edoméx |
| Autorregulación | Exento en CDMX, Toluca y Tianguistenco; revisión en Valle de México | Programa de autorregulación diésel SEDEMA; Edoméx SEXTO I («A») |
| Placas de auto antiguo | Exento en Toluca/Tianguistenco; revisión en CDMX y Valle de México | Edoméx SEXTO X; PCAA XII.2 (sin holograma = holograma 2) |
| Foráneos no reconocidos en Valle de México | Revisión | Sin texto revisado para esa zona |
| Valle de México (Edoméx) | Calendario de los 18 municipios; placa por la última serie | SMA Edoméx (fuente 5) |
| Motocicletas en contingencia | Sin restricción en Fase I; nota de Fase II (50 %), que siempre se revisa a mano | Comunicados de Fase I («uso particular»); PCAA 2019 XI |
| Placas sólo de letras en Edoméx | Viernes y **todos los sábados** | Tabla del acuerdo Edoméx 2025 y SMA («matrículas sin número»); en CDMX, par (X) |
| Escolar y funerario | Exentos sólo con constancia vigente | PCAA 2019 XII.1 («con holograma de verificación vigente») |
| Permisos y casos especiales | Revisión específica | Regímenes adicionales y excepciones |
| Contingencias / suspensión | Modelo de avisos versionados vía API | CDMX XI; Edoméx QUINTO/OCTAVO |
| Holograma efectivo ante contingencia | Sin holograma, placa foránea no reconocida o placa sólo de letras → mismo trato que holograma 2 (`none`); 0/00 vigentes valen sin importar la entidad; exentos y motos conservan el suyo (`RulesEngine.contingencyHologram`; vectores en `test/engine_vectors.json`) | Comunicados de la CAMe del 7–9 dic 2026, inciso 4 de «Restricciones a la circulación» y segunda exención. [Ejemplo](https://www.gob.mx/comisionambiental/prensa/se-mantiene-la-fase-i-de-contingencia-ambiental-atmosferica-por-ozono-en-la-zona-metropolitana-del-valle-de-mexico-10-00-hrs) |
| Certificado vencido o sin vigencia | Revisión, sin asignar holograma por modelo | No se presume una constancia vigente |

## Cobertura y asuntos pendientes

El conjunto local contiene una base ordinaria para CDMX y para Toluca/Tianguistenco. El reconocimiento ampliado de constancias en CDMX queda sujeto a actualizar el programa semestral: la lista local conservadora no pretende sustituir convenios posteriores. No se han incorporado por completo pase turístico, discapacidad, autos antiguos, autorregulación, emergencias, regímenes profesionales y excepciones de trayecto. Se identifican como casos de revisión, no como prohibiciones ni exenciones automáticas.

Valle de México del lado mexiquense se habilitó el 11 de diciembre de 2026 con el material oficial de la SMA del Estado de México (fuente 5). Taxis, foráneos no reconocidos y autorregulación piden revisión allí hasta cotejar el texto del acuerdo para la ZMVM; el acuerdo de Toluca no se extrapola. La selección de una zona no geolocaliza al usuario ni demuestra que esté dentro de sus municipios.

Los campos `reviewFrom`/`reviewThrough` son la ventana de revisión del conjunto de software (julio–diciembre 2026), no la fecha de derogación legal de un decreto. Al salir de esa ventana la app pide actualización. Las reglas deberán ser cotejadas con reformas, programas semestrales, convenios y avisos vigentes antes de ofrecer un servicio operativo de autorización de circulación.

No se calculan multas, tenencia ni asignaciones de holograma a partir de emisiones. Se guardan la constancia y vigencia declaradas por el usuario, sin verificar su autenticidad.

## Contraste con el sitio oficial (hoynocircula.cdmx.gob.mx y ficha de SEDEMA, 22 oct 2026)

- La consulta oficial pide sólo **holograma** (00, 0, 1, 2 o «Autos foráneos») y el **último dígito de la placa**. La app usa los mismos insumos (holograma + dígito de la placa) y añade entidad emisora y vigencia, necesarios para reconocer constancias de otras entidades.
- SEDEMA indica exención ordinaria para constancias **00 por dos años** y **0 por seis meses**, salvo restricciones de la CAMe en contingencia. La app lo usa sólo como aviso no bloqueante al capturar la vigencia; no deduce la vigencia por sí sola.
- En contingencia fase 1, SEDEMA señala que se detiene el 100 % de los hologramas 2 y el 20 % de 00 y 0 según terminación. Esto sólo se modela vía avisos oficiales versionados (feed); no se aplica por defecto.
- Ninguna de las dos páginas define «válido hasta» ni «última verificación». La app los define como: **válido hasta** = vigencia impresa en la constancia (el último día todavía cuenta como vigente); **última verificación** = fecha en que se hizo la verificación, informativa y sin efecto en el resultado salvo validaciones de coherencia (no futura; no posterior a la vigencia).
- La página muestra una tarjeta «Placas 1,2 · H1: par · H2: Todos» cuyo significado exacto (¿día ordinario o medida extraordinaria?) no se puede determinar sólo del texto; no se ha incorporado a las reglas.
- Los documentos que el usuario adjunta (tarjeta de circulación, constancia, seguro, licencia) se guardan sólo en el almacenamiento privado del dispositivo; no se verifican ni intervienen en el cálculo.
