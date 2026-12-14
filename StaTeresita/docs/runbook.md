# Runbook de operación — Santa Teresita

Guía para el gerente o quien dé soporte en el día a día. Cada caso dice: **síntoma** (lo que se ve),
**causa probable**, **qué hacer** y **cómo verificar** que quedó resuelto.
Para instalar o publicar ver [deploy.md](deploy.md). Si se perdieron datos o se cayó algo grande, ver [recovery.md](recovery.md).

## Revisión rápida de salud (2 minutos)

| Qué revisar | Cómo | Señal de que está bien | Cuándo |
|---|---|---|---|
| Base de datos y reglas | Supabase > SQL Editor: `select resultado, count(*) from pruebas.todas() group by 1;` | **PASA 68**, ninguna FALLA | Después de cada cambio en la base y una vez a la semana |
| Proyecto activo | Entrar a supabase.com > el proyecto | No aparece "Paused" | Si la app no carga nada |
| Funciones de inicio de sesión | Supabase > Edge Functions | `login-rut` y `gestionar-trabajador` en estado activo | Si nadie puede entrar |
| Cambios recientes | `select tabla_afectada, accion, usuario_id, fecha from auditoria_movimientos order by fecha desc limit 20;` | Los cambios calzan con lo que hizo el equipo | Ante cualquier duda de "quién cambió esto" |
| Teléfonos con cosas sin subir | En la app, aviso "N por subir" / "no se pudo subir" | No aparece el aviso | Al final del día |

## Escenario de falla demostrado: pérdida de conexión durante un cobro

| | |
|---|---|
| **Falla** | El teléfono queda sin señal (modo avión) mientras el casero registra un pago de $20.000 |
| **Síntoma** | En la pantalla aparece "Sin conexión"; al guardar: "Pago guardado sin conexión. Se subirá solo cuando vuelva la señal."; arriba: "Sin conexión · 1 por subir" |
| **Comportamiento** | La app no se congela; el pago queda en la cola del teléfono y la ficha muestra el saldo como si ya se hubiera cobrado |
| **Recuperación** | Automática: al volver la señal (o cada 30 s) la cola se sube en orden; el id de la acción evita duplicados |
| **Verificación** | En la base: el pago quedó registrado una sola vez a las 11:43 del 13-12-2026 y el saldo de la compra bajó de $24.000 a $4.000 |
| **Evidencia** | [evidence/aceptacion](../evidence/aceptacion/) A-05 (`A-05_pago_sin_conexion.jpg`, `A-05_por_subir.jpg`) |

## Cómo se observa la salud del sistema
- **Base y reglas:** `pruebas.todas()` → PASA 68 (revisión rápida de salud, arriba).
- **Quién cambió qué:** `auditoria_movimientos` (ventas, pagos, clientes, trabajadores, rutas, ajustes).
- **En cada teléfono:** la pastilla de sincronización ("Sin conexión · N por subir", "N no se pudo subir") con el detalle de cada acción y su error.
- **Servidor:** Supabase > Logs (base de datos y Edge Functions) para errores de `login-rut` o `gestionar-trabajador`.
- **Versiones publicadas:** `eas update:list --branch preview`; volver atrás con `eas update:republish` ([recovery.md](recovery.md)).

## Problemas frecuentes

### 1. No puede iniciar sesión
| Síntoma | Causa probable | Qué hacer | Verificar |
|---|---|---|---|
| "RUT o contraseña incorrectos" | RUT mal escrito, contraseña equivocada o trabajador **desactivado** | Gerente: **Trabajadores** > revisar que esté activo y con el RUT correcto. Si olvidó la clave: gerente > **Ajustes** > el trabajador > **Cambiar contraseña** y entregársela en persona | El trabajador entra con su RUT |
| "Demasiados intentos. Espera unos minutos…" | Varios intentos fallidos seguidos (bloqueo de seguridad) | Esperar 10 minutos y probar con la clave correcta | Entra al reintentar |
| Nadie puede entrar | Edge Function `login-rut` caída o con **Verify JWT** activado; o proyecto pausado | Revisar Supabase > Edge Functions > `login-rut` (Verify JWT **desactivado**); ver caso 7 | Un usuario de prueba entra |
| Quiere cambiar su propia contraseña | — | Cada usuario: **Ajustes** (engranaje en el inicio) > **Cambiar mi contraseña** (pide la actual) | Entra con la nueva |
| El trabajador "salió solo" de la app | Fue desactivado (comportamiento esperado) | Si fue un error, reactivarlo en **Trabajadores** | Vuelve a entrar |

### 2. Los teléfonos no reciben una actualización
| Síntoma | Causa probable | Qué hacer | Verificar |
|---|---|---|---|
| No aparece "Hay una actualización" | No se publicó, o se publicó en otro canal | Publicar con `npm run actualizar -- "qué cambió"` (canal `preview`) | `eas update:list --branch preview` muestra la publicación |
| Sigue sin llegar | La app revisa al abrirse (máximo cada 10 min) o el teléfono no tiene señal | Cerrar la app por completo y abrirla con internet; apretar **Reiniciar ahora** | El cambio se ve en la app |
| Nunca llega a un teléfono | Tiene una APK antigua (anterior a EAS Update) o de otra versión nativa | Instalar la APK actual (ver deploy.md, sección 5) | Recibe la siguiente actualización |
| La actualización dejó errores | Error en el código publicado | Volver a la publicación anterior (ver recovery.md, caso 5) | La app vuelve a funcionar |

### 3. No deja registrar una venta
| Mensaje | Causa | Qué hacer |
|---|---|---|
| "Stock insuficiente de … en …" | El furgón no tiene esa cantidad | Gerente: **Inventario** > mover stock de bodega al furgón |
| "No tienes un furgón asignado…" / "Solo puedes vender con el stock de tu furgón asignado" | Trabajador sin furgón o vendiendo desde otra ubicación | Gerente: **Inventario** > asignar el furgón (1 o 2 trabajadores) |
| "Este cliente no está en tu ruta de hoy…" | Regla: solo se vende a clientes asignados hoy | Gerente: asignar el cliente en **Gestión de ruta**, o registrar la venta a nombre del trabajador |
| "El descuento supera tu límite…" | Descuento mayor al permitido en Ajustes | El trabajador envía la solicitud; el gerente la aprueba en **Solicitudes** |
| "No tienes permiso para vender" / "Solo puedes vender al contado/a crédito" | Permisos del trabajador | Gerente: **Ajustes** > permisos del trabajador |

### 4. Un pago no se refleja
| Síntoma | Causa probable | Qué hacer | Verificar |
|---|---|---|---|
| "El abono (…) supera la deuda (…)" / "No hay deuda pendiente" | El monto es mayor que lo que se debe | Cobrar el monto exacto de la deuda | El saldo queda en 0 y la venta "pagada" |
| El pago aparece "por subir" | Se registró sin señal | Esperar señal o tocar el aviso > **Subir ahora** | El aviso desaparece |
| "No se pudo subir" | La base rechazó la acción (ej. la deuda ya se pagó desde otro teléfono) | Leer el error en el aviso; si corresponde, **Descartar** y registrar de nuevo | No quedan acciones fallidas |
| La venta no queda "pagada" | Saldo pendiente mayor a 0 | Revisar con `supabase/consultas/buscar_por_id.sql` (id de la venta) los pagos y el saldo | `saldo_pendiente = 0`, `estado_pago = pagada` |

### 5. La ruta de hoy quedó mal asignada
- Corregir desde la app (**Gestión de ruta**: quitar o agregar clientes) mientras la ruta no esté iniciada.
- Para empezar el día de cero: correr `supabase/consultas/borrar_ruta_de_hoy.sql` en el SQL Editor.
  Borra paradas, inicio/fin, GPS y avisos de **hoy**; **no** borra ventas ni pagos. Es definitivo.
- Verificar: al reabrir la app, Gestión de ruta aparece vacía para hoy.

### 6. El mapa no muestra el camino
| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| "Recorrido: no se pudo calcular (sin conexión al servicio de rutas)" | Sin internet o el servidor público de OSRM (demostración) no responde | Esperar y reintentar; los clientes y visitas siguen funcionando. A futuro: servidor propio (`EXPO_PUBLIC_OSRM_URL`) |
| El mapa sale en gris | Falta o está mal la clave de Google Maps en la APK | Revisar `GOOGLE_MAPS_API_KEY` en EAS y hacer un build nuevo (deploy.md, sección 3) |

### 7. La app no carga nada (todo vacío o error de red con internet)
- Causa probable: proyecto de Supabase **pausado** (plan gratis, tras 7 días sin uso).
- Qué hacer: supabase.com > el proyecto > **Restore project**. Tarda unos minutos; los datos se mantienen.
- Verificar: la revisión de salud da **PASA 68** y la app vuelve a cargar.

## Responsables

| Tarea | Responsable |
|---|---|
| Revisión de salud semanal y respaldo (`pg_dump`) | Fernanda Ramírez |
| Publicar actualizaciones (`npm run actualizar`) | Fernanda Ramírez |
| Alta/baja de trabajadores y permisos | Gerente |
| Soporte a trabajadores en terreno | Gerente del negocio, con apoyo de Javier Cornejo |
