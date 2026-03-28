-- aqui creo la base de datos donde voy a trabajar todo el ejercisio
CREATE DATABASE db_Stored;
GO

-- aqui selecciono la base de datos para usarla
USE db_Stored;
GO


-- aqui creo la tabla de clientes
-- guardo el id, el nombre y si el cliente esta activo o no
CREATE TABLE Clientes (
    Id_Cliente INT PRIMARY KEY IDENTITY, -- aqui se genera automaticamente el id
    Nombre NVARCHAR(100), -- aqui guardo el nombre del cliente
    Activo BIT DEFAULT 1 -- aqui indico si el cliente esta activo, por defecto es 1 (activo)
);

-- aqui creo la tabla de productos
-- guardo nombre, precio y existensia (stock)
CREATE TABLE Productos (
    Id_Producto INT PRIMARY KEY IDENTITY, -- id automatico del producto
    Nombre NVARCHAR(100), -- nombre del producto
    Precio DECIMAL(10,2), -- precio actual del producto
    Existencia INT -- cantidad disponible en inventario
);

-- aqui creo la tabla de ventas (cabesera)
-- aqui se guarda quien compro y cuando
CREATE TABLE Ventas (
    Id_Venta INT PRIMARY KEY IDENTITY, -- id de la venta
    Id_Cliente INT, -- cliente que realizo la compra
    Fecha DATETIME DEFAULT GETDATE(), -- fecha actual automatica
    FOREIGN KEY (Id_Cliente) REFERENCES Clientes(Id_Cliente) -- relacion con clientes
);

-- aqui creo el detalle de venta
-- aqui se guarda que producto se vendio, cuanto y a que precio
CREATE TABLE DetalleVenta (
    Id_Detalle INT PRIMARY KEY IDENTITY, -- id del detalle
    Id_Venta INT, -- relacion con la venta
    Id_Producto INT, -- producto vendido
    Cantidad INT, -- cantidad vendida
    Precio DECIMAL(10,2), -- precio del producto en ese momento
    FOREIGN KEY (Id_Venta) REFERENCES Ventas(Id_Venta),
    FOREIGN KEY (Id_Producto) REFERENCES Productos(Id_Producto)
);



-- aqui creo el stored procedure que registra una venta
CREATE PROCEDURE RegistrarVenta
    @Id_Cliente INT, -- aqui resivo el cliente
    @Id_Producto INT, -- aqui resivo el producto
    @Cantidad INT -- aqui resivo la cantidad a vender
AS
BEGIN
    SET NOCOUNT ON; -- aqui evito mensajes innecesarios de filas afectadas

    BEGIN TRY
        -- aqui inicio la transaccion para que todo se haga completo o nada
        BEGIN TRANSACTION;

        -- aqui declaro variables para guardar datos del producto y la venta
        DECLARE @Precio DECIMAL(10,2);
        DECLARE @Stock INT;
        DECLARE @Id_Venta INT;

        -- aqui valido que el cliente exista y este activo
        IF NOT EXISTS (
            SELECT 1 
            FROM Clientes 
            WHERE Id_Cliente = @Id_Cliente AND Activo = 1
        )
        BEGIN
            -- aqui mando error si el cliente no existe o esta inactivo
            THROW 50001, 'El cliente no existe o está inactivo', 1;
        END

        -- aqui valido que el producto exista
        IF NOT EXISTS (
            SELECT 1 
            FROM Productos 
            WHERE Id_Producto = @Id_Producto
        )
        BEGIN
            -- aqui mando error si el producto no existe
            THROW 50002, 'El producto no existe', 1;
        END

        -- aqui obtengo el precio actual y el stock del producto
        SELECT 
            @Precio = Precio,
            @Stock = Existencia
        FROM Productos
        WHERE Id_Producto = @Id_Producto;

        -- aqui valido que haya suficiente stock
        IF @Stock < @Cantidad
        BEGIN
            -- aqui mando error si no hay suficiente existensia
            THROW 50003, 'Stock insuficiente', 1;
        END

        -- aqui inserto la venta (cabesera)
        -- guardo el cliente y la fecha actual
        INSERT INTO Ventas (Id_Cliente, Fecha)
        VALUES (@Id_Cliente, GETDATE());

        -- aqui obtengo el id de la venta que acabo de insertar
        SET @Id_Venta = SCOPE_IDENTITY();

        -- aqui inserto el detalle de la venta
        -- guardo producto, cantidad y precio actual
        INSERT INTO DetalleVenta (Id_Venta, Id_Producto, Cantidad, Precio)
        VALUES (@Id_Venta, @Id_Producto, @Cantidad, @Precio);

        -- aqui actualizo el inventario restando la cantidad vendida
        UPDATE Productos
        SET Existencia = Existencia - @Cantidad
        WHERE Id_Producto = @Id_Producto;

        -- aqui confirmo la transaccion porque todo salio bien
        COMMIT TRANSACTION;

        PRINT 'Venta registrada correctamente';

    END TRY
    BEGIN CATCH
        -- aqui verifico si hay una transaccion activa
        IF @@TRANCOUNT > 0
            -- aqui desago todo si hubo error
            ROLLBACK TRANSACTION;

        -- aqui relanzo el error para que se vea fuera del procedimiento
        THROW;
    END CATCH
END;
GO


-- aqui inserto clientes de prueba
-- uno inactivo para probar errores
INSERT INTO Clientes (Nombre, Activo) VALUES
('Juan Pérez', 1),
('María López', 1),
('Carlos Ramírez', 0);

-- aqui inserto productos de prueba
-- uno sin stock para probar errores
INSERT INTO Productos (Nombre, Precio, Existencia) VALUES
('Laptop Gamer', 18000, 5),
('Mouse Inalámbrico', 300, 20),
('Teclado Mecánico', 1200, 0);


-- aqui ejecuto una venta correcta
EXEC RegistrarVenta 
    @Id_Cliente = 1,
    @Id_Producto = 1,
    @Cantidad = 2;

-- aqui pruebo cliente que no existe
EXEC RegistrarVenta 
    @Id_Cliente = 99,
    @Id_Producto = 1,
    @Cantidad = 1;

-- aqui pruebo cliente inactivo
EXEC RegistrarVenta 
    @Id_Cliente = 3,
    @Id_Producto = 1,
    @Cantidad = 1;

-- aqui pruebo producto que no existe
EXEC RegistrarVenta 
    @Id_Cliente = 1,
    @Id_Producto = 99,
    @Cantidad = 1;

-- aqui pruebo producto sin stock
EXEC RegistrarVenta 
    @Id_Cliente = 1,
    @Id_Producto = 3,
    @Cantidad = 1;

-- aqui pruebo cuando no alcansa el stock
EXEC RegistrarVenta 
    @Id_Cliente = 1,
    @Id_Producto = 1,
    @Cantidad = 10;


-- aqui consulto las ventas registradas
SELECT * FROM Ventas;

-- aqui consulto el detalle de las ventas
SELECT * FROM DetalleVenta;

-- aqui reviso como quedo el inventario
SELECT * FROM Productos;