# Recuperación ante problemas — Santa Teresita

Qué hacer si algo se pierde o se rompe. Ordenado de lo más probable a lo menos.
Importante: volver atrás el código no devuelve los datos; por eso cada caso dice qué pasa con la base.

## 1. Se borraron o cambiaron datos por error
- Todo cambio de ventas, pagos, clientes, trabajadores, productos, furgones, ajustes y rutas queda en
  `auditoria_movimientos` con el estado **anterior** (`datos_anteriores`) y quién lo hizo.
- Buscar el registro: `supabase/consultas/buscar_por_id.sql`, o
  `select * from auditoria_movimientos where registro_id = 'ID' order by fecha;`
- Con `datos_anteriores` se restauran los valores a mano (SQL Editor) y se verifican las 68 pruebas.

## 2. Respaldo de la base (hacerlo antes de que haga falta)
- **Plan gratis de Supabase:** no tiene respaldos descargables y el proyecto se pausa tras 7 días sin uso.
  Respaldo manual semanal (la cadena de conexión está en *Project Settings > Database > Connection string*):
  ```bash
  pg_dump "postgresql://postgres:CLAVE@HOST:5432/postgres" -Fc -f respaldo_AAAA-MM-DD.dump
  ```
  Guardar el archivo fuera del notebook (Drive, disco externo). **Nunca** subirlo a GitHub.
- **Plan Pro:** respaldos diarios automáticos en *Database > Backups*.

## 3. La base se perdió o hay que montarla en otro proyecto
1. Proyecto nuevo en Supabase.
2. Correr `supabase/migrations/` en orden y desplegar las Edge Functions (ver `docs/deploy.md`).
3. Restaurar los datos del último respaldo:
   ```bash
   pg_restore --data-only --disable-triggers -d "postgresql://postgres:CLAVE@HOST_NUEVO:5432/postgres" respaldo.dump
   ```
4. Si cambió el proyecto: actualizar `EXPO_PUBLIC_SUPABASE_URL` / `EXPO_PUBLIC_SUPABASE_KEY` en EAS y publicar
   una actualización o un build nuevo.
5. Verificar: 68 PASA y entrar con un RUT.

## 4. El proyecto de Supabase está pausado
- Entrar a supabase.com > el proyecto > **Restore project**. Tarda unos minutos; los datos se mantienen.

## 5. Una actualización dejó la app con errores
- Publicar de nuevo la versión anterior que funcionaba:
  ```bash
  eas update:list --branch preview
  eas update:republish --group ID_DEL_GRUPO_ANTERIOR
  ```
  Los teléfonos la reciben al abrir la app. Luego corregir el error y publicar normal.

## 6. Se perdió el notebook o la clave de firma
- El código está en GitHub (`ffwrmz/StaTeresita`).
- La clave de firma del APK está guardada en EAS (*expo.dev > Credentials*); sin ella no se puede actualizar
  la app instalada. Descargar una copia de respaldo con `eas credentials`.
- La clave de Google Maps está en EAS y en Google Cloud Console.

## 7. Un trabajador perdió el teléfono o se fue
- Gerente: **Trabajadores > Desactivar**. La sesión se cierra en ese teléfono y no puede volver a entrar.
- Lo que tenía sin enviar (sin señal) se pierde; revisar con él qué ventas o pagos faltan.

## 8. No se puede iniciar sesión con RUT
- Revisar que la Edge Function `login-rut` esté desplegada y con **Verify JWT desactivado**.
- Revisar que el trabajador esté **activo** y tenga el RUT bien puesto (Trabajadores).

