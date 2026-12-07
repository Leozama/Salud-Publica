# `/06_docs` — Documentación Técnica, Fichas de Indicadores y Fuentes Externas

Esta carpeta reúne la documentación formal de la Fase II, las fichas técnicas actualizadas de los ocho indicadores de gestión y los archivos fuente externos utilizados por el ETL.

## Contenido de la Carpeta
* `Informe_Tecnico_BI_Salud_Fase2.pdf`: Documento técnico completo de la Fase II que detalla:
  * Resumen ejecutivo y arquitectura de la solución (`oltp` -> `staging` -> `dwh` -> `dashboard`).
  * Implementación de las fuentes de datos y reglas de generación de datos de prueba.
  * Implementación física del modelo dimensional (constelación de hechos, SCD Tipo 1/2/3/4, tablas puente y miembros especiales).
  * Diseño de los procesos ETL en Pentaho PDI, reporte de calidad de datos y demostración de carga inicial e incremental.
  * Resultados de las consultas de reconciliación y análisis de los hallazgos obtenidos en los 8 indicadores.
  * Declaración explícita del uso de herramientas de Inteligencia Artificial (herramientas empleadas, alcance y validación realizada por el equipo).
* `Fichas_Indicadores_Gestion.pdf`: Fichas técnicas detalladas de los 8 indicadores (fórmula, grano, dimensiones, consulta SQL validada, tipo de visualización e interpretación gerencial).
* `/fuentes_externas/`: Copia de los tres archivos planos suministrados para la carga ETL (`EPIDEMIOLOGIA.txt`, `HISTORIAS_MEDICAS.csv` y `POLIZAS_DE_SEGUROS.csv`).

## Notas de Referencia
* Para el detalle de las modificaciones realizadas al esquema transaccional (`M-01` a `M-11`) y los supuestos de negocio (`S-01` a `S-09`), consultar también el informe de Fase I y los comentarios de los scripts en `/01_oltp` y `/02_dwh`.