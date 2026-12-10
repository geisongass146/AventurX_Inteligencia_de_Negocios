USE master;
GO
IF DB_ID(N'AventurX') IS NULL
BEGIN
    CREATE DATABASE AventurX;
END;
GO
USE AventurX;
GO
SELECT DB_NAME() AS BaseDeDatosActual;
GO
