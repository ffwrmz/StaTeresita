# Santa Teresita

App móvil para la venta puerta a puerta de artículos del hogar (Chile): clientes, rutas diarias con mapa,
ventas desde el furgón, cobros y abonos, inventario, aprobaciones del gerente y auditoría.
Funciona sin conexión y se actualiza sola por internet.

**Versión:** 1.0.0 · **Roles:** gerente (`dueno`) y trabajador/casero (`vendedor`)

## Tecnologías

- **Expo SDK 58** + React Native + TypeScript (expo-router)
- **Supabase**: PostgreSQL con RLS, autenticación, funciones RPC y Edge Functions
- **EAS Build** (APK) y **EAS Update** (actualizaciones por internet)
- Mapas: react-native-maps (Google Maps en Android)

## Estructura

```
src/app/            pantallas (expo-router)
src/components/     componentes reutilizables
src/lib/            lógica: Supabase, rutas, furgones, modo sin conexión (src/lib/offline)
supabase/migrations esquema de la base, en orden (incluye las pruebas SQL)
supabase/functions  Edge Functions: login-rut y gestionar-trabajador
supabase/seeds      datos de prueba y script para borrarlos
supabase/consultas  consultas útiles (buscar por id, borrar la ruta de hoy)
docs/               documentación (puesta en marcha, cambios)
```

## Requisitos

- Node.js 20 o superior y npm
- Una cuenta de Supabase (proyecto nuevo o existente)
- Para probar: un teléfono Android con la APK, o Expo Go (el mapa y las actualizaciones solo funcionan completos en la APK)

## 1. Instalación

```bash
git clone https://github.com/ffwrmz/StaTeresita.git
cd StaTeresita/StaTeresita
npm install
cp .env.example .env    # completar con la URL y la clave pública de Supabase
```

Si no existe `.env`, la app usa los valores de respaldo de `src/lib/supabase.ts` (proyecto de prueba).
Nunca poner la clave `service_role` en la app.

## 2. Base de datos desde cero

1. En **Supabase > SQL Editor**, correr **todos** los archivos de `supabase/migrations/` **en orden de nombre**
   (el primero es `20261109000000_esquema_base.sql`). Se pueden repetir sin duplicar datos.
2. En **Supabase > Edge Functions**, desplegar:
   - `login-rut` (código en `supabase/functions/login-rut/index.ts`) con **Verify JWT desactivado**.
   - `gestionar-trabajador` (código en `supabase/functions/gestionar-trabajador/index.ts`).
3. Crear el **primer gerente**:
   - En **Authentication > Users > Add user**: un correo y una contraseña (el correo es interno; se entra con RUT).
   - En **SQL Editor** (cambiar los datos):
     ```sql
     insert into perfiles (id, nombre, rol, rut)
     select id, 'Nombre del gerente', 'dueno', '12345678-5' from auth.users where email = 'correo@ejemplo.cl';
     ```
4. Entrar a la app con ese RUT y contraseña. Los trabajadores se crean desde la app: **Inicio > Trabajadores**.

### Usuarios y datos de prueba

- Crear desde la app un trabajador de prueba (rol trabajador) con su RUT.
- Datos de ejemplo para el Calendario: `supabase/seeds/datos_prueba_calendario.sql`.
- Antes de operar de verdad: `supabase/seeds/borrar_datos_prueba_total.sql` borra los clientes "(prueba)" y sus ventas.

## 3. Ejecutar en desarrollo

```bash
npx expo start
```
Escanear el QR con Expo Go, o presionar `a` para un emulador Android.

## 4. Pruebas

- **Base de datos (68 pruebas):** en SQL Editor
  ```sql
  select resultado, count(*) from pruebas.todas() group by 1;   -- esperado: PASA 68
  select * from pruebas.todas() where resultado = 'FALLA';      -- detalle si algo falla
  ```
- **Tipos:** `npx tsc --noEmit`

## 5. APK y actualizaciones

- **APK (instalación):** en expo.dev > Builds > Build from GitHub (Android, rama `main`, perfil `preview`), o `eas build -p android --profile preview`.
- **Actualizar los teléfonos sin APK nueva** (cambios de pantallas y lógica): `npm run actualizar -- "qué cambió"`.
  La app avisa "Hay una actualización" y se reinicia. Si se agrega algo nativo, subir `version` en `app.json` y hacer un build nuevo.
- Guía completa: [docs/PUESTA_EN_MARCHA.md](docs/PUESTA_EN_MARCHA.md).

## 6. Demo (10 minutos)

1. **Gerente:** entrar con RUT > Inventario: asignar 1 o 2 trabajadores a un furgón.
2. **Gerente:** Gestión de ruta: asignar clientes de hoy al trabajador (le llega una notificación).
3. **Trabajador:** Mi ruta > ordenar > **Iniciar ruta**; el mapa sigue al teléfono.
4. **Trabajador:** en un cliente, **Registrar venta** (descuenta stock del furgón) y luego **Registrar pago** (baja el saldo).
5. Activar modo avión, registrar otro pago, volver a conectar: se envía solo, sin duplicarse.
6. **Gerente:** Seguimiento (posición y visitas), Historial (planilla de ventas y pagos), Solicitudes (aprobar descuentos).
7. **Trabajador:** **Finalizar ruta del día** (los no visitados pueden pasar a mañana).

## Seguridad

- La app solo usa la clave **pública** de Supabase; los permisos los controla la base con RLS por rol.
- Ventas y pagos solo se registran por las funciones del servidor (`registrar_venta`, `registrar_pago`), que validan ruta, stock, permisos y descuentos.
- Nunca subir el archivo `.env` (está en `.gitignore`). La clave de Google Maps va como variable secreta en EAS (`GOOGLE_MAPS_API_KEY`).

## Documentación

- [docs/PUESTA_EN_MARCHA.md](docs/PUESTA_EN_MARCHA.md): instalación en los teléfonos y despliegue
- [docs/CAMBIOS_APP.txt](docs/CAMBIOS_APP.txt): funcionalidades explicadas en simple

