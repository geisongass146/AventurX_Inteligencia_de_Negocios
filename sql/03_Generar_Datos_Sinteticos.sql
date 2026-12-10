/* AventurX - Fase 1 - Datos sinteticos generados con asistencia de ChatGPT.
   SQL Server 2022. Ejecutar una sola vez despues de 02_Crear_Tablas.sql.
   Periodo de ventas: 2023-01-01 a 2026-11-30. Las compras iniciales se ordenan
   en diciembre de 2022 y se reciben el 1 de enero de 2023.
   Identidades, contactos, marcas y empresas son ficticios; no son datos reales.
   IVA simulado: 12% hasta marzo 2024 y 15% despues (supuesto del escenario,
   no certificacion de normativa tributaria). Precios en USD sin IVA.
   Generacion reproducible con funciones deterministas y semilla fija.
   No elimina registros; si alguna tabla ya tiene datos, se detiene.
*/
USE AventurX;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF EXISTS (SELECT 1 FROM dbo.PROVINCIA) OR EXISTS (SELECT 1 FROM dbo.CIUDAD)
 OR EXISTS (SELECT 1 FROM dbo.SUCURSAL) OR EXISTS (SELECT 1 FROM dbo.EMPLEADO)
 OR EXISTS (SELECT 1 FROM dbo.CLIENTE) OR EXISTS (SELECT 1 FROM dbo.CATEGORIA)
 OR EXISTS (SELECT 1 FROM dbo.MARCA) OR EXISTS (SELECT 1 FROM dbo.PROVEEDOR)
 OR EXISTS (SELECT 1 FROM dbo.PRODUCTO) OR EXISTS (SELECT 1 FROM dbo.INVENTARIO)
 OR EXISTS (SELECT 1 FROM dbo.METODO_PAGO) OR EXISTS (SELECT 1 FROM dbo.VENTA)
 OR EXISTS (SELECT 1 FROM dbo.DETALLE_VENTA) OR EXISTS (SELECT 1 FROM dbo.COMPRA)
 OR EXISTS (SELECT 1 FROM dbo.DETALLE_COMPRA) OR EXISTS (SELECT 1 FROM dbo.HISTORIAL_INVENTARIO)
 THROW 51000, N'Hay datos existentes. No ejecutar nuevamente el generador.', 1;

 CREATE TABLE #N(n INT PRIMARY KEY);
 ;WITH D AS (SELECT v FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) d(v))
 INSERT #N SELECT 1+a.v+10*b.v+100*c.v+1000*d.v+10000*e.v
 FROM D a CROSS JOIN D b CROSS JOIN D c CROSS JOIN D d CROSS JOIN D e
 WHERE a.v+10*b.v+100*c.v+1000*d.v+10000*e.v < 30000;

 SET IDENTITY_INSERT dbo.PROVINCIA ON;
 INSERT dbo.PROVINCIA(id_provincia,nombre) VALUES
 (1,N'Azuay'),(2,N'Bolívar'),(3,N'Cañar'),(4,N'Carchi'),(5,N'Chimborazo'),(6,N'Cotopaxi'),
 (7,N'El Oro'),(8,N'Esmeraldas'),(9,N'Galápagos'),(10,N'Guayas'),(11,N'Imbabura'),(12,N'Loja'),
 (13,N'Los Ríos'),(14,N'Manabí'),(15,N'Morona Santiago'),(16,N'Napo'),(17,N'Orellana'),
 (18,N'Pastaza'),(19,N'Pichincha'),(20,N'Santa Elena'),(21,N'Santo Domingo de los Tsáchilas'),
 (22,N'Sucumbíos'),(23,N'Tungurahua'),(24,N'Zamora Chinchipe');
 SET IDENTITY_INSERT dbo.PROVINCIA OFF;
 SET IDENTITY_INSERT dbo.CIUDAD ON;
 INSERT dbo.CIUDAD(id_ciudad,nombre,id_provincia) VALUES
 (1,N'Guayaquil',10),(2,N'Quito',19),(3,N'Cuenca',1),(4,N'Manta',14),(5,N'Ambato',23),
 (6,N'Durán',10),(7,N'Samborondón',10),(8,N'Milagro',10),(9,N'Daule',10),
 (10,N'Portoviejo',14),(11,N'Chone',14),(12,N'Riobamba',5),(13,N'Latacunga',6),
 (14,N'Ibarra',11),(15,N'Otavalo',11),(16,N'Loja',12),(17,N'Catamayo',12),
 (18,N'Machala',7),(19,N'Pasaje',7),(20,N'Esmeraldas',8),(21,N'Atacames',8),
 (22,N'Babahoyo',13),(23,N'Quevedo',13),(24,N'Santa Elena',20),(25,N'Salinas',20),
 (26,N'Santo Domingo',21),(27,N'Guaranda',2),(28,N'Azogues',3),(29,N'La Troncal',3),
 (30,N'Tulcán',4),(31,N'Puerto Baquerizo Moreno',9),(32,N'Macas',15),(33,N'Tena',16),
 (34,N'Francisco de Orellana',17),(35,N'Puyo',18),(36,N'Nueva Loja',22),(37,N'Zamora',24),
 (38,N'Rumiñahui (Sangolquí)',19),(39,N'Cayambe',19),(40,N'Gualaceo',1);
 SET IDENTITY_INSERT dbo.CIUDAD OFF;
 SET IDENTITY_INSERT dbo.SUCURSAL ON;
 INSERT dbo.SUCURSAL(id_sucursal,nombre,direccion,telefono,tipo,id_ciudad) VALUES
 (1,N'AventurX Guayaquil',N'Local simulado GYE-01','0000000001',N'Física',1),
 (2,N'AventurX Quito',N'Local simulado UIO-01','0000000002',N'Física',2),
 (3,N'AventurX Cuenca',N'Local simulado CUE-01','0000000003',N'Física',3),
 (4,N'AventurX Manta',N'Local simulado MEC-01','0000000004',N'Física',4),
 (5,N'AventurX Ambato',N'Local simulado AMB-01','0000000005',N'Física',5),
 (6,N'AventurX Online',N'Centro de despacho simulado','0000000006',N'En línea',1);
 SET IDENTITY_INSERT dbo.SUCURSAL OFF;

 CREATE TABLE #Nombre(n INT PRIMARY KEY, nombre NVARCHAR(50), genero NVARCHAR(25));
 INSERT #Nombre VALUES (1,N'Andrea',N'Femenino'),(2,N'Carlos',N'Masculino'),(3,N'Valeria',N'Femenino'),(4,N'Diego',N'Masculino'),(5,N'Daniela',N'Femenino'),(6,N'Mateo',N'Masculino'),(7,N'Camila',N'Femenino'),(8,N'Luis',N'Masculino'),(9,N'Sofía',N'Femenino'),(10,N'Andrés',N'Masculino'),(11,N'Gabriela',N'Femenino'),(12,N'Javier',N'Masculino'),(13,N'Paula',N'Femenino'),(14,N'Miguel',N'Masculino'),(15,N'Lucía',N'Femenino'),(16,N'Sebastián',N'Masculino'),(17,N'Isabel',N'Femenino'),(18,N'José',N'Masculino'),(19,N'Natalia',N'Femenino'),(20,N'David',N'Masculino'),(21,N'Fernanda',N'Femenino'),(22,N'Emilio',N'Masculino'),(23,N'María',N'Femenino'),(24,N'Jorge',N'Masculino');
 CREATE TABLE #Apellido(n INT PRIMARY KEY, apellido NVARCHAR(50));
 INSERT #Apellido VALUES (1,N'García'),(2,N'Zambrano'),(3,N'Mendoza'),(4,N'Vera'),(5,N'Torres'),(6,N'Vargas'),(7,N'Mora'),(8,N'Castro'),(9,N'Paredes'),(10,N'Romero'),(11,N'León'),(12,N'Rojas'),(13,N'Molina'),(14,N'Ruiz'),(15,N'Andrade'),(16,N'Navarro'),(17,N'Vega'),(18,N'Ortiz'),(19,N'Flores'),(20,N'Chávez'),(21,N'Cedeño'),(22,N'Ponce'),(23,N'Mejía'),(24,N'López');
 SET IDENTITY_INSERT dbo.EMPLEADO ON;
 INSERT dbo.EMPLEADO(id_empleado,cedula,nombres,apellidos,cargo,fecha_ingreso,estado,id_sucursal)
 SELECT #N.n,RIGHT('0000000000'+CONVERT(VARCHAR(10),#N.n),10),nom.nombre,CONCAT(a.apellido,N' ',b.apellido),
 CASE WHEN (#N.n-1)%10=9 THEN N'Administrador' WHEN (#N.n-1)%10=8 THEN N'Encargado de inventario' WHEN #N.n>50 THEN N'Asesor en línea' ELSE N'Asesor comercial' END,
 DATEADD(day,-(30+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',#N.n,11,2026)),1,4))&2147483647)%700),CONVERT(date,'20230101')),
 N'Activo',1+(#N.n-1)/10
 FROM #N JOIN #Nombre nom ON nom.n=1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',#N.n,12,2026)),1,4))&2147483647)%24
 JOIN #Apellido a ON a.n=1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',#N.n,13,2026)),1,4))&2147483647)%24
 JOIN #Apellido b ON b.n=1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',#N.n,14,2026)),1,4))&2147483647)%24 WHERE #N.n<=60;
 SET IDENTITY_INSERT dbo.EMPLEADO OFF;
 SET IDENTITY_INSERT dbo.CLIENTE ON;
 INSERT dbo.CLIENTE(id_cliente,cedula_ruc,nombres,apellidos,correo,telefono,direccion,genero,fecha_nacimiento,fecha_registro,id_ciudad)
 SELECT x.n,RIGHT('0000000000'+CONVERT(VARCHAR(10),100000+x.n),10),nom.nombre,CONCAT(a.apellido,N' ',b.apellido),
 CASE WHEN x.n%19=0 THEN NULL ELSE CONCAT('cliente',x.n,'@example.invalid') END,
 CASE WHEN x.n%23=0 THEN NULL ELSE RIGHT('0000000000'+CONVERT(VARCHAR(10),200000+x.n),10) END,
 CONCAT(N'Dirección ficticia ',x.n),CASE WHEN x.n%31=0 THEN NULL ELSE nom.genero END,
 DATEADD(day,-(6575+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,25,2026)),1,4))&2147483647)%19000),r.fecha),r.fecha,
 CASE WHEN x.n%10<6 THEN 1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,26,2026)),1,4))&2147483647)%5 ELSE 6+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,27,2026)),1,4))&2147483647)%35 END
 FROM #N x JOIN #Nombre nom ON nom.n=1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,22,2026)),1,4))&2147483647)%24
 JOIN #Apellido a ON a.n=1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,23,2026)),1,4))&2147483647)%24
 JOIN #Apellido b ON b.n=1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,24,2026)),1,4))&2147483647)%24
 CROSS APPLY (SELECT CASE WHEN x.n<=1200 THEN DATEADD(day,-(x.n%500+1),CONVERT(date,'20230101')) ELSE DATEADD(month,(x.n-1201)*47/3800,CONVERT(date,'20230101')) END fecha) r
 WHERE x.n<=5000;
 SET IDENTITY_INSERT dbo.CLIENTE OFF;
 SET IDENTITY_INSERT dbo.CATEGORIA ON;
 INSERT dbo.CATEGORIA(id_categoria,nombre,descripcion) VALUES
 (1,N'Calzado',N'Calzado deportivo y de aventura'),(2,N'Ropa deportiva',N'Prendas de entrenamiento'),(3,N'Accesorios',N'Complementos deportivos'),(4,N'Ciclismo',N'Equipamiento para bicicleta'),(5,N'Camping',N'Equipamiento de campamento'),(6,N'Fitness',N'Equipamiento para entrenamiento'),(7,N'Deportes de aventura',N'Equipamiento de actividades al aire libre'),(8,N'Deportes de equipo',N'Artículos para disciplinas colectivas');
 SET IDENTITY_INSERT dbo.CATEGORIA OFF;
 SET IDENTITY_INSERT dbo.MARCA ON;
 INSERT dbo.MARCA(id_marca,nombre,pais_origen) VALUES
 (1,N'AltoNexo',N'Ecuador'),
 (2,N'RocaViva',N'Colombia'),
 (3,N'PulsoAndino',N'Perú'),
 (4,N'VeloCumbre',N'Brasil'),
 (5,N'BravaRuta',N'México'),
 (6,N'NorteActivo',N'China'),
 (7,N'SelvaPro',N'Vietnam'),
 (8,N'PicoAzul',N'Estados Unidos'),
 (9,N'ArcoSport',N'Alemania'),
 (10,N'SendaMax',N'España'),
 (11,N'TerraImpulso',N'Ecuador'),
 (12,N'NubeTrail',N'Colombia'),
 (13,N'RitmoX',N'Perú'),
 (14,N'FuerzaNativa',N'Brasil'),
 (15,N'OndaFit',N'México'),
 (16,N'VectorPeak',N'China'),
 (17,N'RutaNova',N'Vietnam'),
 (18,N'CimaFlex',N'Estados Unidos'),
 (19,N'BosqueVital',N'Alemania'),
 (20,N'SprintLuz',N'España'),
 (21,N'KumbreLab',N'Ecuador'),
 (22,N'AtletaSur',N'Colombia'),
 (23,N'NexoBike',N'Perú'),
 (24,N'AireLibreX',N'Brasil'),
 (25,N'HorizontePro',N'México'),
 (26,N'VérticeFit',N'China'),
 (27,N'RíoMotion',N'Vietnam'),
 (28,N'PáramoGear',N'Estados Unidos'),
 (29,N'EcoPaso',N'Alemania'),
 (30,N'CostaRun',N'España');
 SET IDENTITY_INSERT dbo.MARCA OFF;
 SET IDENTITY_INSERT dbo.PROVEEDOR ON;
 INSERT dbo.PROVEEDOR(id_proveedor,razon_social,ruc,telefono,correo,direccion,id_ciudad)
 SELECT n,CONCAT(N'Distribuidora deportiva ficticia ',n,N' S.A.'),RIGHT('0000000000000'+CONVERT(VARCHAR(13),300000+n),13),
 RIGHT('0000000000'+CONVERT(VARCHAR(10),400000+n),10),CONCAT('proveedor',n,'@example.invalid'),CONCAT(N'Bodega simulada ',n),1+(n-1)%5
 FROM #N WHERE n<=25;
 SET IDENTITY_INSERT dbo.PROVEEDOR OFF;

 CREATE TABLE #TipoProducto(cat INT, variante INT, nombre NVARCHAR(80), base DECIMAL(12,2), PRIMARY KEY(cat,variante));
 INSERT #TipoProducto VALUES
 (1,0,N'Zapatillas running',35),(1,1,N'Botas trekking',52),(1,2,N'Zapatillas training',32),(1,3,N'Calzado trail',44),(1,4,N'Sandalias deportivas',16),
 (2,0,N'Camiseta técnica',9),(2,1,N'Pantalón deportivo',17),(2,2,N'Chaqueta ligera',24),(2,3,N'Leggings deportivos',14),(2,4,N'Short deportivo',11),
 (3,0,N'Botella térmica',8),(3,1,N'Mochila deportiva',15),(3,2,N'Gorra deportiva',5),(3,3,N'Toalla deportiva',4),(3,4,N'Riñonera',7),
 (4,0,N'Casco ciclismo',22),(4,1,N'Guantes ciclismo',8),(4,2,N'Bomba de aire',10),(4,3,N'Luces bicicleta',9),(4,4,N'Bicicleta recreativa',180),
 (5,0,N'Carpa',42),(5,1,N'Saco de dormir',24),(5,2,N'Linterna camping',8),(5,3,N'Colchoneta camping',15),(5,4,N'Cocina portátil',28),
 (6,0,N'Mancuernas',16),(6,1,N'Banda elástica',5),(6,2,N'Esterilla yoga',10),(6,3,N'Kettlebell',22),(6,4,N'Cuerda de salto',4),
 (7,0,N'Bastones trekking',19),(7,1,N'Bolsa impermeable',11),(7,2,N'Brújula',8),(7,3,N'Mochila senderismo',35),(7,4,N'Gafas deportivas',13),
 (8,0,N'Balón fútbol',13),(8,1,N'Balón básquet',16),(8,2,N'Balón vóley',14),(8,3,N'Conos entrenamiento',7),(8,4,N'Rodilleras deportivas',9);
 SET IDENTITY_INSERT dbo.PRODUCTO ON;
 INSERT dbo.PRODUCTO(id_producto,sku,nombre,descripcion,talla,color,precio_costo,precio_venta,estado,id_categoria,id_marca)
 SELECT x.n,CONCAT('AVX-',RIGHT('00000'+CONVERT(VARCHAR(5),x.n),5)),CONCAT(t.nombre,N' ',m.nombre,N' - M',x.n),
 CONCAT(N'Producto sintético de catálogo: ',t.nombre),
 CASE WHEN t.cat=1 THEN CONVERT(NVARCHAR(20),36+(x.n%10)) WHEN t.cat=2 THEN CHOOSE(1+x.n%5,N'XS',N'S',N'M',N'L',N'XL') ELSE NULL END,
 CHOOSE(1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,32,2026)),1,4))&2147483647)%6,N'Negro',N'Azul',N'Rojo',N'Gris',N'Verde',N'Blanco'),
 pr.costo,CONVERT(DECIMAL(12,2),ROUND(pr.costo*(1.40+(x.n%16)*0.025),2)),N'Activo',t.cat,m.id_marca
 FROM #N x JOIN #TipoProducto t ON t.cat=1+(x.n-1)%8 AND t.variante=((x.n-1)/8)%5
 JOIN dbo.MARCA m ON m.id_marca=1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,31,2026)),1,4))&2147483647)%30
 CROSS APPLY (SELECT CONVERT(DECIMAL(12,2),t.base*(0.85+(x.n%21)*0.025)) costo) pr WHERE x.n<=500;
 SET IDENTITY_INSERT dbo.PRODUCTO OFF;
 SET IDENTITY_INSERT dbo.METODO_PAGO ON;
 INSERT dbo.METODO_PAGO(id_metodo_pago,nombre) VALUES (1,N'Efectivo'),(2,N'Tarjeta de débito'),(3,N'Tarjeta de crédito'),(4,N'Transferencia'),(5,N'Pago digital');
 SET IDENTITY_INSERT dbo.METODO_PAGO OFF;
 INSERT dbo.INVENTARIO(id_sucursal,id_producto,stock_actual,stock_minimo,stock_transito)
 SELECT s.id_sucursal,p.id_producto,0,5+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',s.id_sucursal,p.id_producto,41)),1,4))&2147483647)%11,0 FROM dbo.SUCURSAL s CROSS JOIN dbo.PRODUCTO p;

 -- 30 000 ventas. Meses con pesos superiores en noviembre y diciembre;
 -- crecimiento progresivo, sucursales de distinta demanda, clientes recurrentes.
 CREATE TABLE #Mes(m INT PRIMARY KEY, inicio DATE, fin DATE, peso INT);
 INSERT #Mes SELECT n-1,DATEADD(month,n-1,CONVERT(date,'20230101')),EOMONTH(DATEADD(month,n-1,CONVERT(date,'20230101'))),
 10+(n-1)/12*2+CASE WHEN MONTH(DATEADD(month,n-1,CONVERT(date,'20230101'))) IN(11,12) THEN 6 ELSE 0 END FROM #N WHERE n<=47;
 SELECT m,inicio,fin,SUM(peso) OVER(ORDER BY m)-peso AS desde,SUM(peso) OVER(ORDER BY m) AS hasta INTO #Peso FROM #Mes;
 DECLARE @peso INT=(SELECT SUM(peso) FROM #Mes);
 CREATE TABLE #Ventas(id INT PRIMARY KEY,fecha DATETIME2(0),mes INT,suc INT,cliente INT,empleado INT,pago INT,anulada BIT);
 INSERT #Ventas
 SELECT x.n,DATEADD(minute,480+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,53,2026)),1,4))&2147483647)%780,CONVERT(datetime2(0),DATEADD(day,(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,52,2026)),1,4))&2147483647)%DAY(m.fin),m.inicio))),
 m.m,s.suc,1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,55,2026)),1,4))&2147483647)%CASE WHEN x.n%5=0 THEN 350 ELSE 1200+3800*(m.m+1)/47 END,
 (s.suc-1)*10+1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,56,2026)),1,4))&2147483647)%8,
 CASE WHEN s.suc=6 THEN 2+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,57,2026)),1,4))&2147483647)%4 ELSE 1+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,57,2026)),1,4))&2147483647)%5 END,
 CASE WHEN (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,58,2026)),1,4))&2147483647)%100<3 THEN 1 ELSE 0 END
 FROM #N x JOIN #Peso m ON (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,51,2026)),1,4))&2147483647)%@peso>=m.desde AND (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,51,2026)),1,4))&2147483647)%@peso<m.hasta
 CROSS APPLY (SELECT (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',x.n,54,2026)),1,4))&2147483647)%100 r) h
 CROSS APPLY (SELECT CASE WHEN h.r<28 THEN 1 WHEN h.r<50 THEN 2 WHEN h.r<65 THEN 3 WHEN h.r<76 THEN 4 WHEN h.r<85 THEN 5 ELSE 6 END suc) s;
 CREATE TABLE #Lineas(id INT,producto INT,cantidad INT,precio DECIMAL(12,2),descuento DECIMAL(14,2),costo DECIMAL(12,2),PRIMARY KEY(id,producto));
 INSERT #Lineas
 SELECT v.id,p.id_producto,q.cantidad,pr.precio,ROUND(q.cantidad*pr.precio*pr.tasa,2),pr.costo
 FROM #Ventas v CROSS JOIN (VALUES(0),(1),(2)) l(k)
 CROSS APPLY (SELECT CASE WHEN v.id%4=0 THEN (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',v.id,61,2026)),1,4))&2147483647)%120 ELSE (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',v.id,61,2026)),1,4))&2147483647)%500 END semilla) b
 JOIN dbo.PRODUCTO p ON p.id_producto=1+(b.semilla+137*l.k)%500
 CROSS APPLY (SELECT 1+CASE WHEN (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',v.id,l.k,62)),1,4))&2147483647)%100<22 THEN 1 ELSE 0 END cantidad) q
 CROSS APPLY (SELECT CONVERT(DECIMAL(12,2),ROUND(p.precio_venta*(0.94+0.02*(v.mes/12)),2)) precio,
 CONVERT(DECIMAL(12,2),ROUND(p.precio_costo*(0.94+0.02*(v.mes/12)),2)) costo,
 CONVERT(DECIMAL(5,2),CASE WHEN MONTH(v.fecha) IN(11,12) AND v.id%3=0 THEN 0.15 WHEN (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',v.id,l.k,63)),1,4))&2147483647)%5=0 THEN 0.10 ELSE 0 END) tasa) pr
 WHERE l.k<2+v.id%2;
 SET IDENTITY_INSERT dbo.VENTA ON;
 INSERT dbo.VENTA(id_venta,fecha_venta,canal,subtotal,descuento,iva,estado,id_cliente,id_empleado,id_sucursal,id_metodo_pago)
 SELECT v.id,v.fecha,s.tipo,a.bruto,a.desc_total,ROUND((a.bruto-a.desc_total)*CASE WHEN v.fecha<'20240401' THEN 0.12 ELSE 0.15 END,2),
 CASE WHEN v.anulada=1 THEN N'Anulada' ELSE N'Completada' END,v.cliente,v.empleado,v.suc,v.pago
 FROM #Ventas v JOIN dbo.SUCURSAL s ON s.id_sucursal=v.suc
 JOIN (SELECT id,SUM(cantidad*precio) bruto,SUM(descuento) desc_total FROM #Lineas GROUP BY id) a ON a.id=v.id;
 SET IDENTITY_INSERT dbo.VENTA OFF;
 INSERT dbo.DETALLE_VENTA(cantidad,precio_unitario,descuento,id_venta,id_producto,costo_unitario)
 SELECT cantidad,precio,descuento,id,producto,costo FROM #Lineas;

 -- Compras y stock: se simula reposicion al inicio del mes y ventas durante el mes.
 -- Las ventas anuladas no afectan existencias. Cada corte se reconcilia con movimientos.
 SELECT v.mes,v.suc,l.producto,SUM(l.cantidad) unidades INTO #Demanda
 FROM #Ventas v JOIN #Lineas l ON l.id=v.id WHERE v.anulada=0 GROUP BY v.mes,v.suc,l.producto;
 CREATE UNIQUE CLUSTERED INDEX IX_Demanda ON #Demanda(mes,suc,producto);
 CREATE TABLE #Recepcion(suc INT,producto INT,proveedor INT,cantidad INT,costo DECIMAL(12,2),PRIMARY KEY(suc,producto));
 DECLARE @m INT=0,@inicio DATE,@fin DATE,@pedido DATE;
 WHILE @m<47
 BEGIN
  SELECT @inicio=inicio,@fin=fin FROM #Mes WHERE m=@m;
  SET @pedido=DATEADD(day,-5,@inicio);
  DELETE FROM #Recepcion;
  INSERT #Recepcion
  SELECT i.id_sucursal,i.id_producto,1+((p.id_categoria-1+@m*3)%25),
  a.necesario,CONVERT(DECIMAL(12,2),ROUND(p.precio_costo*(0.94+0.02*(@m/12)),2))
  FROM dbo.INVENTARIO i JOIN dbo.PRODUCTO p ON p.id_producto=i.id_producto
  LEFT JOIN #Demanda d ON d.mes=@m AND d.suc=i.id_sucursal AND d.producto=i.id_producto
  CROSS APPLY (SELECT ISNULL(d.unidades,0)+CASE WHEN (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',i.id_sucursal,i.id_producto,@m,71)),1,4))&2147483647)%100<18 THEN 2 ELSE 8+(CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',i.id_sucursal,i.id_producto,@m,72)),1,4))&2147483647)%16 END-i.stock_actual necesario) a
  WHERE a.necesario>0;
  INSERT dbo.COMPRA(fecha_compra,total,estado,id_proveedor,id_sucursal,fecha_recepcion)
  SELECT @pedido,SUM(cantidad*costo),N'Recibida',proveedor,suc,@inicio FROM #Recepcion GROUP BY proveedor,suc;
  INSERT dbo.DETALLE_COMPRA(cantidad,costo_unitario,id_compra,id_producto)
  SELECT r.cantidad,r.costo,c.id_compra,r.producto FROM #Recepcion r JOIN dbo.COMPRA c ON c.fecha_compra=@pedido AND c.fecha_recepcion=@inicio AND c.id_proveedor=r.proveedor AND c.id_sucursal=r.suc;
  UPDATE i SET stock_actual=i.stock_actual+ISNULL(r.cantidad,0)-ISNULL(d.unidades,0)
  FROM dbo.INVENTARIO i LEFT JOIN #Recepcion r ON r.suc=i.id_sucursal AND r.producto=i.id_producto
  LEFT JOIN #Demanda d ON d.mes=@m AND d.suc=i.id_sucursal AND d.producto=i.id_producto;
  INSERT dbo.HISTORIAL_INVENTARIO(fecha_corte,id_sucursal,id_producto,stock_actual,stock_minimo,stock_transito)
  SELECT @fin,id_sucursal,id_producto,stock_actual,stock_minimo,0 FROM dbo.INVENTARIO;
  SET @m+=1;
 END;
 -- Pedidos pendientes al cierre y algunos pedidos anulados (sin efecto en stock).
 DELETE FROM #Recepcion;
 INSERT #Recepcion SELECT i.id_sucursal,i.id_producto,1+(p.id_categoria+11)%25,8+(p.id_producto%12),p.precio_costo
 FROM dbo.INVENTARIO i JOIN dbo.PRODUCTO p ON p.id_producto=i.id_producto WHERE (CONVERT(INT,SUBSTRING(HASHBYTES('SHA2_256',CONCAT_WS('|',i.id_sucursal,i.id_producto,81)),1,4))&2147483647)%100<12;
 INSERT dbo.COMPRA(fecha_compra,total,estado,id_proveedor,id_sucursal,fecha_recepcion)
 SELECT '20261125',SUM(cantidad*costo),N'En tránsito',proveedor,suc,NULL FROM #Recepcion GROUP BY proveedor,suc;
 INSERT dbo.DETALLE_COMPRA(cantidad,costo_unitario,id_compra,id_producto)
 SELECT r.cantidad,r.costo,c.id_compra,r.producto FROM #Recepcion r JOIN dbo.COMPRA c ON c.fecha_compra='20261125' AND c.estado=N'En tránsito' AND c.id_proveedor=r.proveedor AND c.id_sucursal=r.suc;
 INSERT dbo.COMPRA(fecha_compra,total,estado,id_proveedor,id_sucursal,fecha_recepcion)
 SELECT DATEADD(day,10,inicio),100,N'Anulada',1+m%25,1+m%6,NULL FROM #Mes WHERE m%4=0;
 -- 1 detalle de compra anulada con total coincidente; no se recibe ni se contabiliza como stock.
 INSERT dbo.DETALLE_COMPRA(cantidad,costo_unitario,id_compra,id_producto)
 SELECT 2,50,id_compra,1 FROM dbo.COMPRA WHERE estado=N'Anulada';

 -- Historico en transito: compras emitidas antes del corte pero no recibidas a esa fecha.
 ;WITH T AS (
 SELECT m.fin,c.id_sucursal,d.id_producto,SUM(d.cantidad) unidades
 FROM #Mes m JOIN dbo.COMPRA c ON c.fecha_compra<=m.fin AND c.estado<>N'Anulada' AND (c.fecha_recepcion IS NULL OR c.fecha_recepcion>m.fin)
 JOIN dbo.DETALLE_COMPRA d ON d.id_compra=c.id_compra GROUP BY m.fin,c.id_sucursal,d.id_producto)
 UPDATE h SET stock_transito=t.unidades FROM dbo.HISTORIAL_INVENTARIO h JOIN T t ON t.fin=h.fecha_corte AND t.id_sucursal=h.id_sucursal AND t.id_producto=h.id_producto;
 UPDATE i SET stock_transito=h.stock_transito FROM dbo.INVENTARIO i JOIN dbo.HISTORIAL_INVENTARIO h ON h.id_sucursal=i.id_sucursal AND h.id_producto=i.id_producto AND h.fecha_corte='20261130';

 -- Validaciones esenciales antes de confirmar la transaccion.
 IF (SELECT COUNT(*) FROM dbo.VENTA)<>30000 OR (SELECT COUNT(*) FROM dbo.DETALLE_VENTA)<>75000 OR (SELECT COUNT(*) FROM dbo.HISTORIAL_INVENTARIO)<>141000
 THROW 51001,N'Cantidad de registros inesperada.',1;
 IF EXISTS (SELECT 1 FROM dbo.VENTA v JOIN dbo.CLIENTE c ON c.id_cliente=v.id_cliente JOIN dbo.EMPLEADO e ON e.id_empleado=v.id_empleado WHERE v.fecha_venta<c.fecha_registro OR v.fecha_venta<e.fecha_ingreso)
 THROW 51002,N'Fechas de clientes o empleados inconsistentes.',1;
 IF EXISTS (SELECT 1 FROM dbo.VENTA v LEFT JOIN (SELECT id_venta,SUM(cantidad*precio_unitario) bruto,SUM(descuento) desc_total FROM dbo.DETALLE_VENTA GROUP BY id_venta) d ON d.id_venta=v.id_venta WHERE d.id_venta IS NULL OR v.subtotal<>d.bruto OR v.descuento<>d.desc_total)
 THROW 51003,N'Importes de ventas inconsistentes.',1;
 IF EXISTS (SELECT 1 FROM dbo.COMPRA c LEFT JOIN (SELECT id_compra,SUM(subtotal) total FROM dbo.DETALLE_COMPRA GROUP BY id_compra) d ON d.id_compra=c.id_compra WHERE d.id_compra IS NULL OR c.total<>d.total)
 THROW 51004,N'Importes de compras inconsistentes.',1;
 DROP TABLE #Recepcion, #Demanda, #Lineas, #Ventas, #Peso, #Mes, #TipoProducto, #Apellido, #Nombre, #N;
 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- Evidencia: conteo exacto por tabla.
SELECT N'PROVINCIA' Tabla,COUNT_BIG(*) Registros FROM dbo.PROVINCIA
UNION ALL SELECT N'CIUDAD',COUNT_BIG(*) FROM dbo.CIUDAD
UNION ALL SELECT N'SUCURSAL',COUNT_BIG(*) FROM dbo.SUCURSAL
UNION ALL SELECT N'EMPLEADO',COUNT_BIG(*) FROM dbo.EMPLEADO
UNION ALL SELECT N'CLIENTE',COUNT_BIG(*) FROM dbo.CLIENTE
UNION ALL SELECT N'CATEGORIA',COUNT_BIG(*) FROM dbo.CATEGORIA
UNION ALL SELECT N'MARCA',COUNT_BIG(*) FROM dbo.MARCA
UNION ALL SELECT N'PROVEEDOR',COUNT_BIG(*) FROM dbo.PROVEEDOR
UNION ALL SELECT N'PRODUCTO',COUNT_BIG(*) FROM dbo.PRODUCTO
UNION ALL SELECT N'INVENTARIO',COUNT_BIG(*) FROM dbo.INVENTARIO
UNION ALL SELECT N'METODO_PAGO',COUNT_BIG(*) FROM dbo.METODO_PAGO
UNION ALL SELECT N'VENTA',COUNT_BIG(*) FROM dbo.VENTA
UNION ALL SELECT N'DETALLE_VENTA',COUNT_BIG(*) FROM dbo.DETALLE_VENTA
UNION ALL SELECT N'COMPRA',COUNT_BIG(*) FROM dbo.COMPRA
UNION ALL SELECT N'DETALLE_COMPRA',COUNT_BIG(*) FROM dbo.DETALLE_COMPRA
UNION ALL SELECT N'HISTORIAL_INVENTARIO',COUNT_BIG(*) FROM dbo.HISTORIAL_INVENTARIO;
SELECT YEAR(fecha_venta) Anio,COUNT(*) VentasCompletadas,SUM(total) FacturacionConIVA FROM dbo.VENTA WHERE estado=N'Completada' GROUP BY YEAR(fecha_venta) ORDER BY Anio;
GO
