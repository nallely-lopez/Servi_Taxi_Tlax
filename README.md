# ServiTlax

Aplicación móvil para cotizar y solicitar transporte local en Tlaxiaco, Oaxaca.
Proyecto de la asignatura **Desarrollo de Aplicaciones Móviles** – TecNM Campus Tlaxiaco.

## Descripción

**ServiTlax** es una aplicación para Android hecha con Flutter que permite cotizar y solicitar transporte local (mototaxi, moto rápido y taxi) con un precio claro antes de viajar. Tiene dos roles:

- **Pasajero:** elige un servicio, el origen y el destino, recibe la cotización, confirma el viaje y lo sigue en *Mis viajes*.
- **Conductor:** ve las solicitudes pendientes, las acepta, y después cancela o finaliza los viajes aceptados.

Los datos se guardan en **MySQL** y la app los obtiene de una **API REST propia hecha con Dart Frog**. Todo funciona de forma local (la API corre en la misma computadora que el emulador).

### Estados de un viaje

```
pendiente  ──(conductor acepta)──▶  aceptado  ──(conductor finaliza)──▶  completado
    ▲                                   │
    └──────(conductor cancela)──────────┘
```

Cotización: **total = tarifa base + km × precio por km**.

| Servicio | Capacidad | Tarifa base | Precio por km |
| --- | --- | --- | --- |
| Mototaxi | 3 | $10.00 | $5.00 |
| Moto Rápido | 1 | $12.00 | $6.50 |
| Taxi Rápido | 4 | $20.00 | $9.00 |

## Capturas

| Login | Inicio | Cotización | Mis viajes | Solicitudes (conductor) |
| --- | --- | --- | --- | --- |
| ![Login](docs/diseno/screen_login.png) | ![Inicio](docs/diseno/screen_inicio.png) | ![Cotización](docs/diseno/screen_cotizacion.png) | ![Mis viajes](docs/diseno/screen_mis_viajes.png) | ![Solicitudes](docs/diseno/screen_solicitudes.png) |

Capturas del prototipo. Todas las pantallas están en [`docs/diseno/`](docs/diseno/).

## Estado del proyecto

| Parte | Estado |
| --- | --- |
| App: 13 pantallas, tema claro/oscuro y navegación | ✅ Terminada |
| Base de datos MySQL (`database/01` a `04`) | ✅ Terminada |
| API: `/salud`, catálogo (`/servicios`, `/lugares`, `/rutas`) | ✅ Terminada |
| API: usuarios (`/auth/login`, `/auth/registro`, `/usuarios/[id]`) | ✅ Terminada |
| API: viajes (crear, listar, aceptar, cancelar, finalizar) | ✅ Terminada |
| App conectada a la API (login, registro, catálogo, viajes) | ✅ Terminada |

## Tecnologías y versiones

| Parte | Tecnología | Versión |
| --- | --- | --- |
| App móvil | Flutter / Dart | Flutter 3.47.2 · Dart 3.13.2 |
| Peticiones HTTP | paquete `http` | ^1.6.0 |
| API REST | Dart Frog (CLI) | dart_frog ^1.1.0 · CLI 1.2.15 |
| Conexión a MySQL | `mysql_dart` · `dotenv` | ^4.0.1 · ^4.2.0 |
| Base de datos | MySQL | 8.4.10 |
| Emulador | Android SDK · Pixel 4 XL (Android 34) | SDK 36.0.0 |
| Prototipo | Lovable | [Demo](https://pixel-perfect-replay-94229.lovable.app/viajes) |
| Control de versiones | Git y GitHub | Git 2.55.0 |

Versiones del equipo de desarrollo (Fedora 44).

## Estructura del repositorio

```
servi_taxi_tlax/
├── lib/                         App Flutter
│   ├── main.dart
│   ├── core/                    constantes, tema, navegación, servicios y utilidades
│   ├── features/
│   │   ├── login/               Splash, Login y Registro
│   │   ├── servicios/           Inicio y Detalle del servicio
│   │   ├── viajes/              Recorrido, Cotización, Confirmación y Mis viajes
│   │   ├── conductor/           Solicitudes, Detalle de la solicitud y Viajes aceptados
│   │   └── perfil/              Perfil y apariencia (tema)
│   └── shared/widgets/          widgets reutilizables (ServiAppBar, TarjetaViaje…)
├── assets/                      datos JSON de ejemplo y fuente Poppins
├── api/                         API REST con Dart Frog
│   ├── routes/                  un archivo por endpoint
│   └── lib/                     conexión a MySQL, consultas y DTO
├── database/                    scripts SQL (ejecutar en orden: 01 → 04)
├── test/                        pruebas de la app
└── docs/                        capturas y documentación
```

Cada carpeta de `features/` se divide en `models/` (forma de los datos), `services/` (van por los datos), `repositories/` (lo que usan las pantallas), `screens/` y `widgets/`.

## Cómo ejecutar el proyecto

Requisitos: Flutter SDK, Android SDK con un emulador (Pixel 4 XL), MySQL 8 y Dart Frog CLI (`dart pub global activate dart_frog_cli`).

### 1. Base de datos

Crear la base y el usuario de la API (como `root`):

```sql
CREATE DATABASE servitlax CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER 'servitlax_api'@'localhost' IDENTIFIED BY 'tu_contraseña';
GRANT ALL PRIVILEGES ON servitlax.* TO 'servitlax_api'@'localhost';
```

Crear las tablas y los datos de ejemplo, **en este orden**:

```bash
mysql -u servitlax_api -p servitlax < database/01_usuarios.sql
mysql -u servitlax_api -p servitlax < database/02_servicios_viajes.sql
mysql -u servitlax_api -p servitlax < database/03_datos_usuarios.sql
mysql -u servitlax_api -p servitlax < database/04_datos_servicios_viajes.sql
```

### 2. API

```bash
cd api
cp .env.example .env      # escribir la contraseña de servitlax_api en DB_PASSWORD
dart pub get
dart_frog dev
```

Comprobar: `curl http://localhost:8080/salud` → `{"ok":true,"bd":"conectada","usuarios":5}`.

> `api/.env` contiene la contraseña y **no se sube** a GitHub (está en `.gitignore`).

### 3. App

Con la API corriendo y el emulador abierto, en otra terminal desde la raíz del proyecto:

```bash
flutter pub get
flutter run
```

Desde el emulador, la API se encuentra en `http://10.0.2.2:8080` (así ve el emulador al `localhost` de la computadora). Para ejecutar en el emulador: `flutter run -d emulator-5554`. Si la API no está corriendo, el Splash muestra el error y un botón **Reintentar**.

Usuarios de prueba: `nallely` / `demo123` (pasajero) y `abelardo` / `demo456` (conductor).

## Endpoints de la API

| Método | Ruta | Descripción |
| --- | --- | --- |
| GET | `/salud` | Comprueba la conexión con MySQL |
| GET | `/servicios` | Catálogo con características |
| GET | `/servicios/[id]` | Un servicio (404 si no existe) |
| GET | `/lugares` | Lugares de origen y destino |
| GET | `/rutas` | Distancia y minutos entre lugares |
| POST | `/auth/login` | Inicia sesión (401 si no coincide) |
| POST | `/auth/registro` | Crea una cuenta de pasajero o conductor |
| GET | `/usuarios/[id]` | Datos públicos de un usuario |
| GET | `/viajes` | Lista viajes (filtros `?pasajeroId=`, `?conductorId=`, `?estado=`) |
| POST | `/viajes` | Crea un viaje pendiente; el total lo calcula la API |
| PATCH | `/viajes/[id]/aceptar` | Pendiente → aceptado (guarda el conductor) |
| PATCH | `/viajes/[id]/cancelar` | Aceptado → pendiente (quita el conductor) |
| PATCH | `/viajes/[id]/finalizar` | Aceptado → completado |

Todas las respuestas son JSON con llaves en camelCase. Los errores tienen la forma `{"error": "mensaje"}`; un cambio de estado no permitido responde **409**. Las contraseñas se guardan como hash SHA-256 y nunca se devuelven.

## Forma de trabajo (Git Flow)

```
feature/…  ──▶  develop  ──▶  release  ──▶  main
```

- **main:** solo versiones entregadas, cada una con etiqueta (`v1.0-unidad3`, `v2.0-servitlax`).
- **release:** preparación y pruebas de una entrega.
- **develop:** integración diaria.
- **feature/, fix/, docs/:** una rama por funcionalidad; sale de develop y se borra al unirse.
- Todo entra por **pull request aprobado por el otro integrante**. Las tres ramas principales están protegidas.
- Commits con prefijo: `feat:`, `fix:`, `docs:`, `style:`, `test:`, `chore:`.

## Equipo

| Integrante | Responsabilidad principal |
| --- | --- |
| Lizeth Nallely López García | Splash, Login, Registro, Perfil, Solicitudes y Detalle de la solicitud; estructura y navegación de la app; tabla y datos de usuarios; base de la API, conexión a MySQL y endpoints de usuarios |
| Abelardo Ortiz Ortiz | Inicio, Detalle del servicio, Recorrido, Cotización, Confirmación, Mis viajes y Viajes aceptados; tema y widgets de viajes; tablas y datos de servicios y viajes; endpoints del catálogo y de viajes |
