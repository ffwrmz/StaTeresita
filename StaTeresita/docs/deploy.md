# Santa Teresita: puesta en marcha

Pasos para dejar la app instalada en los teléfonos Android de los trabajadores (APK) y lista para el negocio.
Todos los comandos se corren dentro de la carpeta `StaTeresita`.

## Entorno de referencia
| Elemento | Valor |
|---|---|
| Teléfonos | Android 8 o superior |
| Servidor | Supabase (PostgreSQL, Auth, Edge Functions) |
| Build | EAS Build, perfil `preview` (APK) |
| Actualizaciones | EAS Update, canal `preview`, runtime `1.0.0` |
| Código | `ffwrmz/StaTeresita`, carpeta `StaTeresita/`, tag `v1.0.0` |

## Variables públicas y secretos
| Nombre | Tipo | Dónde va |
|---|---|---|
| `EXPO_PUBLIC_SUPABASE_URL` | Pública | `.env` local y variables de EAS |
| `EXPO_PUBLIC_SUPABASE_KEY` | Pública (clave publishable) | `.env` local y variables de EAS |
| `GOOGLE_MAPS_API_KEY` | **Secreta** | Variable secreta en EAS, nunca en el repo |
| `SUPABASE_SERVICE_ROLE_KEY` | **Secreta** | Solo dentro de Supabase (la usan las Edge Functions), nunca en la app |

## 1. Base de datos (Supabase)

1. Crear un proyecto en <https://supabase.com> (o usar el existente).
2. En **SQL Editor**, correr **todos** los archivos de `supabase/migrations/` **en orden de nombre**
   (el primero es `20261109000000_esquema_base.sql`). Se pueden repetir sin duplicar datos.
   En un proyecto que ya está funcionando, correr solo los que falten.
3. Verificar: `select resultado, count(*) from pruebas.todas() group by 1;` → **PASA 68**.
4. **Edge Functions** (*Deploy a new function > Via Editor*):
   **El nombre del primer campo es la dirección de la función y no se cambia después:** debe ser exactamente `login-rut` y `gestionar-trabajador` (la URL tiene que terminar en `/functions/v1/login-rut`). Si quedó con otro nombre, bórrala y créala de nuevo.
   - `login-rut`: pegar `supabase/functions/login-rut/index.ts` y **desactivar "Verify JWT"**.
   - `gestionar-trabajador`: pegar `supabase/functions/gestionar-trabajador/index.ts` (Verify JWT activado).
5. Crear el primer gerente (ver README, sección 2) y desde la app (**Trabajadores**) crear a los trabajadores con su RUT.

Guía paso a paso para que un tercero monte todo desde cero y registre tiempos: [guia-despliegue-limpio.md](guia-despliegue-limpio.md).

## 2. Cuenta de Expo y proyecto

1. Crear una cuenta gratis en <https://expo.dev>.
2. Instalar la herramienta y entrar:
   ```bash
   npm install -g eas-cli
   eas login
   ```
3. Vincular el proyecto (crea el proyecto en expo.dev y agrega su id a la configuración; hacer commit de ese cambio):
   ```bash
   eas init
   ```

## 3. Clave de Google Maps (obligatoria para el mapa en el APK)

En Expo Go el mapa funciona sin clave, pero en la app instalada no.

1. Entrar a <https://console.cloud.google.com> y crear un proyecto (ej. "Santa Teresita").
2. *APIs y servicios > Biblioteca* → buscar **Maps SDK for Android** → **Habilitar**.
3. *APIs y servicios > Credenciales > Crear credenciales > Clave de API*. Copiarla.
4. Restringir la clave (recomendado): *Restricciones de aplicación > Apps de Android* → agregar
   - nombre del paquete: `cl.santateresita.app`
   - huella SHA-1: la que muestra `eas credentials` (Android > preview/production > Keystore) después del primer build.
   - *Restricciones de API*: solo "Maps SDK for Android".
   (Google pide una tarjeta para activar la cuenta, pero el mapa en apps Android no tiene costo por uso.)
5. Guardar la clave en EAS como variable secreta (no va en el repositorio):
   ```bash
   eas env:create --name GOOGLE_MAPS_API_KEY --value "LA_CLAVE" --environment preview --environment production --visibility secret
   ```

## 4. Variables opcionales (EAS o archivo `.env`)

| Variable | Para qué | Si no se pone |
|---|---|---|
| `EXPO_PUBLIC_SUPABASE_URL` / `EXPO_PUBLIC_SUPABASE_KEY` | Otro proyecto de Supabase | Usa el proyecto actual |
| `EXPO_PUBLIC_OSRM_URL` | Servidor propio de rutas en auto | Usa el servidor público de demostración |
| `EXPO_PUBLIC_MODO_PRUEBAS` = `1` | Mostrar "Depuración del día" en la app instalada | Oculto (solo aparece en desarrollo) |

## 5. Crear el APK y compartirlo

```bash
eas build -p android --profile preview
```

Tarda unos 15 minutos. Al terminar, Expo entrega un **link y un QR**: se envían a los trabajadores, lo abren en el
teléfono, descargan el APK y lo instalan (Android pide permitir "instalar apps de fuentes desconocidas").
Al abrir la app por primera vez, aceptar los permisos de **ubicación** y **notificaciones**.

Para la tienda Google Play (opcional, cuenta de desarrollador USD 25 una vez): `eas build -p android --profile production` y `eas submit -p android`.

## 6. Publicar cambios después

- **Cambios de pantallas, textos y lógica:** `npm run actualizar -- "qué cambió"`.
  Llegan solos a los teléfonos (aviso "Hay una actualización"). No hay que reinstalar.
- **Cambios nativos** (librería nueva, permisos, ícono): subir `version` en `app.json` y hacer un build nuevo
  (`eas build -p android --profile preview` o expo.dev > Builds > Build from GitHub, base directory `StaTeresita`).
- **Cambios en la base:** crear un archivo nuevo en `supabase/migrations/` y correrlo en el SQL Editor;
  después verificar las 68 pruebas.

## 7. Lista antes de operar

- [ ] Migraciones corridas (punto 1) y `select * from pruebas.todas();` con todo en PASA.
- [ ] login-rut desplegada (sin Verify JWT) y gestionar-trabajador actualizada.
- [ ] RUT puesto a todos los trabajadores; probar entrar con RUT.
- [ ] Borrar datos de prueba: correr `supabase/seeds/borrar_datos_prueba_total.sql`.
- [ ] Clave de Google Maps creada y guardada en EAS; el mapa se ve en el APK.
- [ ] Unir el PR #2 a `main` en GitHub y crear la versión `v1.0.0`.
- [ ] Supabase plan gratis: el proyecto **se pausa tras 7 días sin uso** y no tiene respaldos automáticos descargables.
      Con uso diario no se pausa; para el negocio conviene el plan Pro (respaldos diarios) o exportar respaldos
      periódicos (*Database > Backups* o `pg_dump`).
- [ ] Pendiente: servidor de rutas propio (`EXPO_PUBLIC_OSRM_URL`) y, si se necesitan avisos con la app cerrada,
      notificaciones push (requiere este build propio + configurar Firebase en EAS).
