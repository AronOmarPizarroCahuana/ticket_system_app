# Ticket System App

Aplicación móvil en Flutter para la gestión de tickets.

---

## Configuración antes de correr

### Cambiar la IP del backend

Abre el archivo `lib/core/constants/api_constants.dart` y actualiza esta línea con la IP de tu laptop:

```dart
static const String baseUrl = 'http://TU_IP:8080/api';
```

Para saber tu IP, abre una terminal y ejecuta:

```bash
# Windows
ipconfig
# Busca "Adaptador Wi-Fi" -> "Dirección IPv4"

# Mac / Linux
ifconfig
# Busca en "en0" -> "inet"

## Cómo correr la app

**Requisitos**
- Flutter instalado
- Backend corriendo en `localhost:8080`
- Celular conectado por cable USB con depuración USB activada

**Pasos**

1. Instalar dependencias:
```bash
flutter pub get
```

2. Verificar que el celular esté detectado:
```bash
flutter devices
```

3. Correr la app:
```bash
flutter run
```

**Comandos mientras la app corre**

- `r` — hot reload
- `R` — hot restart
- `q` — salir

---

## Solución de problemas

**La app no conecta al backend**
- Confirma que el backend esté corriendo en `localhost:8080`
- Verifica que la IP en `api_constants.dart` sea correcta
- Confirma que el celular y la laptop estén en el mismo WiFi

**El celular no aparece con `flutter devices`**
- Activa la depuración USB en ajustes del celular
- Acepta el permiso de depuración que aparece en pantalla
- Prueba con otro cable USB

**Error de dependencias**
```bash
flutter clean
flutter pub get
```