# `/04_validacion` — Reconciliación de Datos y Validación de Indicadores

Esta carpeta contiene las consultas SQL de auditoría que demuestran la integridad y exactitud de los datos cargados entre la base transaccional (`oltp`), los archivos planos (`staging`) y el almacén dimensional (`dwh`), así como los resultados verificados de los ocho indicadores de gestión.

## Contenido de la Carpeta
* `01_reconciliacion_oltp_dwh.sql`: Batería de consultas comparativas lado a lado (`oltp` vs. `staging` vs. `dwh`) que verifican:
  * Conteo de registros por proceso (diagnósticos, medicinas prescritas, efectos secundarios, intervenciones, facturas, registros epidemiológicos e historias clínicas) descontando únicamente los registros documentados en `staging.etl_rechazos`.
  * Cuadratura de totales monetarios: suma de costos de diagnósticos, costos de tratamientos, gastos de equipos y honorarios de intervenciones, montos facturados, montos pagados y saldos pendientes.
  * Integridad referencial: verificación de cero claves foráneas huérfanas y uso correcto de miembros especiales (`-1` y `-2`).
* `02_indicadores_gestion.sql`: Las **8 consultas SQL analíticas** definidas en la Fase I ejecutadas sobre `dwh`:
  1. Complejidad diagnóstica por ingreso (`hecho_diagnostico`).
  2. Tasa de efectos secundarios por laboratorio (`hecho_tratamiento` + `hecho_efecto_secundario`, *drill-across*).
  3. Carga quirúrgica de alto riesgo por médico (`hecho_intervencion` + `puente_equipo_medico`).
  4. Relación ingresos-egresos por especialidad (`hecho_facturacion` + `hecho_intervencion`, *drill-across*).
  5. Antigüedad de la cartera por cobrar (`hecho_facturacion`).
  6. Captación hospitalaria de enfermedades vigiladas (`hecho_epidemiologia` + `hecho_diagnostico`).
  7. Cobertura efectiva de la aseguradora primaria (`hecho_intervencion` + `puente_grupo_poliza`).
  8. Control de la presión arterial en hipertensos (`hecho_historia_clinica`).
* `/resultados/`: Archivos CSV / capturas con la salida tabulada de cada consulta de reconciliación y de cada indicador.

## Cómo Ejecutarlo
1. Ejecutar ambos scripts contra `sanasalud_bi` una vez finalizadas las cargas inicial e incremental:
   ```bash
   psql -U postgres -d sanasalud_bi -f 01_reconciliacion_oltp_dwh.sql > resultados/salida_reconciliacion.txt
   psql -U postgres -d sanasalud_bi -f 02_indicadores_gestion.sql > resultados/salida_indicadores.txt