<<<<<<< HEAD
# 🌌 cielo_obs — Observaciones del Cielo (RD)

App Android para registrar, **sin conexión**, fenómenos visibles en el cielo de República Dominicana:
nubes inusuales, fases lunares, meteoros, halos, aves migratorias, satélites, etc.

## ✨ Funciones

| Área | Detalle |
|---|---|
| Registro | Título (con atajos rápidos), fecha/hora (por defecto "ahora"), duración (seg/min), categoría, condiciones del cielo, dirección (N…NO, cenit), altura estimada, descripción |
| Ubicación | GPS del dispositivo (no requiere internet) **o** texto libre: sector / municipio / provincia |
| Multimedia | Foto (cámara o galería) y nota de voz (máx. 5 min) |
| Listado | Filtros por **fecha** (rango), **categoría**, **lugar** y "solo con GPS" |
| Detalle | Todos los datos, foto a pantalla completa (zoom), reproductor de audio, mapa |
| Mapa | **Sin conexión:** esquema de RD dibujado en el teléfono con el punto. **En línea (opcional):** OpenStreetMap |
| Acerca de | Foto, nombre, apellido, matrícula y frase motivadora del observador (editables) |
| Seguridad | Botón **Borrar todo** (en la barra superior y en "Acerca de"): pide escribir `BORRAR` y elimina la base de datos, fotos, audios, perfil y caché |
| Extra opcional | Compartir una observación (JSON + foto) si hay internet |
| Diseño | Tema noche (por defecto) / día, íconos de luna, estrellas y nubes, botones grandes para uso en campo |

## 🔐 Privacidad y almacenamiento

- Base de datos **SQLite** local (`sqflite`), archivo `cielo_obs.db`, con índices en `fecha_hora` y `categoria`.
- Fotos y audios en el **almacenamiento interno privado** de la app (`/data/data/<app>/app_flutter/media`), no visibles para otras apps.
- `android:allowBackup="false"`: los datos no se copian a la nube de Google.
- Al borrar una observación se eliminan también sus archivos; las grabaciones descartadas se limpian.
- El permiso `INTERNET` solo se usa para el mapa en línea y compartir (opcionales). **Todo lo demás funciona en modo avión.**

### Tablas

- `observacion(id, titulo, fecha_hora, lat, lng, precision_m, ubicacion_texto, duracion_seg, categoria, condiciones_cielo, direccion, altura, descripcion, foto_path, audio_path, creado_en)`
- `perfil(id = 1, nombre, apellido, matricula, foto_path, frase)`

## 🧱 Estructura del código

```
lib/
├── main.dart                 # Arranque, tema, idioma español
├── config.dart               # Nombre de la app, MATRÍCULA, versión
├── theme.dart                # Paleta noche / día
├── models/                   # Observacion, Perfil, Catalogos (categorías, cielo, atajos)
├── data/
│   ├── db.dart               # SQLite: CRUD, filtros, perfil, borrado total
│   └── media_store.dart      # Archivos de foto/audio en almacenamiento privado
├── services/                 # GPS, estado global + "Borrar todo", exportar/compartir
├── screens/                  # Listado, formulario, detalle, acerca de, editar perfil
└── widgets/                  # Tarjeta, mapa offline, grabador/reproductor, diálogo de borrado
tool/generate_icon.py         # Genera el ícono con nombre + matrícula
assets/icon/                  # Ícono fuente
```

## 🛠️ Versiones

- Flutter 3.47.7 / Dart 3.13.5 (canal stable)
- Android: `compileSdk 36`, `targetSdk 36`, `minSdk 24` (Android 7.0+)
- JDK 17

| Paquete | Versión | Uso |
|---|---|---|
| sqflite | 2.4.6 | Base de datos local |
| path_provider / path | 2.1.6 / 1.9.1 | Rutas de archivos |
| geolocator | 14.1.2 | GPS |
| image_picker | 1.2.4 | Foto |
| record | 7.2.0 | Grabar nota de voz |
| audioplayers | 6.8.1 | Reproducir nota de voz |
| flutter_map / latlong2 | 8.4.0 / 0.10.1 | Mapa en línea (opcional) |
| intl | 0.20.3 | Fechas en español |
| share_plus | 13.3.1 | Compartir (opcional) |
| flutter_launcher_icons (dev) | 0.14.4 | Ícono |

## 📲 Instalación

**Desde el APK:** copiar `cielo_obs_20241234.apk` al teléfono, abrirlo y permitir "instalar apps de origen desconocido".

**Desde el código (Android Studio):**
1. `File > Open` → carpeta `cielo_obs` (con el plugin de Flutter instalado).
2. Elegir el emulador o teléfono y pulsar ▶ Run.
3. APK: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`.

## 📖 Guía rápida de uso

1. **Acerca de → Configurar mi perfil**: foto, nombre, apellido, matrícula y frase.
2. **Nueva observación**: toca un atajo (ej. "Halo solar") o escribe el título; la fecha ya es "ahora".
3. Pulsa 🎯 para capturar GPS (o escribe el lugar), elige condiciones del cielo y dirección.
4. Añade foto y/o nota de voz si quieres y pulsa **Guardar observación**.
5. En el listado usa ⚙️ **Filtros** (fecha, categoría, lugar). Toca una tarjeta para ver el detalle y el mapa.
6. Al terminar la jornada: 🗑️ **Borrar todo** → escribe `BORRAR` → confirmar.

## 🏷️ Cambiar la matrícula

1. `lib/config.dart` → `matricula`.
2. `android/app/src/main/AndroidManifest.xml` → `android:label="cielo_obs_XXXXXXXX"`.
3. Regenerar el ícono:
   ```
   python tool/generate_icon.py XXXXXXXX
   dart run flutter_launcher_icons
   ```
4. `flutter build apk --release`.
=======
# clima
>>>>>>> 816ead36f68906404c7cd90bd9bac61ef9abb68d
