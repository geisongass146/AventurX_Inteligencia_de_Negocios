/* AventurX - Fase 1: esquema transaccional
   SQL Server 2022. Ejecutar despues de 01_Crear_Base_Datos.sql.
   15 tablas originales y 1 extension para historial de inventario.
   No elimina datos ni objetos existentes.
*/
USE AventurX;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.PROVINCIA (
        id_provincia INT IDENTITY(1,1) PRIMARY KEY,
        nombre NVARCHAR(80) NOT NULL UNIQUE
    );

    CREATE TABLE dbo.CIUDAD (
        id_ciudad INT IDENTITY(1,1) PRIMARY KEY,
        nombre NVARCHAR(100) NOT NULL,
        id_provincia INT NOT NULL REFERENCES dbo.PROVINCIA(id_provincia),
        CONSTRAINT UQ_CIUDAD UNIQUE (id_provincia, nombre)
    );

    CREATE TABLE dbo.SUCURSAL (
        id_sucursal INT IDENTITY(1,1) PRIMARY KEY,
        nombre NVARCHAR(120) NOT NULL UNIQUE,
        direccion NVARCHAR(200) NOT NULL,
        telefono VARCHAR(20) NOT NULL,
        tipo NVARCHAR(12) NOT NULL CHECK (tipo IN (N'Física', N'En línea')),
        id_ciudad INT NOT NULL REFERENCES dbo.CIUDAD(id_ciudad)
    );

    CREATE TABLE dbo.EMPLEADO (
        id_empleado INT IDENTITY(1,1) PRIMARY KEY,
        cedula VARCHAR(10) NOT NULL UNIQUE,
        nombres NVARCHAR(100) NOT NULL,
        apellidos NVARCHAR(100) NOT NULL,
        cargo NVARCHAR(80) NOT NULL,
        fecha_ingreso DATE NOT NULL,
        estado NVARCHAR(10) NOT NULL CHECK (estado IN (N'Activo', N'Inactivo')),
        id_sucursal INT NOT NULL REFERENCES dbo.SUCURSAL(id_sucursal),
        CONSTRAINT UQ_EMPLEADO_SUCURSAL UNIQUE (id_empleado, id_sucursal)
    );

    CREATE TABLE dbo.CLIENTE (
        id_cliente INT IDENTITY(1,1) PRIMARY KEY,
        cedula_ruc VARCHAR(13) NOT NULL UNIQUE,
        nombres NVARCHAR(100) NOT NULL,
        apellidos NVARCHAR(100) NOT NULL,
        correo NVARCHAR(160) NULL,
        telefono VARCHAR(20) NULL,
        direccion NVARCHAR(200) NULL,
        genero NVARCHAR(25) NULL,
        fecha_nacimiento DATE NULL,
        fecha_registro DATE NOT NULL,
        id_ciudad INT NOT NULL REFERENCES dbo.CIUDAD(id_ciudad),
        CONSTRAINT CK_CLIENTE_FECHAS CHECK (fecha_nacimiento IS NULL OR fecha_nacimiento < fecha_registro)
    );

    CREATE TABLE dbo.CATEGORIA (
        id_categoria INT IDENTITY(1,1) PRIMARY KEY,
        nombre NVARCHAR(100) NOT NULL UNIQUE,
        descripcion NVARCHAR(300) NULL
    );

    CREATE TABLE dbo.MARCA (
        id_marca INT IDENTITY(1,1) PRIMARY KEY,
        nombre NVARCHAR(100) NOT NULL UNIQUE,
        pais_origen NVARCHAR(80) NOT NULL
    );

    CREATE TABLE dbo.PROVEEDOR (
        id_proveedor INT IDENTITY(1,1) PRIMARY KEY,
        razon_social NVARCHAR(150) NOT NULL,
        ruc VARCHAR(13) NOT NULL UNIQUE,
        telefono VARCHAR(20) NULL,
        correo NVARCHAR(160) NULL,
        direccion NVARCHAR(200) NOT NULL,
        id_ciudad INT NOT NULL REFERENCES dbo.CIUDAD(id_ciudad)
    );

    CREATE TABLE dbo.PRODUCTO (
        id_producto INT IDENTITY(1,1) PRIMARY KEY,
        sku VARCHAR(30) NOT NULL UNIQUE,
        nombre NVARCHAR(150) NOT NULL,
        descripcion NVARCHAR(300) NULL,
        talla NVARCHAR(20) NULL,
        color NVARCHAR(40) NULL,
        precio_costo DECIMAL(12,2) NOT NULL CHECK (precio_costo >= 0),
        precio_venta DECIMAL(12,2) NOT NULL CHECK (precio_venta >= 0),
        estado NVARCHAR(10) NOT NULL CHECK (estado IN (N'Activo', N'Inactivo')),
        id_categoria INT NOT NULL REFERENCES dbo.CATEGORIA(id_categoria),
        id_marca INT NOT NULL REFERENCES dbo.MARCA(id_marca)
    );

    CREATE TABLE dbo.INVENTARIO (
        id_sucursal INT NOT NULL REFERENCES dbo.SUCURSAL(id_sucursal),
        id_producto INT NOT NULL REFERENCES dbo.PRODUCTO(id_producto),
        stock_actual INT NOT NULL DEFAULT 0 CHECK (stock_actual >= 0),
        stock_minimo INT NOT NULL DEFAULT 0 CHECK (stock_minimo >= 0),
        stock_transito INT NOT NULL DEFAULT 0 CHECK (stock_transito >= 0),
        CONSTRAINT PK_INVENTARIO PRIMARY KEY (id_sucursal, id_producto)
    );

    CREATE TABLE dbo.METODO_PAGO (
        id_metodo_pago INT IDENTITY(1,1) PRIMARY KEY,
        nombre NVARCHAR(60) NOT NULL UNIQUE
    );

    CREATE TABLE dbo.VENTA (
        id_venta INT IDENTITY(1,1) PRIMARY KEY,
        fecha_venta DATETIME2(0) NOT NULL,
        canal NVARCHAR(12) NOT NULL CHECK (canal IN (N'Física', N'En línea')),
        subtotal DECIMAL(14,2) NOT NULL CHECK (subtotal >= 0),
        descuento DECIMAL(14,2) NOT NULL DEFAULT 0,
        iva DECIMAL(14,2) NOT NULL DEFAULT 0 CHECK (iva >= 0),
        total AS (CONVERT(DECIMAL(14,2), subtotal - descuento + iva)) PERSISTED,
        estado NVARCHAR(12) NOT NULL CHECK (estado IN (N'Completada', N'Anulada')),
        id_cliente INT NOT NULL REFERENCES dbo.CLIENTE(id_cliente),
        id_empleado INT NOT NULL,
        id_sucursal INT NOT NULL REFERENCES dbo.SUCURSAL(id_sucursal),
        id_metodo_pago INT NOT NULL REFERENCES dbo.METODO_PAGO(id_metodo_pago),
        CONSTRAINT FK_VENTA_EMPLEADO_SUCURSAL FOREIGN KEY (id_empleado, id_sucursal)
            REFERENCES dbo.EMPLEADO(id_empleado, id_sucursal),
        CONSTRAINT CK_VENTA_DESCUENTO CHECK (descuento >= 0 AND descuento <= subtotal)
    );

    CREATE TABLE dbo.DETALLE_VENTA (
        id_detalle_venta INT IDENTITY(1,1) PRIMARY KEY,
        cantidad INT NOT NULL CHECK (cantidad > 0),
        precio_unitario DECIMAL(12,2) NOT NULL CHECK (precio_unitario >= 0),
        descuento DECIMAL(14,2) NOT NULL DEFAULT 0,
        subtotal AS (CONVERT(DECIMAL(14,2), cantidad * precio_unitario - descuento)) PERSISTED,
        id_venta INT NOT NULL REFERENCES dbo.VENTA(id_venta),
        id_producto INT NOT NULL REFERENCES dbo.PRODUCTO(id_producto),
        costo_unitario DECIMAL(12,2) NOT NULL CHECK (costo_unitario >= 0),
        CONSTRAINT CK_DETALLE_VENTA_DESCUENTO CHECK (descuento >= 0 AND descuento <= cantidad * precio_unitario)
    );

    CREATE TABLE dbo.COMPRA (
        id_compra INT IDENTITY(1,1) PRIMARY KEY,
        fecha_compra DATE NOT NULL,
        total DECIMAL(14,2) NOT NULL CHECK (total >= 0),
        estado NVARCHAR(12) NOT NULL CHECK (estado IN (N'En tránsito', N'Recibida', N'Anulada')),
        id_proveedor INT NOT NULL REFERENCES dbo.PROVEEDOR(id_proveedor),
        id_sucursal INT NOT NULL REFERENCES dbo.SUCURSAL(id_sucursal),
        fecha_recepcion DATE NULL,
        CONSTRAINT CK_COMPRA_RECEPCION CHECK (
            (estado = N'Recibida' AND fecha_recepcion IS NOT NULL AND fecha_recepcion >= fecha_compra)
            OR (estado IN (N'En tránsito', N'Anulada') AND fecha_recepcion IS NULL)
        )
    );

    CREATE TABLE dbo.DETALLE_COMPRA (
        id_detalle_compra INT IDENTITY(1,1) PRIMARY KEY,
        cantidad INT NOT NULL CHECK (cantidad > 0),
        costo_unitario DECIMAL(12,2) NOT NULL CHECK (costo_unitario >= 0),
        subtotal AS (CONVERT(DECIMAL(14,2), cantidad * costo_unitario)) PERSISTED,
        id_compra INT NOT NULL REFERENCES dbo.COMPRA(id_compra),
        id_producto INT NOT NULL REFERENCES dbo.PRODUCTO(id_producto)
    );

    -- Extension del MER: una fila por fecha de corte, sucursal y producto.
    CREATE TABLE dbo.HISTORIAL_INVENTARIO (
        fecha_corte DATE NOT NULL,
        id_sucursal INT NOT NULL,
        id_producto INT NOT NULL,
        stock_actual INT NOT NULL CHECK (stock_actual >= 0),
        stock_minimo INT NOT NULL CHECK (stock_minimo >= 0),
        stock_transito INT NOT NULL CHECK (stock_transito >= 0),
        CONSTRAINT PK_HISTORIAL_INVENTARIO PRIMARY KEY (fecha_corte, id_sucursal, id_producto),
        CONSTRAINT FK_HISTORIAL_INVENTARIO FOREIGN KEY (id_sucursal, id_producto)
            REFERENCES dbo.INVENTARIO(id_sucursal, id_producto)
    );

    CREATE INDEX IX_VENTA_FECHA ON dbo.VENTA(fecha_venta);
    CREATE INDEX IX_DETALLE_VENTA_VENTA ON dbo.DETALLE_VENTA(id_venta);
    CREATE INDEX IX_DETALLE_VENTA_PRODUCTO ON dbo.DETALLE_VENTA(id_producto);
    CREATE INDEX IX_COMPRA_FECHA ON dbo.COMPRA(fecha_compra);
    CREATE INDEX IX_DETALLE_COMPRA_COMPRA ON dbo.DETALLE_COMPRA(id_compra);
    CREATE INDEX IX_DETALLE_COMPRA_PRODUCTO ON dbo.DETALLE_COMPRA(id_producto);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- Evidencia de implementacion: 16 tablas de usuario si la BD estaba vacia.
SELECT COUNT(*) AS TotalTablas FROM sys.tables WHERE is_ms_shipped = 0;
SELECT name AS NombreTabla FROM sys.tables WHERE is_ms_shipped = 0 ORDER BY name;
GO
