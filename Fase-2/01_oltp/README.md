### 2. Carpeta `/01_oltp/README.md`

````markdown
# `/01_oltp` — Base de Datos Transaccional (Fuente OLTP)

Esta carpeta contiene la implementación física del modelo relacional corregido y extendido del Hospital SanaSalud en PostgreSQL 16, junto con los scripts de generación de datos de prueba consistentes con los archivos externos.

## Contenido de la Carpeta

- `01_ddl_oltp.sql`: Script DDL que crea el esquema `oltp` con sus **33 tablas** (las 23 tablas originales corregidas por `M-01` más las 10 tablas nuevas/modificadas de `M-02` a `M-11`), restricciones `PK`, `FK`, `UNIQUE`, `CHECK` e índices.
- `02_seed_oltp_inicial.sql`: Script de población inicial de datos sintéticos coherentes con las 26 cédulas reales presentes en `HISTORIAS_MEDICAS.csv` y `POLIZAS_DE_SEGUROS.csv`.
- `03_seed_oltp_incremental.sql`: Script con un segundo lote de transacciones (nuevos ingresos, diagnósticos, prescripciones, intervenciones, actualización de estado de facturas de `ENVIADA` a `PAGADA` y cambios de área/póliza) para demostrar la carga incremental del ETL.
- `/capturas/`: Evidencias visuales de la creación exitosa de las 33 tablas en PostgreSQL (pgAdmin / `psql`) y conteo de filas por tabla.

## Volúmenes Mínimos Garantizados

Los scripts de población superan los umbrales mínimos exigidos en el enunciado:

- **Pacientes (`PAC`):** $\ge$ 35 pacientes (incluyendo las 26 cédulas de historias y pólizas).
- **Personal clínico y estructura:** $\ge$ 12 médicos (`MEDICO` y `TRABAJA`), 1 área por especialidad con piso único (`AREA`), $\ge$ 12 miembros de personal sanitario (`PERSONAL_SANITARIO`).
- **Horizonte temporal:** Al menos 12 meses continuos de actividad clínica y facturación.
- **Servicios clínicos:** $\ge$ 120 diagnósticos (`REALIZA`), $\ge$ 110 prescripciones (`PRESCRIBE` + `PRESCRIBE_MEDICINA`) con reportes de efectos secundarios (`REPORTA_EFECTO`), y $\ge$ 60 intervenciones quirúrgicas (`PRACTICA` + `EQUIPO_MEDICO` + `EQUIPO_SANITARIO`).
- **Hospitalización:** $\ge$ 45 ocupaciones de cama (`OCUPA`) vinculadas a `INGRESO`.
- **Facturación:** $\ge$ 220 facturas (`FACTURA` + `DETALLE_FACTURA`) distribuidas entre clientes `PERSONA` y `ASEGURADORA`, en estados `EMITIDA`, `ENVIADA` y `PAGADA`.

## Cómo Implementarlo y Ejecutarlo

1. Conectarse a PostgreSQL 16 en la base de datos del proyecto (`sanasalud_bi`).
2. Ejecutar primero el DDL:
   ```bash
   psql -U postgres -d sanasalud_bi -f 01_ddl_oltp.sql
   ```
````
