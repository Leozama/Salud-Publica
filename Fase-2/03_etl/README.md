### 4. Carpeta `/03_etl/README.md`

```markdown
# `/03_etl` — Procesos de Extracción, Transformación y Carga (Pentaho PDI)

Esta carpeta contiene los flujos ETL desarrollados en **Pentaho Data Integration (Spoon)** para extraer datos desde `oltp` y los tres archivos externos, limpiarlos en `staging`, gestionar dimensiones lentamente cambiantes (SCD) y poblar las tablas puente y de hechos en `dwh`.

## Contenido de la Carpeta
* `/jobs/`:
  * `jb_maestro_etl.kjb`: Orquestador principal parametrizado (`P_TIPO_CARGA` = `INICIAL` | `INCREMENTAL`, `P_RUTA_ARCHIVOS`). Controla la secuencia completa y registra métricas en `staging.etl_bitacora`.
  * `jb_carga_dimensiones.kjb`: Sub-job que ejecuta en orden topológico la carga de dimensiones independientes, SCD Tipo 2, minidimensión y tablas puente.
* `/transformaciones/`:
  * `tr_01_extraccion_oltp.ktr`: Extrae tablas desde `oltp` hacia `staging.stg_oltp_*` aplicando filtro incremental según `staging.etl_control_carga`.
  * `tr_02_extraccion_archivos.ktr`: Lee `EPIDEMIOLOGIA.txt` (delimitado por espacios/tabulaciones), `HISTORIAS_MEDICAS.csv` y `POLIZAS_DE_SEGUROS.csv` (filtrando filas vacías finales) hacia `staging.stg_ext_*`.
  * `tr_03_limpieza_y_calidad.ktr`: Estandariza mayúsculas y espacios, normaliza estados (`Vargas -> La Guaira`, `sucre -> Sucre`) y enfermedades (`FIEMBRE_AMARILLA -> FIEBRE AMARILLA`, `Chingunkunya -> CHIKUNGUNYA`) mediante tablas de equivalencia, limpia separadores de miles (`.` en habitantes y coberturas), divide `TENSION` (`100/60`) en sistólica/diastólica, convierte valores fuera de dominio (`NI`) a `DESCONOCIDO` y registra anomalías y filas inválidas en `staging.etl_reporte_calidad` y `staging.etl_rechazos`.
  * `tr_04_dim_scd1_scd3.ktr`: Carga dimensiones SCD Tipo 1 (`dim_personal_sanitario`, `dim_diagnostico`, `dim_tratamiento`, `dim_efecto_secundario`, `dim_intervencion`, `dim_cliente`, `dim_enfermedad`), SCD Tipo 3 (`dim_estado`) y minidimensión Tipo 4 (`dim_perfil_clinico`).
  * `tr_05_dim_scd2_puentes.ktr`: Gestiona dimensiones SCD Tipo 2 (`dim_paciente` incluyendo miembros inferidos `es_inferido = 'SÍ'`, `dim_medico`, `dim_area`, `dim_medicina`, `dim_poliza`) y genera las combinaciones de grupos y factores de ponderación en las 4 tablas puente.
  * `tr_06_hechos_transaccionales.ktr`: Resuelve claves sustitutas (con respaldo a `-1`) y carga `hecho_diagnostico`, `hecho_tratamiento` (repartiendo costo en partes iguales entre medicinas), `hecho_efecto_secundario`, `hecho_intervencion`, `hecho_epidemiologia` y `hecho_historia_clinica`.
  * `tr_07_hecho_facturacion_acum.ktr`: Carga e implementa actualización acumulativa (`Insert / Update`) sobre `hecho_facturacion`, actualizando `sk_fecha_envio`, `sk_fecha_pago` (de `-2 Pendiente` a la fecha efectiva), `monto_pagado_bs`, `saldo_pendiente_bs` y tiempos entre hitos.
* `/evidencias/`: Exportación de `staging.etl_bitacora`, `staging.etl_reporte_calidad`, `staging.etl_rechazos` y capturas de ejecución en Spoon (carga inicial e incremental).

## Cómo Ejecutarlo
1. Abrir **Pentaho Spoon** y configurar la conexión JNDI/JDBC `SANASALUD_PG` apuntando a la base `sanasalud_bi` en PostgreSQL 16 (o definir las variables `${DB_HOST}`, `${DB_PORT}`, `${DB_NAME}`, `${DB_USER}`, `${DB_PASS}` en `kettle.properties`).
2. **Carga Inicial:** Abrir `jobs/jb_maestro_etl.kjb`, presionar **Run (F9)**, verificar que `P_TIPO_CARGA` esté en `INICIAL` y que `P_RUTA_ARCHIVOS` apunte a `/06_docs/fuentes_externas/`.
3. **Carga Incremental:** Tras ejecutar `03_seed_oltp_incremental.sql` en `/01_oltp`, volver a ejecutar `jb_maestro_etl.kjb` cambiando `P_TIPO_CARGA` a `INCREMENTAL`.
4. Exportar los resultados de las tablas de bitácora y calidad hacia `/03_etl/evidencias/`.