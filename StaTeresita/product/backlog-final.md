# Backlog final — Santa Teresita v1.0.0

Estado de cada ítem al cierre (Semana 16), reconstruido desde las entregas del curso
(carpeta *Taller Desarrollo Software*):

| Entrega | Documento | Fecha |
|---|---|---|
| 1ª | *Semana 3 - Especificación y Backlog.docx*, presentación *Taller de desarrollo.pdf* | 07-09-2026 |
| 2ª (Incremento 1) | *2da Entrega Sta Teresita.pdf* (guía Semana 6), presentación *Taller 2.pptx* | 26-10-2026 |
| 3ª (Incremento 2) | presentación *Taller 3.pdf*; guía Semana 13 *Evolución y Estabilización.docx* | 16-11-2026 |
| Estabilización | Trabajo de las Semanas 14 a 16 (este repositorio) | 12-2026 |

## Ítems del backlog

| ID | Ítem | Aparece en | Estado | Se hizo en | Evidencia |
|---|---|---|---|---|---|
| PBI-01 | Registrar venta asociada a un cliente | 1ª entrega | Hecho | Incremento 1 | V-01 a V-13 |
| PBI-02 | Registrar pago y actualizar la deuda | 1ª entrega | Hecho | Incremento 1 (rehecho en el servidor por DEF-01 en el Incremento 2) | P-01 a P-15 |
| PBI-03 | Consultar saldo e historial de pagos | 1ª entrega (opcional) | Hecho | Incremento 1 (2ª entrega: orden 3) | Ficha del cliente e Historial tipo planilla |
| PBI-04 | Portal de consultas web para clientes (en *Taller 2* figura como "Seguimiento") | 1ª entrega | **Descartado** | — | Excluido desde la 1ª entrega; en *Taller 2* se acuerda con el dueño eliminarlo para incluir PBI-06 y PBI-07 |
| PBI-05 | Sincronización sin conexión | 1ª entrega | Hecho | Estabilización | Postergado en las entregas 1 a 3 (DA-01); se implementó con el resultado de SPIKE-01: caché + cola idempotente (`src/lib/offline`); checklist A-05 |
| PBI-06 | Inventario (bodega y furgones) | 2ª entrega | Hecho | Incremento 1 (2ª entrega: orden 4, "se añade gestión de inventario") | V-04, V-08, V-11, V-12; I-01 a I-05 |
| PBI-07 | Jornadas, asignación de rutas y edición de trabajadores | 2ª entrega (fuera del I1) | Hecho | Incremento 2 | R-01 a R-08; DEF-03 cerrado; ADR-02 |
| PBI-08 | Marcar visitas y atajos de WhatsApp | Guía S13 | Hecho | Incremento 2 | R-02; checklist A-04 |
| PBI-09 | Solicitud de cambio de ruta con aprobación | Guía S13 | **No incluido** | — | Excluido en la S13; en su lugar el casero ordena su propia ruta y el gerente la ajusta |
| SPIKE-01 | Investigar almacenamiento local (sin conexión) | 2ª entrega | Hecho | Estabilización | Resultado aplicado en PBI-05 (*Taller 3*, próximos pasos) |
| SPIKE-02 | Ordenar los pines del mapa usando las direcciones | Guía S13 | Hecho | Incremento 2 | Resultado: se usan coordenadas (DA-07 actualizado); dirección por GPS al crear clientes |
| REG-01 a REG-05 | Suite de regresión (venta, furgón, pago, descuento, datos ajenos) | Guía S13 | Hecho | Incremento 2 y ampliada en estabilización | 68 pruebas en `pruebas.todas()` ([evidence/regresion](../evidence/regresion/)) |

## Evolución por entrega

- **1ª entrega:** se definen PBI-01 a PBI-05. Alcance: PBI-01 y PBI-02 (PBI-03 si alcanzaba el tiempo).
  Excluidos: portal de clientes (PBI-04), sin conexión (PBI-05), pasarelas de pago y rutas con GPS.
- **2ª entrega (Incremento 1):** orden PBI-01, PBI-02, PBI-03 y **PBI-06 (nuevo, inventario)**. Aparecen PBI-07 (rutas) y
  SPIKE-01 (fuera del incremento). Se elimina PBI-04 para dar espacio a PBI-06 y PBI-07. PBI-05 sigue postergado.
- **3ª entrega (Incremento 2):** objetivo de jornadas y rutas persistidas (PBI-07), visitas y WhatsApp (PBI-08),
  corrección de DEF-01 (pago en el servidor), suite REG-01 a 05 y SPIKE-02. PBI-09 queda excluido. PBI-05 aún postergado.
- **Estabilización (Semanas 14 a 16):** se implementa PBI-05 y se agregan los ítems de la tabla siguiente.

## Agregados durante la estabilización (sin ID previo)

| Ítem | Motivo | Evidencia |
|---|---|---|
| Inicio de sesión con RUT | Los trabajadores no usan correo | Edge Function `login-rut` |
| Sesión persistente y salida al desactivar | DEF-04 y seguridad | Checklist A-01 |
| Furgón con 2 trabajadores y ruta compartida | Así trabaja el negocio | T-01 a T-08 |
| Descuento sobre el total, permisos por trabajador y aprobaciones | Control del gerente | D-01 a D-05, C-01 a C-05 |
| Venta/cobro del gerente a nombre de un casero | Ventas fuera de ruta | F-01 a F-03 |
| Solicitudes de inventario del casero | Ajustes de carga sin llamar al gerente | I-01 a I-05 |
| Solo vender a clientes asignados hoy | Orden en terreno | A-01 a A-04 |
| Auditoría de cambios (incluye rutas) | DEF-02, RNF-AUD-02 | AU-01, AU-02; `evidence/auditoria` |
| Notificaciones de rutas y solicitudes | Comunicación gerente–casero | Prueba manual |
| Actualizaciones por internet (EAS Update) | Evitar reinstalar la APK | Checklist A-08 |
| Cambio de contraseña (propia y por el gerente) | Operación sin soporte técnico | Checklist A-06, A-07 |
| Mejoras de accesibilidad (contraste, áreas táctiles, letra mínima 12 px) | Hallazgos de la revisión de accesibilidad | [evidence/calidad](../evidence/calidad/) |

## Pendiente para una siguiente versión
- Servidor propio de rutas (RSK-13) y notificaciones push con la app cerrada.
- Publicación en Google Play (prueba interna) para evitar el aviso de Play Protect.
- Pruebas automáticas de la interfaz y lint (ESLint).
