# Política de Privacidad — Have to Study

**Última actualización:** 28 de noviembre de 2026  
**Aplicación:** Have to Study (`com.havetostudy.have_to_study`)  
**Desarrollador / Responsable:** David (`[INSERTAR_CORREO_DE_CONTACTO]`)

---

## 1. Resumen esencial

**Have to Study** es una aplicación de organización académica y temporizador Pomodoro diseñada bajo el principio **100 % local (*offline-first*)**.

- **No recopilamos, transmitimos, vendemos ni compartimos ningún dato personal ni de uso con servidores propios ni de terceros.**
- **La versión de producción no solicita ni incluye el permiso de acceso a Internet (`android.permission.INTERNET`).**
- **No utilizamos herramientas de analítica, telemetría, rastreadores publicitarios ni SDKs de terceros con acceso a red.**
- **No requiere creación de cuenta ni inicio de sesión.**

---

## 2. Datos almacenados localmente en tu dispositivo

Para ofrecer sus funcionalidades, la aplicación guarda la siguiente información **exclusivamente en el almacenamiento interno privado de tu dispositivo** (base de datos local SQLite/Drift y preferencias locales):

1. **Perfil académico opcional:** nombre o alias para mostrar, nombre de la titulación o estudios e imagen de avatar local opcional seleccionada por el usuario desde su galería o archivos.
2. **Planificación académica:** asignaturas, códigos, colores, periodos lectivos, objetivos semanales, exámenes, entregas y proyectos.
3. **Historial de estudio:** sesiones Pomodoro y sesiones de cronómetro registradas, duración y estadísticas calculadas localmente.
4. **Preferencias de configuración:** duración de bloques de enfoque y descansos, tema visual, sonidos locales sintetizados y ajustes de recordatorios.

Ninguno de estos datos sale de tu dispositivo salvo que tú decidas exportarlos manualmente mediante la función **Exportar como archivo JSON (.json)** usando el menú de compartir del sistema operativo.

---

## 3. Permisos del dispositivo y su finalidad

La aplicación solicita únicamente los permisos estrictamente necesarios para funcionar localmente:

- **`POST_NOTIFICATIONS` (Notificaciones):** mostrar avisos cuando finaliza un bloque Pomodoro o descanso y recordatorios locales de entregas prioritarias o asignaturas desatendidas.
- **`SCHEDULE_EXACT_ALARM` (Alarmas y recordatorios):** programar con precisión el aviso de finalización del temporizador cuando la aplicación pasa a segundo plano. Si no se concede, la aplicación utiliza automáticamente recordatorios estándar del sistema.
- **`WAKE_LOCK` (Mantener pantalla activa):** impedir que la pantalla se apague mientras una sesión de estudio activa está en curso.
- **`VIBRATE` (Vibración):** respuesta háptica en controles y vibración al completar un bloque de estudio.
- **`RECEIVE_BOOT_COMPLETED` (Inicio del dispositivo):** reprogramar localmente los recordatorios académicos pendientes tras reiniciar el teléfono.

El acceso a archivos para importar copias `.json` o elegir una imagen de avatar utiliza el selector nativo del sistema Android (*Storage Access Framework* / *Photo Picker*), sin acceso amplio al almacenamiento del dispositivo.

---

## 4. Copias de seguridad, retención y eliminación de datos

- **Copias automáticas en la nube desactivadas:** la aplicación deshabilita el respaldo automático en segundo plano (`android:allowBackup="false"`) para garantizar que tus datos locales permanezcan bajo tu control exclusivo.
- **Eliminación total desde la aplicación:** puedes eliminar instantáneamente toda la información guardada desde **Ajustes → Copias de Seguridad y Almacenamiento → Borrar todos los datos locales**.
- **Desinstalación:** al desinstalar **Have to Study** del dispositivo, el sistema operativo Android elimina de forma permanente toda su base de datos interna y archivos asociados (salvo archivos `.json` que hayas exportado manualmente fuera de la aplicación).

---

## 5. Privacidad de menores

La aplicación está orientada a estudiantes de educación secundaria, bachillerato, formación profesional, universidad y oposiciones (mayores de 13 años). Al no recopilar ni transmitir datos personales de ningún usuario, tampoco recopila información de menores de edad.

---

## 6. Cambios en esta Política de Privacidad

Si en futuras versiones cambiara la forma en que funciona la aplicación, actualizaremos esta política indicando la nueva fecha de revisión y notificándolo en las notas de la versión antes de cualquier cambio relevante.

---

## 7. Contacto

Para cualquier consulta relacionada con esta Política de Privacidad o con la aplicación, puedes escribir a:  
**Correo electrónico:** `[INSERTAR_CORREO_DE_CONTACTO]`

---

## English Summary (Privacy Policy)

**Have to Study** (`com.havetostudy.have_to_study`) is a **100% offline-first** academic planner and Pomodoro timer.
- **Zero data collection or sharing:** We do not collect, transmit, store on external servers, or share any personal or usage data. The production Android release does not even declare the `INTERNET` permission.
- **No accounts, ads, or trackers:** There is no user registration, analytics SDK, crash-reporting network SDK, or advertising SDK.
- **Local-only storage & full user control:** All study subjects, deadlines, focus sessions, and optional profile details remain exclusively on your device. You can export your data manually to a `.json` file or permanently erase all local data at any time via **Settings → Delete all local data** or by uninstalling the app.
- **Contact:** `[INSERTAR_CORREO_DE_CONTACTO]`
