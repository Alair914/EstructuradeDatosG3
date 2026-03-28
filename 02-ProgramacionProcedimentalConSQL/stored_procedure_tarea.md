
¿Que es un Stored Procedure?

Un stored procedure es basicamente un bloque de codigo que se guarda dentro de la base de datos y que se puede ejecutar cuando uno lo necesite. Es como una funcion o metodo pero del lado de SQL.

Sirve para agrupar varias instrucciones en un solo lugar, en vez de estar escribiendo lo mismo cada vez. Tambien ayuda a que el codigo sea mas ordenado y mas facil de mantener.

En pocas palabras, es una forma de automatizar procesos dentro de la base de datos.

¿En que ocaciones se puede usar?

Se pueden usar en varias situaciones, por ejemplo:

Cuando necesitas hacer inserciones complejas, como una venta con varios pasos
Cuando quieres validar informacion antes de guardarla
Para manejar errores y evitar que se dañen los datos
Cuando quieres reutilizar codigo sin repetirlo
En sistemas donde varias aplicaciones usan la misma base de datos

Tambien es muy util cuando quieres que toda la logica importante se ejecute directamente en la base de datos y no en el programa.

EJERCICIO

Crear un stored procedure que registre una venta

1. Manejo de errores y transacciones

Aqui se pide que todo el proceso se haga dentro de una transaccion, eso significa que si algo falla, todo se cancela.

Tambien se usa try catch para detectar errores y hacer rollback si algo sale mal.

2. Insertar venta

Se debe insertar una venta en la tabla de ventas, incluyendo:

La fecha actual
El cliente que hizo la compra

Pero antes de eso, se tiene que verificar que el cliente exista y que este activo, si no, se manda error.

3. Registrar el detalle con un solo producto

Aqui se inserta el detalle de la venta, pero solo con un producto.

Antes de insertar:

Se verifica que el producto exista
Se obtiene el precio actual del producto
Se valida que haya suficiente existensia

Si no hay stock suficiente, se manda error.

4. Actualizar la existencia

Despues de registrar la venta, se debe actualizar el inventario.

Esto significa restar la cantidad vendida al stock del producto.

Conclusion

Este ejercicio sirve para entender como funcionan los stored procedures en un caso real.

Se aplican varias cosas importantes como:

Validaciones
Manejo de errores
Uso de transacciones
Control de inventario

Todo esto ayuda a que los datos sean consistentes y que no haya errores en el sistema.