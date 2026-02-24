# 🏢 Sistema de Selección de Sucursal y Stock

## Descripción

Se ha implementado un sistema completo para seleccionar una sucursal y consultar el stock asociado a esa sucursal.

## Cambios Realizados

### 1. **Nuevas Entidades**

#### [Sucursal.dart](lib/Entities/sucursal.dart)
- Clase que representa una sucursal con `id`, `nombre`, `direccion` y `ciudad`
- Método `fromJson()` para parsear datos del API

### 2. **Nuevos Servicios**

#### [SucursalService.dart](lib/Services/sucursal_service.dart)
```dart
// Obtener lista de sucursales desde el API
List<Sucursal> sucursales = await SucursalService.obtenerSucursales();
```

#### [StockService.dart](lib/Services/stock_service.dart)
```dart
// Obtener stock de una sucursal específica
List<dynamic> stock = await StockService.obtenerStockPorSucursal(sucursalId);

// Obtener stock de la sucursal actualmente seleccionada
List<dynamic> stockActual = await StockService.obtenerStockActual();
```

### 3. **Actualización de UserSession**

[user_session.dart](lib/Services/user_session.dart)
- Agregado atributo `sucursalSeleccionada` (Sucursal?)
- Nuevo método `setSucursal()` para guardar la sucursal seleccionada en SharedPreferences
- Automática persistencia y carga de la sucursal al iniciar la app

### 4. **Nuevos Widgets**

#### [SelectorSucursal.dart](lib/Presentation/auth/selector_sucursal.dart)
- Widget StatefulWidget que muestra lista de sucursales
- Permite seleccionar una sucursal
- Guarda la selección automáticamente
- Muestra indicador visual de la sucursal actualmente seleccionada

Uso:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => SelectorSucursal(
      onSucursalSeleccionada: (sucursal) {
        print('Sucursal seleccionada: ${sucursal.nombre}');
      },
    ),
  ),
);
```

#### [VistaStock.dart](lib/Presentation/Rol/vista_stock.dart)
- Widget que muestra el stock de la sucursal seleccionada
- Permite cambiar de sucursal y recargar automáticamente
- Incluye manejo de errores y estados de carga

### 5. **Actualización de Ingreso.dart**

[ingreso.dart](lib/Presentation/auth/ingreso.dart)
- Agregada sección que muestra la sucursal seleccionada
- Botón "Cambiar Sucursal" que abre el selector

## 🔄 Flujo de Uso

```
Login Exitoso
    ↓
UserSession.setUser() + UserSession.setSucursal()
    ↓
Dashboard (Ingreso.dart)
    ↓
Usuario puede ver sucursal seleccionada
    ↓
Click en "Cambiar Sucursal"
    ↓
SelectorSucursal abre lista
    ↓
Usuario selecciona sucursal
    ↓
UserSession.sucursalSeleccionada se actualiza
    ↓
Stock se recarga con datos de nueva sucursal
```

## 📱 Ejemplo de Integración

### En tu página de stock o inventario:

```dart
import 'package:tiendaapp/Services/stock_service.dart';
import 'package:tiendaapp/Services/user_session.dart';

// En tu widget
@override
void initState() {
  super.initState();
  _cargarStock();
}

void _cargarStock() async {
  try {
    final stock = await StockService.obtenerStockActual();
    setState(() {
      // actualizar estado con stock
    });
  } catch (e) {
    print('Error: $e');
  }
}

// En build()
FutureBuilder<List<dynamic>>(
  future: StockService.obtenerStockActual(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }
    
    if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}');
    }
    
    final items = snapshot.data ?? [];
    
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          title: Text(item['nombre']),
          trailing: Text('Stock: ${item['cantidad']}'),
        );
      },
    );
  },
)
```

## 🔐 API Esperado

El servidor debe proporcionar:

### GET `/api/sucursales/`
```json
[
  {
    "id": 1,
    "nombre": "Sucursal Central",
    "direccion": "Calle Principal 123",
    "ciudad": "La Paz"
  },
  ...
]
```

### GET `/api/stock/?sucursal_id=1`
```json
[
  {
    "id": 1,
    "codigo": "PROD001",
    "nombre": "Producto 1",
    "cantidad": 50,
    "precio": 100.00
  },
  ...
]
```

## 💾 Persistencia

- La sucursal seleccionada se guarda automáticamente en `SharedPreferences`
- Se restaura al iniciar la app
- Se limpia al hacer logout

## ✅ Notas Importantes

1. **Token de Autenticación**: Todos los servicios usan el token de `UserSession.token`
2. **Validación**: `StockService.obtenerStockActual()` valida que haya una sucursal seleccionada
3. **Manejo de Errores**: Los servicios lanzan excepciones descriptivas
4. **Estado**: Se persiste automáticamente en el dispositivo
