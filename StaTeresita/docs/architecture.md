# Arquitectura — Santa Teresita v1.0.0

Documento para quien mantenga o extienda la app. Explica las piezas, cómo se comunican, dónde están las reglas
de negocio y por qué se tomaron las decisiones principales. Instalación: [deploy.md](deploy.md).

## 1. Vista general

- **App móvil** (Expo SDK 58, React Native, TypeScript, expo-router). Corre en Android como APK. Habla
  directamente con Supabase usando la clave **pública**; no hay un servidor propio intermedio.
- **Supabase**:
  - **PostgreSQL** con **RLS** (reglas por fila según el rol del usuario).
  - **Funciones RPC** (`SECURITY DEFINER`) donde viven las reglas de negocio críticas: `registrar_venta`,
    `registrar_pago`, `registrar_cliente`, `iniciar_mi_ruta`, `finalizar_mi_ruta`, `ejecutar_accion_offline`, etc.
  - **Edge Functions** (Deno): `login-rut` (inicio de sesión con RUT) y `gestionar-trabajador`
    (crear/activar/desactivar/eliminar trabajadores y cambiar su contraseña). Usan la clave de servicio, que nunca sale de Supabase.
  - **Auth**: cuentas con correo interno (`<rut>@stateresita.app`); el usuario solo ve su RUT.
- **EAS Build** (APK) y **EAS Update** (actualizaciones de JavaScript por internet, canal `preview`).
- **Servicios externos**: Google Maps (mapa en Android) y OSRM público (cálculo del camino en auto).

```mermaid
flowchart LR
  subgraph Telefono["Teléfono Android (APK)"]
    UI["Pantallas<br/>src/app"] --> LIB["Lógica<br/>src/lib"]
    LIB --> OFF["Capa sin conexión<br/>src/lib/offline<br/>(caché + cola)"]
    OFF --> AS[("AsyncStorage")]
  end
  OFF -->|"REST / RPC<br/>clave pública + JWT"| PG
  LIB -->|"Edge Functions"| EF
  subgraph Supabase
    AUTH["Auth"]
    EF["Edge Functions<br/>login-rut<br/>gestionar-trabajador"]
    PG[("PostgreSQL<br/>RLS + RPC + triggers<br/>de auditoría")]
    EF --> AUTH
    EF --> PG
  end
  UI --> GM["Google Maps"]
  LIB --> OSRM["OSRM<br/>(camino en auto)"]
  EASU["EAS Update"] -.->|"JS nuevo al abrir la app"| UI
```

## 2. Estructura del código

| Carpeta | Contenido |
|---|---|
| `src/app/` | Pantallas (cada archivo es una ruta de expo-router). Ej.: `registrar-venta.tsx`, `gestion-ruta.tsx`, `ajustes.tsx` |
| `src/components/` | Componentes reutilizables: mapa, pantalla de ruta (`ruta/PantallaRuta.tsx`), aviso de sincronización (`EstadoSync.tsx`), aviso de actualización, cambio de contraseña |
| `src/lib/` | Acceso a datos y reglas de la app: `rutas.ts`, `furgones.ts`, `ajustes.ts`, `clave.ts`, `rut.ts`, `supabase.ts` |
| `src/lib/offline/` | Modo sin conexión: `fetchOffline.ts` (intercepta las llamadas), `cola.ts` (caché y cola), `red.ts` (estado de la red) |
| `supabase/migrations/` | Esquema completo, en orden (incluye las 68 pruebas en el esquema `pruebas`) |
| `supabase/functions/` | Edge Functions |

## 3. Flujo de una venta (con y sin conexión)

```mermaid
sequenceDiagram
  actor C as Casero
  participant A as App (registrar-venta)
  participant O as Capa sin conexión
  participant DB as Supabase (RPC)
  C->>A: Registrar venta
  A->>O: rpc/registrar_venta
  O->>O: Guarda la acción en la cola (id propio)
  alt Hay señal
    O->>DB: ejecutar_accion_offline(id, 'registrar_venta', args)
    DB->>DB: ¿id ya aplicado? → devuelve el resultado guardado
    DB->>DB: registrar_venta: valida ruta, permisos, descuento y stock;<br/>crea venta + productos, descuenta stock, pago inicial (una transacción)
    DB-->>O: id de la venta (o error con motivo)
    O-->>A: Respuesta real; la acción sale de la cola
  else Sin señal
    O-->>A: "Venta guardada sin conexión"; se muestra como hecha
    Note over O: Al volver la señal (o cada 30 s) se envía en orden.<br/>Si la base la rechaza queda "No se pudo subir" con el motivo.
  end
```

## 4. Modelo de datos principal

```mermaid
erDiagram
  perfiles ||--o{ ventas_pedidos : "vende"
  clientes ||--o{ ventas_pedidos : "compra"
  ventas_pedidos ||--o{ venta_items : "contiene"
  ventas_pedidos ||--o{ pagos : "se abona"
  productos ||--o{ venta_items : ""
  ubicaciones_inventario ||--o{ inventario_stock : "guarda"
  productos ||--o{ inventario_stock : ""
  ubicaciones_inventario ||--o{ furgon_trabajadores : "furgón"
  perfiles ||--o| furgon_trabajadores : "va en"
  jornadas ||--o{ ruta_paradas : "día"
  clientes ||--o{ ruta_paradas : "se visita"
  perfiles ||--o{ ruta_paradas : "ruta de"
  jornadas ||--o{ jornada_vendedores : "inicio/fin"
  clientes }o--|| direcciones : "vive en"
```

| Tabla | Para qué |
|---|---|
| `perfiles` | Usuarios de la app: nombre, rol (`dueno` gerente / `vendedor` casero), RUT, activo y permisos |
| `clientes`, `direcciones` (+ comunas, sectores, calles) | Clientes y su dirección por zonas |
| `ventas_pedidos`, `venta_items`, `pagos` | Ventas, productos vendidos y abonos; el saldo baja con un trigger al insertar un pago |
| `productos`, `ubicaciones_inventario`, `inventario_stock`, `inventario_movimientos` | Catálogo, bodega y furgones, stock y su historial |
| `furgon_trabajadores` | Hasta 2 trabajadores por furgón (comparten ruta) |
| `jornadas`, `ruta_paradas`, `jornada_vendedores`, `posiciones_vendedor` | Día de trabajo, clientes a visitar, inicio/fin de cada ruta y GPS |
| `preasignaciones`, `listas_fijas*` | Clientes anotados para días futuros |
| `solicitudes_*` | Correcciones, descuentos e inventario que aprueba el gerente |
| `notificaciones`, `ajustes`, `acciones_offline` | Avisos, configuración general e ids de acciones ya aplicadas (sin conexión) |
| `auditoria_movimientos` | Quién cambió qué, con el antes y el después |

## 5. Seguridad y roles

- **Rol** del usuario: `get_rol_usuario()` (devuelve `null` si está desactivado, así pierde todo acceso).
- **RLS** en todas las tablas: el casero ve y marca su ruta (y la de su compañero de furgón); el gerente ve todo.
- **Sin inserción directa** de ventas ni pagos: solo por `registrar_venta` / `registrar_pago`, que validan
  ruta asignada, permisos, descuentos, stock y deuda en una sola transacción.
- **Auditoría** por triggers (`_auditar`) en ventas, productos vendidos, pagos, clientes, perfiles, productos,
  furgones, ajustes, jornadas y paradas. Solo el gerente puede leerla.
- **Claves**: la app solo tiene la clave pública; la de servicio vive en las Edge Functions; Google Maps como secreto en EAS.
- **Inicio de sesión**: `login-rut` limita los intentos fallidos (bloqueo temporal).

## 6. Decisiones principales

Los IDs DA-xx y ADR-02 corresponden a la guía de la Semana 13.

| Decisión | Alternativa descartada | Motivo | Registro |
|---|---|---|---|
| App → Supabase directo (REST/RPC) | API propia (ej. Express) | Menos piezas que mantener; RLS y RPC cubren permisos y reglas | — |
| Reglas de dinero en RPC transaccionales (`registrar_venta`, `registrar_pago` con abono FIFO) | Insert + update desde la app | La app hacía dos pasos y el saldo podía quedar mal (DEF-01); en la base es todo o nada | DA-02 |
| Modo sin conexión con cola ordenada e ids del teléfono + `ejecutar_accion_offline` | Guardar y reenviar sin control | Reintentar no duplica ventas ni pagos | DA-01 (postergado hasta la estabilización), SPIKE-01 |
| Jornadas y rutas guardadas en Supabase con bloqueo de la ruta iniciada en el servidor | Rutas en la memoria de la app | Se perdían al cerrar la app (DEF-03) | ADR-02, DA-06 |
| Direcciones con coordenadas (latitud/longitud) para el mapa | Ordenar solo por texto de dirección | Resultado de SPIKE-02 | DA-07 |
| El casero solo descarga su ruta y la de su compañero (RLS) | Filtrar en la app | Privacidad (AC-SEC-RUT-01) | DA-05 |
| Auditoría con triggers en la base | Escribir la auditoría desde la app | No depende de que la app lo recuerde (DEF-02) | — |
| Inicio con RUT vía Edge Function | Correo y contraseña | Los trabajadores conocen su RUT; el correo queda interno | — |
| EAS Update para cambios de JavaScript | Una APK nueva por cada cambio | Los teléfonos se actualizan solos | — |

## 7. Limitaciones conocidas

- Solo Android probado; la versión web no se usa (`npm run web` falla al armar las páginas en el servidor).
- OSRM público de demostración para el camino; para uso intensivo conviene un servidor propio (`EXPO_PUBLIC_OSRM_URL`).
- Supabase en plan gratis: se pausa tras 7 días sin uso y no tiene respaldos automáticos (ver [recovery.md](recovery.md)).
- Notificaciones solo con la app abierta (no hay push remoto).
- Sin pruebas automáticas de interfaz; las 68 pruebas cubren la base de datos.
