# Pruebas de aceptación en el celular

APK instalada (perfil `preview`) en un teléfono Android con un gerente y un casero de prueba.
Llenar **Resultado** (OK / Falla + detalle), **Fecha** y el nombre de la **Captura** guardada en esta carpeta.
Cuando una parte del flujo no tiene foto, se indica la prueba automática (ver [../pruebas/](../pruebas/)) que la respalda.

| ID | Flujo | Pasos | Resultado esperado | Resultado | Fecha | Captura |
|---|---|---|---|---|---|---|
| A-01 | Sesión persistente (DEF-04) | Entrar con RUT, cerrar la app por completo, abrirla | Sigue dentro, sin pedir RUT | Pasa: abre directo en el inicio con la sesión de Gonzalo | 13-12-2026 | `A-01_sesion_abierta_inicio.jpg` |
| A-02 | Venta a crédito con pie | Vender a crédito con pie de $5.000 | Venta creada, stock del furgón baja, saldo = total − pie | Pasa: formulario (foto) y venta verificada en base de datos (Patricia Vera (prueba), 11:40: total $24.000, saldo $19.000, pie $5.000). Ver abajo | 13-12-2026 | `A-02_venta_credito_pie.jpg` |
| A-03 | Cobro FIFO | Abonar a un cliente con 2 compras con saldo | Se descuenta primero la más antigua | Pasa: abono de $20.000 a Carmen Rojas (debía $80.000 → $60.000) se aplicó a la compra más antigua (12-11-2026: $56.000 → $36.000) | 13-12-2026 | `A-03_cobro_antes.jpg`, `A-03_cobro_despues.jpg`, `A-03_cobro_detalle_fifo.jpg` |
| A-04 | Ruta completa (DEF-03) | Gerente asigna → casero organiza → "Terminar organización y comenzar ruta" → marca Estaba/No estaba → cerrar y reabrir → "Finalizar ruta del día" | La ruta sigue al reabrir; queda finalizada | Pasa: ruta en curso con 11 paradas; se marcaron 3 "Visitado" y 2 "No estaba" (con hora); al reabrir sigue igual y queda "Finalizada · 5 de 11 visitados". También cubierto por R-01, R-02 y T-07 | 13-12-2026 | `A-04_ruta_en_curso.jpg`, `A-04_visitas_marcadas.jpg`, `A-04_ruta_finalizada.jpg` |
| A-05 | Sin conexión | Modo avión → registrar un pago → aparece "por subir" → quitar modo avión | Se sube solo, una vez, y el saldo baja | Pasa: guardado sin conexión (foto) y sincronizado a las 11:43:15, una sola vez, en la compra del 18-11 de Carmen Rojas: saldo $24.000 → $4.000 (verificado en base de datos). Ver abajo | 13-12-2026 | `A-05_pago_sin_conexion.jpg`, `A-05_por_subir.jpg` |
| A-06 | Cambiar mi contraseña | Ajustes > Cambiar mi contraseña (primero con la actual mala, luego bien) | Rechaza la mala; luego entra con la nueva | Pasa: con la actual incorrecta muestra "La contraseña actual no es correcta"; con la correcta, "Contraseña cambiada" | 13-12-2026 | `A-06_clave_actual_incorrecta.jpg`, `A-06_clave_cambiada.jpg` |
| A-07 | Contraseña por el gerente | Ajustes > casero > Cambiar contraseña | El casero entra con la nueva | Pasa: el gerente le puso una contraseña nueva a Fernanda ("Contraseña cambiada… Entrégasela en persona") y Fernanda entró con ella ("Hola, Fernanda") | 13-12-2026 | `A-07_clave_cambiada_por_gerente.jpg`, `A-07_casero_entra_con_nueva.jpg` |
| A-08 | Actualización por internet | Publicar con `npm run actualizar` y abrir la app | Aparece "Hay una actualización"; al reiniciar se ve el cambio | Pasa: tras `npm run actualizar -- "prueba"` (solo Android) la app muestra "Hay una actualización" con "Reiniciar ahora" / "Después" | 13-12-2026 | `A-08_actualizacion.jpg` |
| A-09 | Furgón compartido | Asignar 2 caseros a un furgón; uno vende | La venta muestra "Trabajador - Trabajador" | Pasa: "furgón 2" con Mateo González - Javier; la venta de Mateo a Héctor Fuentes (prueba) aparece en el Historial como "Mateo - Javier". También cubierto por T-01, T-04 y T-08 | 13-12-2026 | `A-09_furgon_dos_trabajadores.jpg`, `A-09_historial_mateo_javier.jpg` |

Probado por: Fernanda Ramírez · Android 14 · 13-12-2026 (APK perfil `preview`; usuarios de prueba gerente Gonzalo y casera Fernanda)

## Verificación en base de datos (13-12-2026)
Consulta a `ventas_pedidos` y `pagos` del día (hora de Chile):

| Hora | Registro | Cliente | Resultado | Prueba |
|---|---|---|---|---|
| 11:38 | Venta al contado $25.000 | Pedro Soto (prueba) | Pagada | — |
| 11:40 | Venta a crédito $24.000 con pie $5.000 | Patricia Vera (prueba) | Saldo $19.000, pendiente | A-02 |
| 11:41 | Pago $20.000 | Carmen Rojas (prueba) | Aplicado a la compra más antigua (12-11): saldo $36.000 | A-03 (FIFO) |
| 11:43 | Pago $20.000 en efectivo, hecho sin conexión | Carmen Rojas (prueba) | Sincronizado una vez en la compra del 18-11: saldo $24.000 → $4.000 | A-05 |

Consulta usada (para repetirla):
```sql
select 'venta' as tipo, c.nombre, v.monto_total as monto, v.saldo_pendiente, v.creado_en
from ventas_pedidos v join clientes c on c.id = v.cliente_id
where v.creado_en >= '2026-12-13'
union all
select 'pago', c.nombre, p.monto_abonado, v.saldo_pendiente, p.creado_en
from pagos p join ventas_pedidos v on v.id = p.venta_pedido_id join clientes c on c.id = v.cliente_id
where p.creado_en >= '2026-12-13'
order by creado_en;
```
