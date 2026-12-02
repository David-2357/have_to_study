# Guía y Materiales de Publicación en Google Play Console (Beta)

Este documento reúne todos los textos, declaraciones normativas, activos gráficos, instrucciones de firma criptográfica y lista de comprobación final para publicar la primera versión **Beta (Prueba cerrada / abierta)** de **Have to Study** (`1.0.0+1`) cumpliendo los requisitos vigentes de Google Play (**Android 16 / API 36**).

---

## 1. Identidad Técnica del Paquete

| Parámetro | Valor configurado |
|---|---|
| **Nombre de la app** | `Have to Study` |
| **`applicationId` / Namespace** | `com.havetostudy.have_to_study` |
| **Versión inicial (`versionName`)** | `1.0.0` |
| **Código de versión (`versionCode`)** | `1` |
| **`minSdk`** | `24` (Android 7.0 Nougat o superior) |
| **`targetSdk`** | `36` (**Android 16**, obligatorio en Google Play desde el 31/08/2026) |
| **`compileSdk`** | `37` |
| **Alineación de páginas nativas** | `16 KB` compatible (NDK `28.2.13676358` + `useLegacyPackaging = false`) |
| **Ofuscación / Reducción R8** | Activada (`isMinifyEnabled = true`, `isShrinkResources = true`) |
| **Símbolos nativos de depuración** | Incluidos en el `.aab` (`debugSymbolLevel = "SYMBOL_TABLE"`) |
| **Permiso `INTERNET` en Release** | Eliminado explícitamente (`tools:node="remove"`) — 100 % offline |

---

## 2. Ficha de Play Store (`es-ES` — Idioma principal)

### Título de la aplicación *(máx. 30 caracteres — actual: 13 caracteres)*
```text
Have to Study
```

### Descripción breve *(máx. 80 caracteres — actual: 76 caracteres)*
```text
Organizador académico y temporizador Pomodoro para estudiar sin distracción.
```

### Descripción completa *(máx. 4000 caracteres — actual: ~1890 caracteres)*
```text
Have to Study es el organizador académico y temporizador de concentración pensado para estudiantes de universidad, bachillerato, formación profesional y oposiciones que buscan planificar su curso y medir su estudio real sin distracciones ni cuentas en la nube.

ESTUDIA CON ENFOQUE REAL
• Modo Pomodoro configurable: personaliza la duración de tus bloques de concentración, descansos cortos y descansos largos.
• Modo Cronómetro libre: estudia sin límite fijo de tiempo y convierte automáticamente tu sesión en unidades Pomodoro equivalentes.
• Alertas sonoras sintetizadas y respuesta háptica al completar cada fase, incluso con la aplicación en segundo plano.

GESTIONA TUS ASIGNATURAS Y ENTREGAS
• Organiza asignaturas cuatrimestrales, semestrales o anuales con colores, iconos, códigos y objetivos semanales en minutos.
• Registra exámenes, entregas y proyectos con fecha límite, horas objetivo de preparación y prioridad.
• Flujo inteligente de Cierre de Fin de Curso para clasificar asignaturas aprobadas y materias que continúan en el siguiente periodo.

CALENDARIO Y ESTADÍSTICAS CLARAS
• Calendario mensual con indicadores visuales de tus próximas entregas y exámenes pendientes.
• Estadísticas semanales, mensuales e históricas: horas totales de estudio, cumplimiento de objetivos diarios, reparto por asignatura y franjas horarias de mayor rendimiento.

100 % PRIVADO, RÁPIDO Y SIN CONEXIÓN
• Sin registro, sin anuncios y sin conexión a Internet: todos tus datos permanecen guardados localmente en tu dispositivo.
• Copias de seguridad locales automáticas y exportación/importación completa en formato JSON para cambiar de dispositivo cuando quieras.
• Interfaz cuidada con modo claro y oscuro adaptable a móviles y tablets.
```

### Notas de la versión Beta (`1.0.0+1`, máx. 500 caracteres)
```text
<es-ES>
¡Primera versión Beta de Have to Study (1.0.0)!
• Temporizador Pomodoro configurable y modo cronómetro libre vinculados a tus asignaturas y entregas.
• Gestión completa de asignaturas, exámenes, proyectos y cierre de curso.
• Calendario académico mensual y panel de estadísticas de rendimiento.
• Funcionamiento 100 % offline y privado con copias de seguridad locales y exportación JSON.
</es-ES>
```

### Ficha opcional en Inglés (`en-US`)
- **App name (13/30):** `Have to Study`
- **Short description (75/80):** `Offline academic planner, exam tracker, and Pomodoro focus timer for study.`
- **Release notes:**
  ```text
  <en-US>
  Initial Beta release of Have to Study (1.0.0):
  • Configurable Pomodoro timer and open-ended stopwatch linked to subjects and deadlines.
  • Course, exam, and assignment tracking with end-of-term review workflow.
  • Monthly academic calendar and study analytics.
  • 100% offline & private with local JSON backup and restore.
  </en-US>
  ```

### Categorización y Contacto en Play Console
- **Aplicación o juego:** Aplicación (`App`)
- **Categoría principal recomendada:** `Educación` (*Education*) — alternativa: `Productividad` (*Productivity*)
- **Etiquetas recomendadas:** Educación, Productividad, Gestión del tiempo, Estudio
- **Gratuita o de pago:** Gratuita
- **Correo de la cuenta de desarrollador (uso interno en Play Console → Detalles de la cuenta):** `davidyluni.personal@gmail.com`
- **Correo público de contacto / soporte (Ficha de Play Store y Política de Privacidad):** `david2357.support@gmail.com`
- **URL de la Política de Privacidad:** obligatoria en Play Console (ver sección 4.A). Sitio web y teléfono: opcionales según configuración de cuenta personal.

---

## 3. Activos Gráficos y Capturas de Pantalla

### Activos ya generados y listos para subir (`docs/play_store/assets/`)
1. **Icono de alta resolución (`hi_res_icon_512x512.png`):** `512 × 512 px`, PNG de 24 bits sin canal alfa transparente, cumpliendo la especificación exacta de Google Play.
2. **Gráfico de funciones (`feature_graphic_1024x500.png`):** `1024 × 500 px`, PNG de 24 bits sin transparencia, diseñado con la identidad visual de la aplicación.
3. **Capturas de pantalla de teléfono (`phone_screenshots/01_panel_principal.png` .. `08_perfil_estudiante.png`):** 8 capturas reales tomadas desde dispositivo físico a `1080 × 1920 px` (relación exacta `9:16`, PNG de ~135–221 KB c/u, muy por debajo del límite de 8 MB) usando los datos de demostración de `DemoDataSeeder`.

### Especificaciones de capturas de pantalla requeridas
Google Play exige un mínimo de **2 capturas** por factor de forma (se recomiendan **6 capturas** en teléfono y **4 capturas** en tablet de 7" y 10"):

- **Teléfono (9:16 vertical):** `1080 × 1920 px` o `1080 × 2400 px` (PNG o JPEG de 24 bits, máx. 8 MB c/u, lados entre `320 px` y `3840 px`).
- **Tablet de 7 pulgadas y 10 pulgadas:** `1200 × 1920 px` (vertical) o `1920 × 1200 px` (horizontal, mostrando el `NavigationRail` adaptativo de `MainNavigationScaffold`).

**Secuencia recomendada de 6 capturas con datos académicos de ejemplo:**
1. **Pantalla Pomodoro:** Temporizador en `25:00` con asignatura seleccionada (p. ej. *Programación · Examen Parcial*) y racha diaria activa.
2. **Sesión Activa:** Cuenta atrás en curso mostrando el anillo de progreso y el botón para completar actividad.
3. **Mis Estudios (`Estudios`):** Tarjetas de asignaturas con barras de progreso semanal, entregas próximas y acordeón de curso.
4. **Detalle de Asignatura:** Tarjetas de estadísticas igualadas + tarjetas de exámenes/entregas con prioridades.
5. **Calendario Académico:** Vista mensual con puntos de entregas y listado del día seleccionado.
6. **Estadísticas:** Gráficas de distribución por asignatura, horas de estudio semanales y mapa de horas pico (1 captura adicional opcional en modo oscuro).

---

## 4. Declaraciones Normativas en Play Console (Contenido de la App)

### A. Política de Privacidad
- El archivo `docs/play_store/privacy_policy.html` ya incluye configurado el correo público de soporte (`david2357.support@gmail.com`). Alójalo en una URL HTTPS pública (por ejemplo, activando **GitHub Pages** en este repositorio o en un dominio propio).
- Pega la URL pública HTTPS resultante en **Contenido de la aplicación → Política de privacidad**.

### B. Seguridad de los Datos (*Data Safety*)
Dado que la build `release` **elimina el permiso `INTERNET`** y almacena todo localmente:
1. **¿Tu aplicación recopila o comparte alguno de los tipos de datos de usuario obligatorios?** → **No**.
2. Confirma y envía el cuestionario. Google Play mostrará el distintivo *"No se comparten datos con terceros"* y *"No se recopilan datos"*.

### C. Acceso a la Aplicación (*App Access*)
- **¿Todas las funciones están disponibles sin acceso especial?** → **Sí, todas las funciones de mi aplicación están disponibles sin acceso especial** (no existe inicio de sesión, muro de pago ni credenciales requeridas; el asistente inicial solo pide un nombre opcional o permite continuar directamente).

### D. Declaración de Anuncios (*Ads*)
- **¿Tu aplicación contiene anuncios?** → **No, mi aplicación no contiene anuncios**.

### E. Clasificación de Contenido (*Content Rating — IARC*)
- **Categoría del cuestionario:** Utilidad, productividad, comunicación u otro (*Utility, Productivity, Communication, or Other*).
- **Respuestas a todas las preguntas (violencia, sexualidad, lenguaje soez, sustancias, contenido generado por usuarios / chat online, compartir ubicación, compras digitales):** **No** a todas.
- **Resultado esperado:** **PEGI 3** (Europa) / **Everyone (E)** (ESRB) / **3+** (USK/IARC).

### F. Audiencia Objetivo y Contenido (*Target Audience*)
- **Grupos de edad objetivo seleccionados:** **13–15**, **16–17** y **18 o más** (NO marcar menores de 13 años para no activar la política del programa *Diseñado para Familias*, salvo que se desee específicamente).
- **¿La ficha de Play Store podría atraer involuntariamente a niños?** → **No**.

### G. Otras Declaraciones Obligatorias en Play Console
- **Aplicaciones gubernamentales:** **No**.
- **Funciones financieras:** **No posee funciones financieras**.
- **Aplicaciones de salud:** **No posee funciones médicas ni de salud**.
- **Permisos sensibles / Alarmas exactas (`SCHEDULE_EXACT_ALARM`):** `SCHEDULE_EXACT_ALARM` está permitido para temporizadores orientados al usuario (Pomodoro y recordatorios de exámenes) y no utiliza `USE_EXACT_ALARM` ni `USE_FULL_SCREEN_INTENT`. Si Play Console solicita justificación breve para alarmas exactas, indicar:
  > *"La aplicación incluye un temporizador Pomodoro de estudio y recordatorios de exámenes configurados por el estudiante que deben notificar en el instante exacto en que concluye el bloque de tiempo cuando la pantalla está apagada o la app está en segundo plano."*

---

## 5. Firma de Producción (`upload-keystore.jks`) antes de Subir a Play Console

Por seguridad, el repositorio **nunca incluye claves privadas** (protegidas en `.gitignore`). Cuando `android/key.properties` no existe, Gradle compila usando claves locales de depuración únicamente para validar el empaquetado R8; **antes de subir el `.aab` definitivo a Google Play Console debes generar tu clave de subida (*upload key*)**:

1. Abre PowerShell en la carpeta `android/` y ejecuta:
   ```powershell
   keytool -genkey -v -keystore app/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copia `android/key.properties.example` a `android/key.properties` y rellena tus contraseñas reales:
   ```properties
   storePassword=TU_PASSWORD_SEGURA
   keyPassword=TU_PASSWORD_SEGURA
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. Guarda una copia de seguridad cifrada de `upload-keystore.jks` y de sus contraseñas fuera del repositorio (gestor de contraseñas).
4. Genera el Android App Bundle firmado para producción:
   ```powershell
   flutter build appbundle --release
   ```
   El archivo listo para subir a Google Play Console se generará en:  
   `build/app/outputs/bundle/release/app-release.aab`

---

## 6. Lista de Comprobación Final (*Release Checklist*)

### Tareas de Ingeniería Completadas en el Proyecto
- [x] `applicationId` único y válido configurado (`com.havetostudy.have_to_study`).
- [x] Orientación a **Android 16 (`targetSdk = 36`)** y `minSdk = 24` explícitos en `android/app/build.gradle.kts`.
- [x] Compatibilidad con páginas de memoria de **16 KB** (NDK r28b + `useLegacyPackaging = false`).
- [x] Optimización R8 activada (`isMinifyEnabled = true`, `isShrinkResources = true`) con reglas ProGuard (`proguard-rules.pro`) y preservación de recursos dinámicos (`res/xml/keep.xml`).
- [x] Inclusión automática de tabla de símbolos nativos (`debugSymbolLevel = "SYMBOL_TABLE"`) en el `.aab`.
- [x] Soporte seguro para firma de release vía `android/key.properties`, plantilla `key.properties.example` y exclusiones reforzadas en `.gitignore`.
- [x] Auditoría y endurecimiento de `AndroidManifest.xml`: eliminación de `INTERNET` en release, `allowBackup="false"`, `usesCleartextTraffic="false"`, gesto predictivo de retroceso (`enableOnBackInvokedCallback="true"`) y configuración regional (`locales_config.xml`).
- [x] Compatibilidad con pantallas grandes y tablets en Android 16 (sin bloqueo de orientación, diseño adaptable con `NavigationRail` y `ResponsiveContent`).
- [x] Regeneración de iconos adaptativos con zona segura (`66dp`), icono monocromo Material You (Android 13–16), icono redondo, icono monocromo de barra de estado (`@drawable/ic_notification`) y Splash Screen nativo de Android 12–16 (`values-v31`).
- [x] Manejadores globales de errores en producción (`FlutterError.onError`, `PlatformDispatcher.instance.onError`, `ErrorWidget.builder`) y solicitud no intrusiva de permisos tras el asistente inicial.
- [x] Corrección de aserciones `Material`/`ListTile` detectadas en tiempo de ejecución.
- [x] Generación del icono de tienda `512×512` sin canal alfa, `feature_graphic_1024x500.png`, 8 capturas de teléfono `9:16` (`1080×1920 px` en `docs/play_store/assets/phone_screenshots/`) y Política de Privacidad en Markdown y HTML.

### Acciones Manuales Requeridas por el Desarrollador (Fuera del Código)
- [ ] Generar tu keystore personal `android/app/upload-keystore.jks`, crear `android/key.properties` y ejecutar `flutter build appbundle --release` para firmar el `.aab` con tu clave privada definitiva.
- [ ] Publicar `docs/play_store/privacy_policy.html` (ya actualizado con `david2357.support@gmail.com`) en una URL HTTPS pública (p. ej. GitHub Pages).
- [ ] *(Opcional)* Tomar capturas adicionales en tablet (7" y 10") siguiendo la sección 3 (las 8 capturas de teléfono `9:16` ya están listas en `docs/play_store/assets/phone_screenshots/`).
- [ ] Crear la aplicación en **Google Play Console** (`Have to Study`, Español `es-ES`, App, Gratuita).
- [ ] Completar la sección **Contenido de la aplicación** usando las respuestas exactas de la sección 4 (Política de privacidad, Seguridad de datos, Acceso a la app, Anuncios, Clasificación IARC, Audiencia objetivo).
- [ ] Rellenar la **Ficha de Play Store principal** con los textos de la sección 2 y subir `hi_res_icon_512x512.png`, `feature_graphic_1024x500.png` y las capturas de pantalla.
- [ ] En **Pruebas → Prueba cerrada (o Prueba abierta)**, crear la versión Beta, activar *Play App Signing*, subir `app-release.aab`, pegar las notas de versión y añadir la lista de correos de testers (nota: las cuentas personales creadas después de nov. 2023 requieren 12 testers adheridos durante 14 días en prueba cerrada antes de solicitar acceso a Producción).
- [ ] Enviar la versión Beta a revisión en Play Console cuando estés listo.
