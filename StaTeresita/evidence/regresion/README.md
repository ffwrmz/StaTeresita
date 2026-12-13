# Regresión — lo anterior sigue funcionando

Las 68 pruebas se ejecutan completas después de cada cambio en la base (última: migración
`20261212200000_seguridad_y_auditoria_rutas.sql`, resultado **PASA 68**). Así se comprueba que lo
construido en los incrementos anteriores no se rompió con lo nuevo.

La suite planificada en la guía de la Semana 13 (REG-01 a REG-05) quedó cubierta y ampliada:

| Plan S13 | Qué protege | Pruebas actuales |
|---|---|---|
| REG-01 | Venta a cliente existente y venta sin cliente | V-01 a V-03, V-10 |
| REG-02 | Cargar furgón y vender; vender de más | V-04, V-08, V-11, V-12 |
| REG-03 | Pago parcial, total y sin deuda | P-01 a P-04, P-10, P-13 |
| REG-04 | Descuento de 15 % sin aprobación | V-06, D-02 |
| REG-05 | Cliente y casero intentan ver datos ajenos | R-03, R-07, T-06 |

## Por funcionalidad

| Funcionalidad | Desde (según las entregas del curso) | Pruebas que la cubren | Resultado |
|---|---|---|---|
| Registrar ventas (PBI-01) e inventario del furgón (PBI-06) | Incremento 1 | V-01 a V-13 | PASA |
| Registrar pagos y abonos (PBI-02); pago en el servidor (DEF-01) | Incremento 1; DEF-01 en Incremento 2 | P-01 a P-15 | PASA |
| Rutas del día: iniciar, marcar, privacidad (PBI-07, PBI-08) | Incremento 2 | R-01 a R-08 | PASA |
| Correcciones aprobadas por el gerente | Estabilización | C-01 a C-05 | PASA |
| Descuento sobre el total y permisos por trabajador | Estabilización (el descuento con aprobación viene del Incremento 1) | D-01 a D-05, V-05 a V-07 | PASA |
| Venta/cobro fuera de ruta e inventario del casero | Estabilización | F-01 a F-03, I-01 a I-05 | PASA |
| Solo clientes asignados hoy | Estabilización | A-01 a A-04 | PASA |
| Furgón con 2 trabajadores | Estabilización | T-01 a T-08 | PASA |
| Auditoría (DEF-02) | Estabilización | AU-01, AU-02 | PASA |

Fuentes: *2da Entrega Sta Teresita.pdf* y *Taller 2.pptx* (Incremento 1), *Taller 3.pdf* y la guía de la Semana 13 (Incremento 2).
Detalle de cada caso: `../pruebas/pruebas_todas.csv`.
