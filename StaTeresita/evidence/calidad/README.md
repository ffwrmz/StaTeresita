# Atributos de calidad y accesibilidad

**Entorno:** Motorola moto g53 5G, Android 14, APK v1.0.0 instalada (EAS Build, perfil `preview`), sesión de una casera de prueba, Supabase del proyecto, WiFi. **Fecha:** 13-12-2026.
**Método:** medición automatizada con `adb` desde el notebook: se toca la pantalla con `input tap` y se capturan pantallas cada ~0,2 s en el teléfono; el tiempo es desde el toque (o el arranque) hasta la primera captura en que la zona medida queda en su estado final. Resolución ≈ 0,2 s.

## Escenarios de calidad

| # | Atributo | Escenario | Umbral | Método | Resultado | Estado |
|---|---|---|---|---|---|---|
| 1 | Usabilidad / rendimiento (RSK-05, H-01) | Registrar una venta de punta a punta: "Vender" → cliente → "Agregar" producto → "Registrar venta" | < 60 s | Guardado medido con `adb` (toque en "Registrar venta" → mensaje "Venta registrada correctamente"); el recorrido completo son 6 toques | Guardado: **2,3 s**. Recorrido completo estimado para una persona: 20–30 s (6 toques, cada pantalla responde en < 1 s). Venta al contado porque la casera de prueba solo tiene permiso de contado | Cumple (`venta_registrada.png`) |
| 2 | Rendimiento (RNF-PERF-RUT-01) | Abrir la app en frío hasta ver el inicio con datos; abrir "Mi ruta de hoy" hasta ver el mapa con pines, camino y lista (ruta de 4 clientes) | < 3 s | Arranque en frío (`am force-stop` + `am start`) y toque en la tarjeta de la ruta, con capturas cada ~0,2 s | Primera pantalla: 0,56 / 0,50 / 0,48 s. Inicio con datos: 4,8 / 4,1 / 3,0 / 2,9 s → **promedio 3,7 s**. Mapa de la ruta: 2,9 / 2,6 / 2,5 s → **promedio 2,7 s** | Mapa: **Cumple**. Inicio en frío: **No cumple** (3,7 s; se acerca en los intentos con caché) (`inicio_cargado.png`, `mapa_ruta_cargado.png`) |
| 3 | Confiabilidad (RNF-CONF-RUT-01) | Sincronización de la cola al volver la señal | < 30 s | Modo avión → pago de $1.000 a Claudia Morales (prueba) → aviso "Sin conexión · 1 por subir" → quitar modo avión y medir hasta que desaparece el aviso | **3,8 s** (incluye la reconexión del WiFi). Sin congelamientos. Antes (A-05) se verificó en la base que sube una sola vez | Cumple (`pago_sin_conexion_por_subir.png`, `pago_sincronizado.png`) |
| 4 | Exactitud / integridad (RNF-EXA-02) | Saldo de cada venta = total − pagos | 0 descuadres | Prueba automática P-15 (30 pagos) y consulta sobre los datos reales (abajo) | P-15: 0 diferencias. Datos reales (13-12-2026): 31 ventas, **0 descuadres**, 0 saldos negativos, 0 ventas con estado incoherente con su saldo | Cumple |
| 5 | Portabilidad / instalación | Tamaño del APK | Referencia: < 100 MB | `adb shell stat` del `base.apk` instalado (versionName 1.0.0) | **105 MB** | No cumple la referencia (incluye mapas y motor JS); mejora futura: build `app-bundle` para Play Store, que baja el tamaño por dispositivo |
| 6 | Auditabilidad (RNF-AUD-02) | El gerente edita un trabajador y modifica una ruta | 100 % con usuario, fecha y estado previo | Consulta a `auditoria_movimientos` | 7 de 7 (100 %) | Cumple ([../auditoria](../auditoria/)) |

Consulta para el escenario 4 (Supabase > SQL Editor; debe dar `descuadres = 0`):
```sql
select count(*) as descuadres
from ventas_pedidos v
left join (select venta_pedido_id, sum(monto_abonado) as pagado from pagos group by 1) p on p.venta_pedido_id = v.id
where v.estado_pago <> 'anulada'
  and v.saldo_pendiente <> v.monto_total - coalesce(p.pagado, 0);
```
descuadre.png

## Accesibilidad (revisión del código y de la paleta `src/constants/palette.ts`)

Referencia: WCAG 2.1 AA, contraste ≥ 4,5:1 para texto normal y ≥ 3:1 para texto grande; áreas táctiles ≥ 48 dp (Android).

| Aspecto | Dato | Estado |
|---|---|---|
| Texto principal `#1E2243` sobre crema `#F6F3EA` | 13,9:1 | Cumple |
| Blanco sobre azul marino `#262C60` (barras, botones azules) | 13,0:1 | Cumple |
| Texto secundario `#6F6F68` sobre crema | 4,6:1 | Cumple |
| Estados: verde `#1E7A46`/`#DDF3E6`, ámbar `#9A6200`/`#FDF0D2`, naranja oscuro `#A8430A`/`#FDE6D8` | 4,6:1 · 4,5:1 · 5,0:1 | Cumple; además el estado se dice con texto ("Pagado", "Debe", "No estaba"), no solo con color |
| Blanco sobre naranja de los botones ("Guardar", "Reiniciar ahora", "Salir"; negrita 13–15 px) | Antes `#E8590C` 3,6:1 → ahora `#C2410C` **5,2:1** | **Corregido** (13-12-2026) |
| Texto tenue (pistas y placeholders) sobre crema/tarjeta | Antes `#9A988E` 2,8:1 → ahora `#6F6F68` **4,6:1** | **Corregido** |
| Botones principales (Guardar, Estaba/No estaba, campos de texto) | 48 dp de alto | Cumple |
| Botones solo-ícono (ajustes, notificaciones, volver, mapa, WhatsApp, "Cómo llegar", +/−) de 30–40 dp | Área táctil ampliada con `hitSlop` hasta ≥ 48 dp, sin cambiar cómo se ven | **Corregido** |
| Etiquetas para lector de pantalla en botones solo-ícono | 26 `accessibilityLabel`: ajustes, notificaciones, cerrar sesión, WhatsApp, "Cómo llegar", "Seguirme", "Mirar al norte", volver, quitar, etc. | Cumple |
| Tamaño de letra del sistema | Ningún texto desactiva `allowFontScaling`: la app respeta la letra grande del teléfono | Cumple: con letra del sistema al 130 % el inicio se ve completo, sin textos cortados (`letra_grande_inicio.png`) |
| Textos muy pequeños | Antes 19 estilos con 10–11 px → ahora mínimo **12 px** | **Corregido** |

Los 4 hallazgos se corrigieron el 13-12-2026 (`src/constants/palette.ts` y estilos de pantallas) y se publican con `npm run actualizar`. Pendiente: revisión en terreno con el sol de frente.

## Datos de prueba creados por las mediciones (13-12-2026)
- Venta al contado de 1 × Sábanas 1 plaza ($9.000, efectivo) a **Ricardo Navarro (prueba)**, 17:57, por la casera Fernanda.
- Pago de **$1.000** en efectivo a **Claudia Morales (prueba)**, hecho sin conexión a las 17:58 y sincronizado al volver la señal.
Se borran junto con el resto con `supabase/seeds/borrar_datos_prueba_total.sql`.

**Hallazgo menor:** en "Registrar pago", una venta sin descripción aparece como "Claudia Morales (prueba)- null (Debe: …)". Propuesta: no mostrar "null".
