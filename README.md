<p align="center">
  <img src="https://raw.githubusercontent.com/AndyCG03/andy_clemente_portfolio/main/public/projects/card-hoy-circula.webp" alt="Al Tiro · Hoy Circula MX" width="100%">
</p>

<h1 align="center">Al Tiro · Hoy Circula MX</h1>

<p align="center">Calendario de circulación por zona en México</p>

<p align="center">
  <a href="https://al-tiro.vercel.app"><b>Sitio web</b></a>
</p>

Primera versión Flutter de la app de Sidarta. Persona amigable al volante, paleta Sidarta naranja/ámbar/carbón y recursos PNG optimizados; interfaz inspirada en las láminas de diseño.

## Funcionalidades

- Bienvenida por nombre y tutorial interactivo en cuatro secciones, con vehículo de ejemplo separado de los datos guardados y opción de repetir desde Ajustes.
- Calendario ordinario con días restringidos naranjas, símbolos y resumen mensual; detalle al seleccionar una fecha.
- Cinco ilustraciones seleccionables por vehículo, navegación personalizada y guía visual en Ajustes de hologramas 00, 0, 1, 2 y Exento. Ejemplos esquemáticos, no reproducciones oficiales.
- Inicio con resultado ordinario y confirmación separada de avisos extraordinarios.
- **Tipo de vehículo con reglas propias** (1.1.0): particular, motocicleta, taxi, carga y casos especiales, con ilustraciones para taxi, reparto, caja seca y refrigerado. Taxis: horario de 10:00 a 22:00 en Toluca y en contingencia. Carga: sin circular de 06:00 a 10:00 en contingencia, salvo perecederos en unidad refrigerada; peso y placas federales. Exenciones acreditables (discapacidad, autorregulación, escolar, funerario, emergencias, auto antiguo) según la zona. Fuentes en `documentacion/BASE_NORMATIVA.md`.
- **Zona por alcaldía o municipio** (1.1.0): buscador con las 16 alcaldías, los 18 municipios del Valle de México (Edoméx, ahora habilitado) y los de Toluca y Tianguistenco.
- Calendario mensual por vehículo y zona.
- Vehículos guardados: placa, origen, emisor, holograma y vigencia; edición y eliminación.
- Alertas y vencimientos dentro de la app.
- Bitácora local por vehículo en **Mis autos → Mantenimiento**. Registra servicios y cargas de combustible, kilometraje, taller o gasolinera, importes en MXN y comprobantes guardados en Documentos. Resume los gastos registrados del mes.
- **Alertas** reúne verificaciones, documentos y próximos servicios. Android permite abrir el calendario del teléfono para guardar un evento y configurar allí su recordatorio.
- **Mis autos → Asistencia y trámites** abre el marcador con el teléfono del seguro guardado y enlaza a portales de CDMX y Edoméx según el emplacamiento.
- En **Mis autos**, la cámara permite guardar una foto en la tarjeta de cada vehículo. Se conserva en el almacenamiento de la app.
- **Consultar circulación de hoy** muestra la hora de la última consulta y, si está vigente, la hora de la revisión oficial. En Android, activa **Notificaciones de circulación** en Alertas para recibir cambios durante una consulta con la app abierta.
- Documentos por vehículo (tarjeta de circulación, constancia, seguro, licencia u otro): fotos, imágenes o PDF guardados sólo en el almacenamiento privado del dispositivo (Android y Windows); con vencimiento opcional. No se suben ni intervienen en el cálculo.
- «Válido hasta» y «Última verificación» explicados en el formulario, con estado de vigencia (días restantes o vencida) y validaciones de coherencia de fechas.
- Widget de pantalla de inicio (Android) en tres tamaños que se eligen solos al redimensionarlo: compacto (estado y placa), medio (estado de hoy, placa y fecha) y grande (añade la próxima restricción). Usa la paleta naranja/ámbar/carbón, símbolo + texto además de color, y modo oscuro. La app publica el resumen por el canal `mx.sidarta.al_tiro/widget`; al caducar el dato (fin del día o cambio de horario) invita a abrir la app.
- Español / English y tema claro / oscuro / sistema, con preferencias persistentes.
- API preparada y reglas locales con fuente y versión.

## Ejecutar

Se usó el SDK ya instalado: Flutter 3.47.7, Dart 3.13.5.

```powershell
flutter pub get
flutter run -d edge
```

Por defecto se consulta la API de Al Tiro en el VPS, `https://altiro.179-66-151-14.sslip.io` (dirección temporal; seguirá funcionando cuando se agregue el dominio definitivo). Para probar otro servidor:

```powershell
flutter run --dart-define=API_BASE_URL=https://tu-servicio.example
```

El dominio del ejemplo es un marcador; no es una API real. No introducir secretos en dart-define.

## Verificar y compilar

```powershell
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
flutter build apk --release
```

Para abrir el paquete web compilado:

```powershell
python -m http.server 8971 --bind 127.0.0.1 --directory build/web
```

## Documentación
- [Arquitectura](documentacion/ARQUITECTURA.md)
- [Base normativa y cobertura real](documentacion/BASE_NORMATIVA.md)
- [Contrato de API](documentacion/API.md)
- [Notas del release](documentacion/RELEASE_NOTES.md)
- [Optimización de recursos](documentacion/assets_manifest.json)

## Alcance de la versión preliminar

Las reglas son una base documentada; no se ha incorporado toda reforma, convenio y excepción vigente. El programa completo de verificación CDMX de julio–diciembre 2026 aún requiere cotejo. Las zonas o casos fuera de cobertura piden revisión y los avisos no se presentan como confirmados sin un proveedor válido. No se inventa que una API esté conectada.

Los recordatorios son dentro de la app; OCR y notificaciones en segundo plano siguen pendientes. No se ha validado en un dispositivo Android físico. La APK preliminar usa firma de pruebas; requiere firma de distribución para tiendas.

## Recursos

El logo y el carro minimalista fueron generados con la herramienta integrada de imágenes y optimizados a PNG con alfa. Los maestros y prompts están en documentacion/. Manrope se incluye con su licencia OFL en assets/fonts/OFL.txt. Los datos de cada vehículo permanecen en el dispositivo; las consultas HTTP de esta versión sólo envían zona y fecha.

---

<p align="center">
  <sub>Desarrollado por <a href="https://andyclemente.com"><b>Andy Clemente Gago</b></a><br>
  <a href="https://andyclemente.com">andyclemente.com</a> · <a href="https://github.com/AndyCG03">GitHub</a> · <a href="https://www.linkedin.com/in/andy-clemente-gago/">LinkedIn</a></sub>
</p>
