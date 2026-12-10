# AventurX — Fase 1

Proyecto de Inteligencia de Negocios. Fuente OLTP de ventas e inventario de una comercializadora de equipamiento deportivo. Datos sintéticos; no son operaciones reales.

## Reproducción
Requiere SQL Server 2022 y SSMS. En una base nueva, ejecutar en orden los cuatro scripts de `sql/`. No volver a ejecutar la creación de tablas ni la carga sobre una base ya poblada. La carga se protege frente a datos existentes.

Resultado observado: 16 tablas de negocio, 288.554 registros, 15 pruebas con cero incidencias. El soporte de diagramas de SSMS puede agregar sysdiagrams; en ese caso, excluir ese objeto de soporte al comprobar el conteo de tablas de negocio.

## Contenido
- `documentacion/`: informe técnico con MER, diccionario, resultados y uso de IA.
- `evidencias/`: capturas reales de ejecución y diagrama.
- `sql/`: scripts de creación, generación y validación.

Este repositorio cubre exclusivamente la Fase 1. No incluye PBIX, modelo dimensional ni ETL de fases posteriores.
