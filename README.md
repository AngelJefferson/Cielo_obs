# 🌌 Observaciones del Cielo (`cielo_obs`)

Aplicación móvil **100 % offline** desarrollada en Flutter para observadores del cielo en la República Dominicana. Permite documentar fenómenos visibles (nubes, fases lunares, meteoros, halos, satélites, aves, entre otros) almacenando registros en una base de datos local junto con fotografía, nota de voz y coordenadas GPS.

> **Proyecto académico:** Tareas 9 y 10 · Introducción al Desarrollo de Aplicaciones Móviles · **Instituto Tecnológico de Las Américas (ITLA)**

---

## ✨ Funcionalidades principales

- **Registro completo de observaciones:** Título, fecha y hora, coordenadas GPS o ubicación manual, duración estimada, categoría, condiciones del cielo, descripción detallada, fotografía (cámara o galería) y nota de voz (`.m4a`).
- **Búsqueda y filtrado dinámico:** Filtrado combinado por **rango de fechas**, **categoría** y **lugar** (sector, municipio o provincia).
- **Vista de detalle enriquecida:** Visualización de todos los metadatos, fotografía ampliable, reproductor de audio integrado y mapa interactivo (con respaldo de coordenadas en modo sin conexión).
- **Gestión y exportación:** Edición y eliminación individual de registros, además de exportación de observaciones en formato JSON.
- **Perfil del observador (*Acerca de*):** Muestra fotografía, nombre completo, matrícula y frase motivadora personalizable desde la interfaz.
- **Borrado seguro (*Borrar Todo*):** Eliminación completa de registros en SQLite y limpieza de archivos multimedia locales mediante doble confirmación.
- **Interfaz adaptativa:** Tema visual noche/día inspirado en la observación astronómica.

---

## 📡 Funcionamiento Offline

Toda la operativa principal de la aplicación (**registro, consulta, SQLite, cámara/galería, grabación/reproducción de audio, GPS, filtros y borrado**) opera **sin necesidad de conexión a internet**. Únicamente la carga de teselas del mapa (`flutter_map`) y la función opcional de compartir (`share_plus`) hacen uso de red cuando está disponible.

---

## 🛠️ Requisitos del entorno

| Herramienta | Versión recomendada |
| :--- | :--- |
| **Flutter SDK** | `3.22` o superior (canal `stable`) |
| **Dart SDK** | `>= 3.3.0 < 4.0.0` |
| **Android** | `minSdk 23` · `compileSdk 34+` |

---

## 📦 Dependencias y librerías

| Paquete | Propósito |
| :--- | :--- |
| `sqflite`, `path`, `path_provider` | Persistencia local en SQLite y gestión de rutas internas |
| `image_picker` | Captura desde cámara y selección desde galería |
| `geolocator` | Obtención de coordenadas geográficas (latitud/longitud) |
| `record` (`^6.1.2`) | Grabación de notas de voz en formato `.m4a` |
| `audioplayers` | Reproducción local de notas de voz |
| `permission_handler` | Gestión de permisos en tiempo de ejecución (cámara, micrófono, ubicación) |
| `flutter_map`, `latlong2` | Visualización de ubicación en mapa |
| `share_plus` (`^10.1.4`) | Exportación y compartición de observaciones |
| `intl`, `flutter_localizations` | Formateo de fechas y localización en español (`es`) |
| `flutter_launcher_icons` | Generación de íconos de lanzamiento para Android |

---

## 🏗️ Arquitectura y estructura del proyecto

La aplicación sigue una separación por capas con flujo unidireccional:  
**`UI (Screens/Widgets) → Controller (ChangeNotifier) → Repository → Database (SQLite)`**

```text
lib/
├── main.dart                  # Inicialización de BD local y configuración de idioma
├── app.dart                   # Configuración de MaterialApp, rutas y temas
├── core/
│   ├── constants/             # Constantes de dominio (app_constants) y esquema BD (db_constants)
│   ├── theme/                 # Definición de temas noche/día (app_theme)
│   ├── utils/                 # Utilidades de fechas y limpieza de archivos locales
│   └── services/              # Servicios de permisos, GPS, audio y cámara/galería
├── data/
│   ├── database/              # Instancia singleton y creación de tablas SQLite (app_database)
│   ├── models/                # Modelos de datos (Observacion, Perfil)
│   └── repositories/          # Capa de acceso y consulta a datos
└── presentation/
    ├── controllers/           # Gestión de estado reactivo (observaciones_controller)
    ├── screens/               # Pantallas: home, form, detail, about
    └── widgets/               # Componentes reutilizables: tarjeta, filtros, audio, mapa