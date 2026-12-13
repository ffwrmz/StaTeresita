# Pruebas de aceptación en el celular

APK instalada (perfil `preview`) en un teléfono Android con un gerente y un casero de prueba.
Llenar **Resultado** (OK / Falla + detalle), **Fecha** y el nombre de la **Captura** guardada en esta carpeta.

| ID | Flujo | Pasos | Resultado esperado | Resultado | Fecha | Captura |
|---|---|---|---|---|---|---|
| A-01 | Sesión persistente (DEF-04) | Entrar con RUT, cerrar la app por completo, abrirla | Sigue dentro, sin pedir RUT | [Completar] | | |
| A-02 | Venta a crédito con pie | Vender 2 productos a crédito con pie de $5.000 | Venta creada, stock del furgón baja, saldo = total − pie | [Completar] | | |
| A-03 | Cobro FIFO | Abonar a un cliente con 2 compras con saldo | Se descuenta primero la más antigua | [Completar] | | |
| A-04 | Ruta completa (DEF-03) | Gerente asigna → casero organiza → "Terminar organización y comenzar ruta" → marca Estaba/No estaba → cerrar y reabrir → "Finalizar ruta del día" | La ruta sigue al reabrir; queda finalizada | [Completar] | | |
| A-05 | Sin conexión | Modo avión → registrar un pago → aparece "por subir" → quitar modo avión | Se sube solo, una vez, y el saldo baja | [Completar] | | |
| A-06 | Cambiar mi contraseña | Ajustes > Cambiar mi contraseña (primero con la actual mala, luego bien) | Rechaza la mala; luego entra con la nueva | [Completar] | | |
| A-07 | Contraseña por el gerente | Ajustes > casero > Cambiar contraseña | El casero entra con la nueva | [Completar] | | |
| A-08 | Actualización por internet | Publicar con `npm run actualizar` y abrir la app | Aparece "Hay una actualización"; al reiniciar se ve el cambio | [Completar] | | |
| A-09 | Furgón compartido | Asignar 2 caseros a un furgón; uno vende | La venta muestra "Trabajador - Trabajador" | [Completar] | | |

Probado por: [Completar] · Teléfono / versión de Android: [Completar]
