### 6. Carpeta `/05_dashboard/README.md`

```markdown
# `/05_dashboard` — Cuadro de Mando Integral (Dashboard)

Esta carpeta contiene el archivo fuente (o enlace de acceso) y las capturas de cada vista del Cuadro de Mando Integral del **Hospital SanaSalud**, conectado directamente al esquema `dwh` en PostgreSQL 16.

## Contenido de la Carpeta
* `SanaSalud_Cuadro_Mando_Integral.[pbix / twbx / ...]` (o archivo `enlace_dashboard.txt` con credenciales de acceso si es web).
* `/capturas/`: Capturas de pantalla en alta resolución de cada pestaña/vista del tablero, mostrando filtros activos y valores reconciliados con `/04_validacion`.

## Estructura de Vistas e Indicadores Cubiertos
El tablero implementa **8 tipos distintos de visualización**, filtros globales/locales, búsqueda interactiva y navegación consistente:

1. **Vista 0 — Resumen Ejecutivo (KPIs Globales):**
   * Tarjetas KPI con variación y semáforo: Total Facturado, Tasa de Cobro, Saldo Pendiente > 90 días, Relación Ingresos/Egresos, Promedio de Diagnósticos por Ingreso, Tasa de Efectos Adversos y % de Hipertensos Controlados.
2. **Vista 1 — Diagnósticos y Vigilancia Epidemiológica (Indicadores 1 y 6):**
   * *Gráfico de barras horizontales:* Diagnósticos por ingreso y costo promedio por especialidad (Indicador 1).
   * *Mapa coroplético de Venezuela + Tabla ordenada por gravedad:* Situación epidemiológica por estado (`ALARMA`, `CONTROLADO`, `ÉXITO`) y porcentaje de captación hospitalaria (Indicador 6).
3. **Vista 2 — Tratamientos y Farmacovigilancia (Indicador 2):**
   * *Gráfico combinado (barras + marcadores):* Tasa de efectos secundarios por cada 100 prescripciones y conteo de eventos graves por laboratorio proveedor.
4. **Vista 3 — Intervenciones Quirúrgicas y Cobertura de Pólizas (Indicadores 3 y 7):**
   * *Gráfico de barras horizontales apiladas:* Horas de quirófano en intervenciones de alto riesgo por médico según rol (`RESPONSABLE`, `AYUDANTE`, `ANESTESIÓLOGO`) + tabla de honorarios ponderados (Indicador 3).
   * *Gráfico de barras agrupadas:* Porcentaje de cobertura efectiva por aseguradora (`PRINCIPAL` vs. `SECUNDARIA`) y monto expuesto sin cobertura (Indicador 7).
5. **Vista 4 — Gestión Financiera y Cobranza (Indicadores 4 y 5):**
   * *Gráfico de líneas mensuales + matriz con semáforo:* Evolución de ingresos cobrados vs. egresos quirúrgicos y ratio de rentabilidad por especialidad (Indicador 4).
   * *Gráfico de barras apiladas + tabla de detalle:* Antigüedad de cartera por cobrar por tramos (`0-30`, `31-60`, `61-90`, `>90 días`) y tipo de cliente (`PERSONA` vs. `ASEGURADORA`) (Indicador 5).
6. **Vista 5 — Salud Preventiva e Historias Clínicas (Indicador 8):**
   * *Gráfico de barras al 100%:* Proporción de pacientes hipertensos con presión arterial controlada (`<140/90 mmHg`) frente a no controlada, segmentado por grupo etario y hábito de fumar.

## Cómo Visualizar y Actualizar
1. Verificar que PostgreSQL 16 esté activo y que el esquema `dwh` esté poblado.
2. Abrir el archivo del dashboard en la herramienta analítica correspondiente.
3. Configurar la cadena de conexión a `localhost:5432` (base de datos `sanasalud_bi`, esquema `dwh`) y puls