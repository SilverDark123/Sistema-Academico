-- ==============================================
-- SPRINT 2 - TABLAS ESENCIALES ACADEMIA
-- ==============================================

-- Tabla principal de usuarios para autenticación
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    tipo_usuario VARCHAR(20) NOT NULL CHECK (tipo_usuario IN ('estudiante', 'docente', 'administrador')),
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de estudiantes
CREATE TABLE estudiantes (
    id_usuario INTEGER PRIMARY KEY REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dni VARCHAR(8) UNIQUE,
    telefono VARCHAR(20),
    fecha_nacimiento DATE,
    direccion TEXT,
    nombre_padre VARCHAR(100),
    telefono_padre VARCHAR(20),
    email_padre VARCHAR(150),
    nivel_educativo VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de docentes
CREATE TABLE docentes (
    id_usuario INTEGER PRIMARY KEY REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dni VARCHAR(8) UNIQUE,
    telefono VARCHAR(20),
    especialidad VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de administradores
CREATE TABLE administradores (
    id_usuario INTEGER PRIMARY KEY REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dni VARCHAR(8) UNIQUE,
    telefono VARCHAR(20),
    rol VARCHAR(50) DEFAULT 'admin',
    permisos TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla para sesiones activas
CREATE TABLE sesiones (
    id_sesion SERIAL PRIMARY KEY,
    id_usuario INTEGER NOT NULL REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    token_sesion VARCHAR(255) UNIQUE NOT NULL,
    fecha_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_expiracion TIMESTAMP NOT NULL,
    activa BOOLEAN DEFAULT TRUE
);

-- Tabla de ciclos
CREATE TABLE ciclos (
    id_ciclo SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    fecha_inicio_matricula DATE NOT NULL,
    fecha_fin_matricula DATE NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Modalidades de la academia
CREATE TABLE modalidades (
    id_modalidad SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE
);

-- Tabla de cursos
CREATE TABLE cursos (
    id_curso SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    id_ciclo INT NOT NULL REFERENCES ciclos(id_ciclo) ON DELETE CASCADE,
    nivel_educativo VARCHAR(50),
    activo BOOLEAN DEFAULT TRUE
);

-- Temas por curso
CREATE TABLE temas (
    id_tema SERIAL PRIMARY KEY,
    id_curso INT NOT NULL REFERENCES cursos(id_curso) ON DELETE CASCADE,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    duracion_estimada_horas INTEGER,
    orden INTEGER,
    activo BOOLEAN DEFAULT TRUE
);

-- Grupos
CREATE TABLE grupos (
    id_grupo SERIAL PRIMARY KEY,
    codigo VARCHAR(10) NOT NULL,
    id_curso INT NOT NULL REFERENCES cursos(id_curso) ON DELETE CASCADE,
    id_docente INT REFERENCES docentes(id_usuario),
    capacidad_maxima INTEGER DEFAULT 20,
    activo BOOLEAN DEFAULT TRUE,
    UNIQUE(codigo, id_curso)
);

-- Tabla de horarios
CREATE TABLE horarios (
    id_horario SERIAL PRIMARY KEY,
    id_grupo INT NOT NULL REFERENCES grupos(id_grupo) ON DELETE CASCADE,
    dia_semana VARCHAR(15) NOT NULL CHECK (dia_semana IN 
        ('Lunes','Martes','Miércoles','Jueves','Viernes','Sábado','Domingo')),
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    aula VARCHAR(50)
);

-- Tabla de matrículas
CREATE TABLE matriculas (
    id_matricula SERIAL PRIMARY KEY,
    id_usuario INT NOT NULL REFERENCES estudiantes(id_usuario) ON DELETE CASCADE,
    id_ciclo INT NOT NULL REFERENCES ciclos(id_ciclo) ON DELETE CASCADE,
    id_modalidad INT NOT NULL REFERENCES modalidades(id_modalidad),
    fecha_matricula TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'activa',
    UNIQUE (id_usuario, id_ciclo)
);

-- Matrícula por grupos
CREATE TABLE matricula_grupos (
    id SERIAL PRIMARY KEY,
    id_matricula INT NOT NULL REFERENCES matriculas(id_matricula) ON DELETE CASCADE,
    id_grupo INT NOT NULL REFERENCES grupos(id_grupo) ON DELETE CASCADE,
    fecha_inscripcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(id_matricula, id_grupo)
);

-- Conceptos de pago
CREATE TABLE conceptos_pago (
    id_concepto SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    monto_base DECIMAL(8,2),
    activo BOOLEAN DEFAULT TRUE
);

-- Tabla de pagos
CREATE TABLE pagos (
    id_pago SERIAL PRIMARY KEY,
    id_matricula INT NOT NULL REFERENCES matriculas(id_matricula) ON DELETE CASCADE,
    id_concepto INT NOT NULL REFERENCES conceptos_pago(id_concepto),
    mes_pagado INTEGER,
    año_pagado INTEGER,
    monto DECIMAL(8,2) NOT NULL,
    fecha_pago TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    metodo_pago VARCHAR(50),
    observaciones TEXT,
    estado VARCHAR(20) DEFAULT 'confirmado'
);

-- Control de asistencia de docentes
CREATE TABLE asistencia_docentes (
    id_asistencia SERIAL PRIMARY KEY,
    id_docente INT NOT NULL REFERENCES docentes(id_usuario),
    id_grupo INT NOT NULL REFERENCES grupos(id_grupo),
    fecha DATE NOT NULL,
    hora_entrada TIME,
    hora_salida TIME,
    id_tema_trabajado INT REFERENCES temas(id_tema),
    observaciones TEXT,
    tipo_registro VARCHAR(20) DEFAULT 'manual',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Control de asistencia de estudiantes
CREATE TABLE asistencia_estudiantes (
    id_asistencia SERIAL PRIMARY KEY,
    id_usuario INT NOT NULL REFERENCES estudiantes(id_usuario),
    id_grupo INT NOT NULL REFERENCES grupos(id_grupo),
    fecha DATE NOT NULL,
    presente BOOLEAN DEFAULT TRUE,
    hora_entrada TIME,
    hora_salida TIME,
    observaciones TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(id_usuario, id_grupo, fecha)
);

-- Tipos de incidencia
CREATE TABLE tipos_incidencia (
    id_tipo SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    descripcion TEXT,
    nivel_gravedad INTEGER DEFAULT 1
);

-- Gestión de incidencias
CREATE TABLE incidencias (
    id_incidencia SERIAL PRIMARY KEY,
    id_usuario INT NOT NULL REFERENCES estudiantes(id_usuario),
    id_tipo INT NOT NULL REFERENCES tipos_incidencia(id_tipo),
    id_grupo INT REFERENCES grupos(id_grupo),
    fecha_incidencia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    descripcion TEXT,
    accion_tomada TEXT,
    notificado_padre BOOLEAN DEFAULT FALSE,
    fecha_notificacion TIMESTAMP,
    created_by INT REFERENCES administradores(id_usuario)
);

-- Sistema de notificaciones
CREATE TABLE notificaciones (
    id_notificacion SERIAL PRIMARY KEY,
    id_usuario INT REFERENCES estudiantes(id_usuario),
    tipo VARCHAR(50) NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    mensaje TEXT NOT NULL,
    destinatario VARCHAR(20) NOT NULL,
    telefono_destinatario VARCHAR(20),
    email_destinatario VARCHAR(150),
    enviado BOOLEAN DEFAULT FALSE,
    fecha_envio TIMESTAMP,
    metodo_envio VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Progreso académico
CREATE TABLE progreso_temas (
    id_progreso SERIAL PRIMARY KEY,
    id_grupo INT NOT NULL REFERENCES grupos(id_grupo),
    id_tema INT NOT NULL REFERENCES temas(id_tema),
    fecha_planificada DATE,
    fecha_ejecutada DATE,
    completado BOOLEAN DEFAULT FALSE,
    observaciones TEXT,
    UNIQUE(id_grupo, id_tema)
);