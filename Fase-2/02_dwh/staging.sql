-- ============================================================================
-- PROYECTO BI SALUD PÚBLICA - HOSPITAL SANASALUD (FASE II)
-- Archivo: /02_dwh/01_ddl_staging.sql
-- Motor: PostgreSQL 16 | Herramienta ETL: Pentaho Data Integration (PDI)
-- Descripción: Esquema staging para aterrizaje crudo (OLTP + 3 archivos),
--              tablas de equivalencias, control incremental, bitácora y calidad.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;
SET search_path TO staging;

-- Limpieza previa
DROP TABLE IF EXISTS etl_reporte_calidad CASCADE;
DROP TABLE IF EXISTS etl_rechazos CASCADE;
DROP TABLE IF EXISTS etl_bitacora CASCADE;
DROP TABLE IF EXISTS etl_control_carga CASCADE;
DROP TABLE IF EXISTS stg_eq_aseguradora CASCADE;
DROP TABLE IF EXISTS stg_eq_enfermedad CASCADE;
DROP TABLE IF EXISTS stg_eq_estado CASCADE;
DROP TABLE IF EXISTS stg_ext_polizas CASCADE;
DROP TABLE IF EXISTS stg_ext_historias_medicas CASCADE;
DROP TABLE IF EXISTS stg_ext_epidemiologia CASCADE;
DROP TABLE IF EXISTS stg_oltp_detalle_factura CASCADE;
DROP TABLE IF EXISTS stg_oltp_factura CASCADE;
DROP TABLE IF EXISTS stg_oltp_equipo_sanitario CASCADE;
DROP TABLE IF EXISTS stg_oltp_equipo_medico CASCADE;
DROP TABLE IF EXISTS stg_oltp_practica CASCADE;
DROP TABLE IF EXISTS stg_oltp_poliza CASCADE;
DROP TABLE IF EXISTS stg_oltp_aseguradora CASCADE;
DROP TABLE IF EXISTS stg_oltp_reporta_efecto CASCADE;
DROP TABLE IF EXISTS stg_oltp_efecto_secundario CASCADE;
DROP TABLE IF EXISTS stg_oltp_prescribe_medicina CASCADE;
DROP TABLE IF EXISTS stg_oltp_prescribe CASCADE;
DROP TABLE IF EXISTS stg_oltp_realiza CASCADE;
DROP TABLE IF EXISTS stg_oltp_ingreso CASCADE;
DROP TABLE IF EXISTS stg_oltp_pac CASCADE;
DROP TABLE IF EXISTS stg_oltp_intervencion CASCADE;
DROP TABLE IF EXISTS stg_oltp_aplica CASCADE;
DROP TABLE IF EXISTS stg_oltp_tratamiento CASCADE;
DROP TABLE IF EXISTS stg_oltp_diagn CASCADE;
DROP TABLE IF EXISTS stg_oltp_medicina CASCADE;
DROP TABLE IF EXISTS stg_oltp_personal_sanitario CASCADE;
DROP TABLE IF EXISTS stg_oltp_trabaja CASCADE;
DROP TABLE IF EXISTS stg_oltp_area CASCADE;
DROP TABLE IF EXISTS stg_oltp_tiene CASCADE;
DROP TABLE IF EXISTS stg_oltp_medico CASCADE;
DROP TABLE IF EXISTS stg_oltp_especialidad CASCADE;
DROP TABLE IF EXISTS stg_oltp_provee CASCADE;
DROP TABLE IF EXISTS stg_oltp_tipo_provee CASCADE;
DROP TABLE IF EXISTS stg_oltp_estado_civil CASCADE;
DROP TABLE IF EXISTS stg_oltp_sx CASCADE;
DROP TABLE IF EXISTS stg_oltp_ciudad CASCADE;
DROP TABLE IF EXISTS stg_oltp_estado CASCADE;

-- ============================================================================
-- 1. AUDITORÍA, BITÁCORA, CALIDAD Y CONTROL DE CARGA INCREMENTAL (PDI)
-- ============================================================================

CREATE TABLE etl_control_carga (
    proceso_nombre VARCHAR(100) PRIMARY KEY,
    tipo_ultima_carga VARCHAR(20) NOT NULL DEFAULT 'INICIAL', -- 'INICIAL' | 'INCREMENTAL'
    ultima_fecha_corte DATE,
    ultimo_id_procesado NUMERIC,
    fecha_actualizacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE etl_bitacora (
    id_ejecucion SERIAL PRIMARY KEY,
    lote_ejecucion VARCHAR(50) NOT NULL,
    tipo_carga VARCHAR(20) NOT NULL, -- 'INICIAL' | 'INCREMENTAL'
    transformacion_pdi VARCHAR(120) NOT NULL,
    fuente_datos VARCHAR(100) NOT NULL,
    tabla_destino VARCHAR(100) NOT NULL,
    fecha_inicio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_fin TIMESTAMP,
    registros_leidos INTEGER NOT NULL DEFAULT 0,
    registros_cargados INTEGER NOT NULL DEFAULT 0,
    registros_actualizados INTEGER NOT NULL DEFAULT 0,
    registros_rechazados INTEGER NOT NULL DEFAULT 0,
    estado VARCHAR(20) NOT NULL DEFAULT 'EN_PROCESO', -- 'EN_PROCESO' | 'EXITOSO' | 'ERROR'
    mensaje_error TEXT
);

CREATE TABLE etl_rechazos (
    id_rechazo SERIAL PRIMARY KEY,
    lote_ejecucion VARCHAR(50) NOT NULL,
    fuente_datos VARCHAR(100) NOT NULL,
    tabla_staging VARCHAR(100) NOT NULL,
    numero_fila INTEGER,
    clave_natural VARCHAR(150),
    regla_violada VARCHAR(100) NOT NULL,
    motivo_rechazo TEXT NOT NULL,
    registro_crudo TEXT,
    fecha_rechazo TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE etl_reporte_calidad (
    id_hallazgo SERIAL PRIMARY KEY,
    lote_ejecucion VARCHAR(50) NOT NULL,
    fuente_datos VARCHAR(100) NOT NULL,
    campo_afectado VARCHAR(100) NOT NULL,
    tipo_anomalia VARCHAR(100) NOT NULL,
    accion_aplicada VARCHAR(150) NOT NULL,
    cantidad_casos INTEGER NOT NULL DEFAULT 0,
    detalle_muestra TEXT,
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 2. TABLAS DE EQUIVALENCIAS Y NORMALIZACIÓN (SECCIÓN 2.2 Y 2.3)
-- ============================================================================

CREATE TABLE stg_eq_estado (
    valor_crudo VARCHAR(100) PRIMARY KEY,
    id_estado NUMERIC NOT NULL,
    estado_normalizado VARCHAR(100) NOT NULL,
    estado_anterior VARCHAR(100),
    region VARCHAR(100) NOT NULL
);

INSERT INTO stg_eq_estado (valor_crudo, id_estado, estado_normalizado, estado_anterior, region) VALUES
    ('AMAZONAS', 1, 'Amazonas', NULL, 'Guayana'),
    ('ANZOATEGUI', 2, 'Anzoátegui', NULL, 'Nor-Oriental'),
    ('ANZOÁTEGUI', 2, 'Anzoátegui', NULL, 'Nor-Oriental'),
    ('APURE', 3, 'Apure', NULL, 'Los Llanos'),
    ('ARAGUA', 4, 'Aragua', NULL, 'Central'),
    ('BARINAS', 5, 'Barinas', NULL, 'Los Llanos'),
    ('BOLIVAR', 6, 'Bolívar', NULL, 'Guayana'),
    ('BOLÍVAR', 6, 'Bolívar', NULL, 'Guayana'),
    ('CARABOBO', 7, 'Carabobo', NULL, 'Central'),
    ('COJEDES', 8, 'Cojedes', NULL, 'Central'),
    ('DELTA AMACURO', 9, 'Delta Amacuro', NULL, 'Guayana'),
    ('DISTRITO CAPITAL', 10, 'Distrito Capital', NULL, 'Capital'),
    ('FALCON', 11, 'Falcón', NULL, 'Centro-Occidental'),
    ('FALCÓN', 11, 'Falcón', NULL, 'Centro-Occidental'),
    ('GUARICO', 12, 'Guárico', NULL, 'Los Llanos'),
    ('GUÁRICO', 12, 'Guárico', NULL, 'Los Llanos'),
    ('LARA', 13, 'Lara', NULL, 'Centro-Occidental'),
    ('MERIDA', 14, 'Mérida', NULL, 'Los Andes'),
    ('MÉRIDA', 14, 'Mérida', NULL, 'Los Andes'),
    ('MIRANDA', 15, 'Miranda', NULL, 'Capital'),
    ('MONAGAS', 16, 'Monagas', NULL, 'Nor-Oriental'),
    ('NUEVA ESPARTA', 17, 'Nueva Esparta', NULL, 'Insular'),
    ('PORTUGUESA', 18, 'Portuguesa', NULL, 'Centro-Occidental'),
    ('SUCRE', 19, 'Sucre', NULL, 'Nor-Oriental'),
    ('TACHIRA', 20, 'Táchira', NULL, 'Los Andes'),
    ('TÁCHIRA', 20, 'Táchira', NULL, 'Los Andes'),
    ('TRUJILLO', 21, 'Trujillo', NULL, 'Los Andes'),
    ('VARGAS', 22, 'La Guaira', 'Vargas', 'Capital'),
    ('LA GUAIRA', 22, 'La Guaira', 'Vargas', 'Capital'),
    ('YARACUY', 23, 'Yaracuy', NULL, 'Centro-Occidental'),
    ('ZULIA', 24, 'Zulia', NULL, 'Zuliana');

CREATE TABLE stg_eq_enfermedad (
    valor_crudo VARCHAR(100) PRIMARY KEY,
    enfermedad_normalizada VARCHAR(100) NOT NULL,
    tipo_transmision VARCHAR(100) NOT NULL,
    es_notificable VARCHAR(15) NOT NULL
);

INSERT INTO stg_eq_enfermedad (valor_crudo, enfermedad_normalizada, tipo_transmision, es_notificable) VALUES
    ('EBOLA', 'ÉBOLA', 'Contacto directo', 'SÍ'),
    ('ÉBOLA', 'ÉBOLA', 'Contacto directo', 'SÍ'),
    ('FIEMBRE_AMARILLA', 'FIEBRE AMARILLA', 'Vectorial (mosquito)', 'SÍ'),
    ('FIEBRE_AMARILLA', 'FIEBRE AMARILLA', 'Vectorial (mosquito)', 'SÍ'),
    ('FIEBRE AMARILLA', 'FIEBRE AMARILLA', 'Vectorial (mosquito)', 'SÍ'),
    ('CHINGUNKUNYA', 'CHIKUNGUNYA', 'Vectorial (mosquito)', 'SÍ'),
    ('CHIKUNGUNYA', 'CHIKUNGUNYA', 'Vectorial (mosquito)', 'SÍ'),
    ('ASMA', 'ASMA', 'No transmisible (crónica)', 'NO');

CREATE TABLE stg_eq_aseguradora (
    valor_crudo VARCHAR(100) PRIMARY KEY,
    aseguradora_normalizada VARCHAR(100) NOT NULL,
    rif VARCHAR(20)
);

-- ============================================================================
-- 3. TABLAS DE STAGING PARA LOS 3 ARCHIVOS EXTERNOS (TEXTO CRUDO PARA PDI)
-- ============================================================================

CREATE TABLE stg_ext_epidemiologia (
    id_stg SERIAL PRIMARY KEY,
    fila_origen INTEGER,
    estado_raw VARCHAR(100),
    cant_hab_raw VARCHAR(50),
    enfermedad_raw VARCHAR(100),
    cant_casos_raw VARCHAR(50),
    sit_actual_raw VARCHAR(50),
    fecha_corte_raw VARCHAR(30),
    archivo_origen VARCHAR(200),
    fecha_extraccion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_ext_historias_medicas (
    id_stg SERIAL PRIMARY KEY,
    fila_origen INTEGER,
    nro_historia_raw VARCHAR(50),
    cedula_raw VARCHAR(50),
    peso_actual_raw VARCHAR(50),
    peso_ideal_raw VARCHAR(50),
    tension_raw VARCHAR(50),
    fumador_raw VARCHAR(30),
    prob_respiratorio_raw VARCHAR(30),
    hipertenso_raw VARCHAR(30),
    artritis_raw VARCHAR(30),
    osteoporosis_raw VARCHAR(30),
    diabetes_raw VARCHAR(30),
    fecha_registro_raw VARCHAR(30),
    archivo_origen VARCHAR(200),
    fecha_extraccion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_ext_polizas (
    id_stg SERIAL PRIMARY KEY,
    fila_origen INTEGER,
    cedula_raw VARCHAR(50),
    empresa_raw VARCHAR(100),
    tipo_poliza_raw VARCHAR(30),
    titular_raw VARCHAR(30),
    hospitalizacion_raw VARCHAR(30),
    cirugia_raw VARCHAR(30),
    maternidad_raw VARCHAR(30),
    radiografias_raw VARCHAR(30),
    examenes_raw VARCHAR(30),
    ambulancia_raw VARCHAR(30),
    cobertura_raw VARCHAR(50),
    aprobada_raw VARCHAR(30),
    fecha_inicio_vigencia_raw VARCHAR(30),
    archivo_origen VARCHAR(200),
    fecha_extraccion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 4. TABLAS DE STAGING PARA EL OLTP (EXTRACCIÓN DESDE ESQUEMA oltp)
-- ============================================================================

CREATE TABLE stg_oltp_estado (
    id_estado NUMERIC,
    nombre VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_ciudad (
    id_ciudad NUMERIC,
    nombre VARCHAR(500),
    id_estado NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_sx (
    id_sx NUMERIC,
    descripcion VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_estado_civil (
    id_estado_civil NUMERIC,
    descripcion VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_tipo_provee (
    id_tipo NUMERIC,
    descripcion VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_provee (
    id_provee NUMERIC,
    nombre VARCHAR(500),
    rif VARCHAR(500),
    telefono VARCHAR(500),
    fax VARCHAR(500),
    id_tipo NUMERIC,
    id_ciudad NUMERIC,
    direccion VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_especialidad (
    id_especialidad NUMERIC,
    descripcion VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_medico (
    ci_medico NUMERIC,
    cod_colegio_medico NUMERIC,
    nombre VARCHAR(500),
    apellido VARCHAR(500),
    f_nacimiento DATE,
    f_contratacion DATE,
    id_sx NUMERIC,
    id_estado_civil NUMERIC,
    id_especialidad NUMERIC,
    id_ciudad NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_tiene (
    ci_medico NUMERIC,
    id_especialidad NUMERIC,
    anos_experiencia NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_area (
    id_area NUMERIC,
    nombre VARCHAR(500),
    id_especialidad NUMERIC,
    ci_medico_encargado NUMERIC,
    piso NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_trabaja (
    id_medico NUMERIC,
    id_area NUMERIC,
    f_inicio DATE,
    f_fin DATE,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_personal_sanitario (
    ci_personal NUMERIC,
    nombre VARCHAR(500),
    apellido VARCHAR(500),
    funcion VARCHAR(500),
    id_area NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_medicina (
    id_medicina NUMERIC,
    nombre VARCHAR(500),
    presentacion VARCHAR(500),
    posologia VARCHAR(500),
    efectos_secundarios VARCHAR(500),
    id_provee NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_diagn (
    id_diagn NUMERIC,
    tipo VARCHAR(500),
    nombre VARCHAR(500),
    descripcion VARCHAR(500),
    costo FLOAT,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_tratamiento (
    id_tratamiento NUMERIC,
    descripcion VARCHAR(500),
    costo FLOAT,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_aplica (
    id_medicina NUMERIC,
    id_tratamiento NUMERIC,
    cant_dias NUMERIC,
    f_inicio DATE,
    f_fin DATE,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_intervencion (
    id_intervencion NUMERIC,
    descripcion VARCHAR(500),
    tipo VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_pac (
    ci_pac NUMERIC,
    nombre VARCHAR(500),
    apellido VARCHAR(500),
    f_nacimiento DATE,
    tipo_sangre VARCHAR(500),
    nacionalidad VARCHAR(500),
    id_estado_civil NUMERIC,
    id_sx NUMERIC,
    id_ciudad NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_ingreso (
    numero_ingreso NUMERIC,
    ci_pac NUMERIC,
    f_ingreso DATE,
    f_egreso DATE,
    motivo VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_realiza (
    id_realiza NUMERIC,
    ci_medico NUMERIC,
    ci_pac NUMERIC,
    id_diagn NUMERIC,
    number_ingreso NUMERIC,
    f_elaboracion DATE,
    costo FLOAT,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_prescribe (
    id_prescripcion NUMERIC,
    ci_medico NUMERIC,
    ci_pac NUMERIC,
    id_tratamiento NUMERIC,
    number_ingreso NUMERIC,
    f_elaboracion DATE,
    costo FLOAT,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_prescribe_medicina (
    id_prescripcion NUMERIC,
    id_medicina NUMERIC,
    dosis_diarias NUMERIC,
    cant_dias NUMERIC,
    f_inicio DATE,
    f_fin DATE,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_efecto_secundario (
    id_efecto NUMERIC,
    nombre VARCHAR(500),
    sistema_afectado VARCHAR(500),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_reporta_efecto (
    id_reporte NUMERIC,
    id_prescripcion NUMERIC,
    id_medicina NUMERIC,
    id_efecto NUMERIC,
    ci_medico NUMERIC,
    f_deteccion DATE,
    gravedad VARCHAR(20),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_aseguradora (
    id_aseguradora NUMERIC,
    nombre VARCHAR(100),
    rif VARCHAR(20),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_poliza (
    id_poliza NUMERIC,
    ci_pac NUMERIC,
    id_aseguradora NUMERIC,
    tipo_poliza VARCHAR(10),
    es_titular BOOLEAN,
    cubre_hospitalizacion BOOLEAN,
    cubre_cirugia BOOLEAN,
    cubre_maternidad BOOLEAN,
    cubre_radiografias BOOLEAN,
    cubre_examenes BOOLEAN,
    cubre_ambulancia BOOLEAN,
    monto_cobertura NUMERIC(14, 2),
    aprobada BOOLEAN,
    f_inicio_vigencia DATE,
    f_fin_vigencia DATE,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_practica (
    id_practica NUMERIC,
    numero_ingreso NUMERIC,
    ci_pac NUMERIC,
    id_intervencion NUMERIC,
    f DATE,
    riesgo VARCHAR(10),
    duracion NUMERIC,
    gasto_equipos FLOAT,
    honorario_equipo FLOAT,
    costo FLOAT,
    monto_cubierto FLOAT,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_equipo_medico (
    id_practica NUMERIC,
    ci_medico NUMERIC,
    rol VARCHAR(20),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_equipo_sanitario (
    id_practica NUMERIC,
    ci_personal NUMERIC,
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_factura (
    numero_factura NUMERIC,
    numero_ingreso NUMERIC,
    tipo_cliente VARCHAR(12),
    ci_pac_cliente NUMERIC,
    id_poliza NUMERIC,
    tipo_servicio VARCHAR(12),
    id_realiza NUMERIC,
    id_prescripcion NUMERIC,
    id_practica NUMERIC,
    f_emision DATE,
    f_envio DATE,
    f_vencimiento DATE,
    f_pago DATE,
    estado VARCHAR(10),
    monto_total NUMERIC(14, 2),
    monto_pagado NUMERIC(14, 2),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_oltp_detalle_factura (
    numero_factura NUMERIC,
    num_linea NUMERIC,
    concepto VARCHAR(200),
    monto NUMERIC(14, 2),
    fecha_extraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);