# Registro de riesgos final — Santa Teresita v1.0.0

Estado de los riesgos registrados en las entregas anteriores (RSK-01 a RSK-11) y riesgos nuevos que
quedan para la operación (RSK-12 a RSK-14 definidos en la guía de la Semana 16; RSK-15 en adelante, nuevos). Revisión: 13-12-2026.

Estados: **Cerrado** (ya no aplica o está resuelto con evidencia) · **Mitigado** (controlado, se sigue observando) · **Abierto**.

## Riesgos de las entregas anteriores

| ID | Tipo | Riesgo | Nivel inicial | Respuesta aplicada | Evidencia | Estado | Responsable |
|---|---|---|---|---|---|---|---|
| RSK-01 | Técnico | Falla la integración entre la app y PostgreSQL | Alto | App conectada a Supabase (REST/RPC) | 68 pruebas en PASA | Cerrado | Mateo González |
| RSK-02 | Técnico / Integridad | Descuadre de saldos por interrupciones | Alto | `registrar_pago` transaccional; falla inyectada | P-14 (RNF-INT-02), P-15 (RNF-EXA-02) | Cerrado | Fernanda Ramírez |
| RSK-03 | Proyecto | Integración tardía al código principal | Media | Revisión antes de cada merge | CI en cada push y PR; PR #2 unido con CI en verde | Mitigado | Javier Cornejo |
| RSK-04 | Seguridad | Exposición de datos de clientes (RUT, deudas) | Media | RLS por rol, contraseñas gestionadas por Supabase Auth, HTTPS, auditoría | R-03, R-07, T-06; `evidence/seguridad` | Mitigado | Vicente Herrera |
| RSK-05 | Producto | La interfaz es lenta y siguen usando papel | Media | Medir el flujo (< 1 min) y rediseñar si falla | Guardar venta 2,3 s; recorrido completo estimado 20–30 s ([calidad](../evidence/calidad/)); TRF: "intuitivo" | Cerrado | Vicente Herrera y Mateo González |
| RSK-06 | Confiabilidad | Cortes de red al marcar visitas o registrar pagos | Alto | Modo sin conexión (caché + cola idempotente) | Checklist A-05 (RNF-CONF-RUT-01) | Mitigado | Javier Cornejo |
| RSK-07 | Regresión | Lo nuevo rompe ventas o inventario | Alto | Suite de 68 pruebas después de cada cambio | `evidence/regresion` | Mitigado | Mateo González |
| RSK-08 | Producto | El casero abandona el mapa y usa herramientas externas | Alto | Mapa con "Seguirme" y "Cómo llegar"; validar en terreno | Transferencia sin dudas ("todo intuitivo"); validación en terreno con el dueño en el piloto | Mitigado | Fernanda Ramírez |
| RSK-09 | Seguridad | Un casero accede a rutas de otro | Alto | RLS por equipo de furgón | R-03, T-06 | Cerrado | Javier Cornejo |
| RSK-10 | Calendario | El mapa retrasa la versión candidata | Alto | Corte interno Semana 14 | Mapa integrado en la versión | Cerrado | Vicente Herrera |
| RSK-11 | Equipo | Conocimiento concentrado en una persona | Medio | Documentación (`docs/architecture.md`, runbook) y revisión cruzada | `docs/` | Mitigado | Equipo |

## Riesgos nuevos para la operación

| ID | Tipo | Riesgo | Nivel | Señal | Respuesta | Estado | Responsable |
|---|---|---|---|---|---|---|---|
| RSK-12 | Continuidad / Disponibilidad | Supabase en plan gratis: se pausa tras 7 días sin uso y no tiene respaldos automáticos | Alto | La app no carga datos; no existe un `.dump` reciente | Respaldo semanal con `pg_dump` o plan Pro al empezar a operar; "Restore project" si se pausa ([recovery.md](../docs/recovery.md), [runbook.md](../docs/runbook.md) caso 7) | Abierto | Fernanda Ramírez |
| RSK-13 | Dependencia externa | El servidor público de OSRM (demostración) puede fallar | Medio | "Recorrido: no se pudo calcular" | Trabajo futuro: OpenRouteService con clave propia (`EXPO_PUBLIC_OSRM_URL`); la app sigue funcionando sin el camino | Abierto | Javier Cornejo |
| RSK-14 | Datos | Datos de prueba mezclados con datos reales | Medio | Clientes "(prueba)" en la operación real | Correr `supabase/seeds/borrar_datos_prueba_total.sql` solo al empezar a operar | Abierto | Gerente con apoyo del equipo |
| RSK-15 | Distribución | La APK fuera de Play Store genera desconfianza (aviso de Play Protect) | Bajo | Trabajadores no instalan | Instrucción en la guía; a futuro Google Play prueba interna | Mitigado | Vicente Herrera |
| RSK-16 | Equipo / Continuidad | Las cuentas (GitHub, Supabase, Expo, Google) dependen de una sola persona | Alto | Nadie más puede publicar ni recuperar | Transferir accesos al dueño ([evidence/transferencia](../evidence/transferencia/)) | Abierto | Fernanda Ramírez |
| RSK-17 | Seguridad | Vulnerabilidades en dependencias de desarrollo (`npm audit`: 1 crítica, 1 alta) | Bajo | Nuevos avisos de `npm audit` | No van en la APK; actualizar dependencias en la próxima versión | Abierto | Vicente Herrera |
| RSK-18 | Calidad | Sin revisión automática al subir cambios (DEF-05) | Medio | Un cambio rompe la compilación sin aviso | Workflow de CI en GitHub | Cerrado: CI activo (ver [evidence/ci](../evidence/ci/)) | Mateo González |
| RSK-19 | Calidad | Una actualización por internet publica un error a todos los teléfonos | Medio | Reportes de errores tras publicar | Probar antes de `npm run actualizar`; volver atrás con `eas update:republish` ([recovery.md](../docs/recovery.md)) | Mitigado | Fernanda Ramírez |
