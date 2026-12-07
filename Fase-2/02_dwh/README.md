### 3. Carpeta `/02_dwh/README.md`

````markdown
# `/02_dwh` — Área de Preparación (`staging`) y Almacén Dimensional (`dwh`)

Esta carpeta contiene los scripts DDL para desplegar tanto el área de preparación intermedia como el modelo dimensional en estrella/constelación de hechos en PostgreSQL 16, separados físicamente del esquema transaccional `oltp`.

## Contenido de la Carpeta

- `01_ddl_staging.sql`: Crea el esquema `staging` con:
  - Tablas de aterrizaje crudo para las tablas del OLTP (`stg_oltp_*`) y los 3 archivos externos (`stg_ext_epidemiologia`, `stg_ext_historias_medicas`, `stg_ext_polizas`) tipadas en `VARCHAR` para tolerar datos sucios en la lectura.
  - Tablas de equivalencias y normalización (`stg_eq_estado`, `stg_eq_enfermedad`, `stg_eq_aseguradora`).
  - Tablas de control incremental y auditoría de calidad (`etl_control_carga`, `etl_bitacora`, `etl_rechazos`, `etl_reporte_calidad`).
- `02_ddl_dwh.sql`: Crea el esquema `dwh` con la **constelación de hechos de 34 tablas y 60 claves foráneas**:
  - **23 Dimensiones:** Conformadas (`dim_fecha`, `dim_paciente`, `dim_perfil_clinico`, `dim_medico`, `dim_area`, `dim_tratamiento`, `dim_medicina`), de proceso (`dim_personal_sanitario`, `dim_diagnostico`, `dim_efecto_secundario`, `dim_gravedad`, `dim_intervencion`, `dim_nivel_riesgo`, `dim_poliza`, `dim_cliente`, `dim_tipo_servicio`, `dim_estado_factura`, `dim_estado`, `dim_enfermedad`, `dim_situacion_epidemiologica`) y de grupo (`dim_grupo_poliza`, `dim_grupo_diagnostico`, `dim_grupo_equipo`).
  - **4 Tablas Puente:** `puente_equipo_medico`, `puente_equipo_sanitario`, `puente_grupo_diagnostico` y `puente_grupo_poliza`.
  - **7 Tablas de Hechos:** `hecho_diagnostico`, `hecho_tratamiento`, `hecho_efecto_secundario`, `hecho_intervencion`, `hecho_facturacion` (snapshot acumulativo), `hecho_epidemiologia` (snapshot periódico) y `hecho_historia_clinica`.
  - **Población inicial:** Carga `dim_fecha` completa del `2010-01-01` al `2030-12-31` (7.670 días) más los miembros especiales `-1` (_Fecha desconocida_) y `-2` (_Pendiente_), inserta los miembros `-1` (_Desconocido_ / _SIN PÓLIZA_) en todas las dimensiones y pobla los catálogos fijos SCD Tipo 0.
- `/capturas/`: Diagrama entidad-relación generado desde PostgreSQL/pgAdmin mostrando las 34 tablas y 60 relaciones, y consulta de conteo de objetos.

## Cómo Implementarlo y Ejecutarlo

1. Ejecutar el script de `staging`:
   ```bash
   psql -U postgres -d sanasalud_bi -f 01_ddl_staging.sql
   ```
````
