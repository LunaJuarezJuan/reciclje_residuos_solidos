# Sistema de Seguimiento de Control de Residuos Sólidos UPT

Aplicación móvil desarrollada en Flutter para la gestión y seguimiento de la recolección de residuos sólidos en la Universidad Privada de Tacna.

## Características

### Para Administradores
- ✅ Crear puntos de reciclaje en el campus UPT
- ✅ Diseñar rutas de recolección
- ✅ Verificar cumplimiento de rutas
- ✅ Registrar datos reales del proceso
- ✅ Evaluar resultados (tiempos, eficiencia)
- ✅ Ver estadísticas por facultad y escuela

### Para Estudiantes
- ✅ Ver mapa con todos los puntos de reciclaje
- ✅ Calcular distancia y tiempo a cada punto
- ✅ Ubicación en tiempo real
- ✅ Información detallada de cada punto

## Tecnologías Utilizadas

- **Flutter** - Framework de desarrollo
- **Firebase** - Backend y autenticación
  - Firebase Auth
  - Cloud Firestore
  - Firebase Storage
- **Google Maps** - Visualización de mapas
- **Provider** - Gestión de estado
- **Geolocator** - Servicios de ubicación

## Configuración Inicial

### 1. Requisitos Previos

- Flutter SDK instalado
- Dart SDK instalado
- Android Studio o VS Code
- Cuenta de Firebase

### 2. Instalar Dependencias

```bash
flutter pub get
```

### 3. Configuración de Firebase

El proyecto ya está configurado con Firebase. Si necesitas reconfigurarlo:

```bash
# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurar Firebase
flutterfire configure --project=bdevm3u
```

### 4. Configuración de Android

Edita el archivo `android/app/src/main/AndroidManifest.xml` y agrega tu API Key de Google Maps:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="TU_API_KEY_AQUI"/>
```

Para obtener una API Key:
1. Ve a https://console.cloud.google.com/
2. Crea o selecciona un proyecto
3. Habilita "Maps SDK for Android"
4. Crea credenciales (API Key)

### 5. Configuración de Permisos

Los permisos ya están configurados en `AndroidManifest.xml`:
- Ubicación (ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION)
- Internet

## Ejecutar la Aplicación

### En Android

```bash
flutter run
```

### En modo debug

```bash
flutter run --debug
```

### En modo release

```bash
flutter run --release
```

## Estructura del Proyecto

```
lib/
├── models/              # Modelos de datos
│   ├── user_model.dart
│   ├── recycling_point.dart
│   ├── collection_route.dart
│   └── collection_record.dart
├── providers/           # Gestión de estado
│   ├── auth_provider.dart
│   ├── recycling_provider.dart
│   ├── route_provider.dart
│   └── statistics_provider.dart
├── services/            # Servicios de Firebase y ubicación
│   ├── recycling_point_service.dart
│   ├── route_service.dart
│   ├── collection_service.dart
│   └── location_service.dart
├── screens/             # Pantallas de la aplicación
│   ├── auth/
│   │   └── login_screen.dart
│   ├── admin/
│   │   └── admin_dashboard.dart
│   └── student/
│       └── student_dashboard.dart
└── main.dart           # Punto de entrada
```

## Usuarios de Prueba

### Administrador
- Email: admin@upt.edu.pe
- Password: admin123

### Estudiante
- Email: estudiante@upt.edu.pe
- Password: estudiante123

## Funcionalidades Implementadas

### ✅ Fase 1 - CASO 1: Seguimiento de Control de Residuos Sólidos

- [x] Autenticación de usuarios (Admin/Estudiante)
- [x] Creación de puntos de reciclaje
- [x] Visualización de puntos en mapa
- [x] Cálculo de distancia y tiempo
- [x] Gestión de rutas de recolección
- [x] Estadísticas por facultad/escuela
- [x] Dashboard de administrador
- [x] Dashboard de estudiante

### 🚧 Pendiente

- [ ] Crear pantalla de creación de puntos
- [ ] Crear pantalla de creación de rutas
- [ ] Implementar verificación de rutas en tiempo real
- [ ] Registro fotográfico de recolección
- [ ] Gráficos de estadísticas
- [ ] Exportación de reportes

## Solución de Problemas

### Error: "flutterfire command not found"

```bash
# Agregar Pub Cache al PATH
$env:Path += ";$env:LOCALAPPDATA\Pub\Cache\bin"

# O ejecutar directamente
& "$env:LOCALAPPDATA\Pub\Cache\bin\flutterfire.bat" configure
```

### Error: "Google Maps no se muestra"

1. Verifica que la API Key esté configurada
2. Asegúrate de habilitar "Maps SDK for Android" en Google Cloud Console
3. Verifica los permisos de ubicación

### Error: "Location permissions denied"

La app solicitará permisos en tiempo de ejecución. Asegúrate de otorgarlos cuando se soliciten.

## Próximos Pasos

1. Implementar las pantallas de creación pendientes
2. Agregar funcionalidad de navegación en el mapa
3. Implementar sistema de notificaciones
4. Agregar soporte para iOS
5. Implementar reportes en PDF

## Contribuir

Este proyecto es parte del curso de desarrollo móvil de la UPT.

## Licencia

Este proyecto es de uso académico para la Universidad Privada de Tacna.

## Contacto

Para soporte o consultas sobre el proyecto, contactar al administrador del sistema.
