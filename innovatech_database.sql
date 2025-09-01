-- =================================================================================
-- Script SQL para BD "innovatech_sirs" (XAMPP MySQL / MariaDB 10.4.32)
-- Basado en IEEE 830 (Requisitos Funcionales / No Funcionales)
-- - Normalizado hasta 3FN
-- - Collation: utf8mb4_spanish_ci (soporta tildes y ñ)
-- - Zona horaria: -05:00
-- - Sin warnings por PK
-- =================================================================================

/* ---------------- Ajustes de sesión ---------------- */
SET @OLD_SQL_MODE := @@SESSION.sql_mode;
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION';
SET NAMES utf8mb4 COLLATE utf8mb4_spanish_ci;
SET time_zone = '-05:00';

/* ---------------- Crear base de datos ---------------- */
CREATE DATABASE IF NOT EXISTS innovatech_sirs
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_spanish_ci;
USE innovatech_sirs;

/* ---------------- Catálogos ---------------- */
CREATE TABLE IF NOT EXISTS rol (
  id_rol SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(255) NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_rol),
  CONSTRAINT uq_rol_nombre UNIQUE (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE TABLE IF NOT EXISTS tipo_propiedad (
  id_tipo_propiedad TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(60) NOT NULL,
  descripcion VARCHAR(255) NULL,
  PRIMARY KEY (id_tipo_propiedad),
  CONSTRAINT uq_tipo_propiedad_nombre UNIQUE (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE TABLE IF NOT EXISTS estado_publicacion (
  id_estado TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(40) NOT NULL,
  descripcion VARCHAR(255) NULL,
  PRIMARY KEY (id_estado),
  CONSTRAINT uq_estado_publicacion_nombre UNIQUE (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Usuarios ---------------- */
CREATE TABLE IF NOT EXISTS usuario (
  id_usuario INT UNSIGNED NOT NULL AUTO_INCREMENT,
  username VARCHAR(50) NOT NULL,
  correo VARCHAR(150) NOT NULL,
  hash_clave VARBINARY(255) NOT NULL,
  nombre VARCHAR(80) NOT NULL,
  apellido VARCHAR(80) NOT NULL,
  telefono VARCHAR(30) NULL,
  fecha_nacimiento DATE NULL,
  estado ENUM('ACTIVO','INACTIVO','BLOQUEADO') NOT NULL DEFAULT 'ACTIVO',
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario),
  CONSTRAINT uq_usuario_username UNIQUE (username),
  CONSTRAINT uq_usuario_correo UNIQUE (correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_usuario_estado ON usuario (estado);
CREATE INDEX ix_usuario_nombre ON usuario (apellido, nombre);

CREATE TABLE IF NOT EXISTS usuario_rol (
  id_usuario INT UNSIGNED NOT NULL,
  id_rol SMALLINT UNSIGNED NOT NULL,
  asignado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario, id_rol),
  CONSTRAINT fk_ur_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_ur_rol FOREIGN KEY (id_rol) REFERENCES rol(id_rol)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Propiedades ---------------- */
CREATE TABLE IF NOT EXISTS propiedad (
  id_propiedad BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  titulo VARCHAR(200) NOT NULL,
  descripcion TEXT NULL,
  direccion VARCHAR(255) NOT NULL,
  ciudad VARCHAR(80) NOT NULL,
  departamento VARCHAR(80) NULL,
  codigo_postal VARCHAR(20) NULL,
  latitud DECIMAL(10,7) NULL,
  longitud DECIMAL(10,7) NULL,
  id_tipo_propiedad TINYINT UNSIGNED NULL,
  superficie_m2 DECIMAL(9,2) NULL,
  numero_habitaciones TINYINT UNSIGNED NULL,
  numero_banos TINYINT UNSIGNED NULL,
  precio DECIMAL(15,2) NULL,
  moneda CHAR(3) NOT NULL DEFAULT 'COP',
  publicado BOOLEAN NOT NULL DEFAULT FALSE,
  creado_por INT UNSIGNED NOT NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_propiedad),
  CONSTRAINT fk_propiedad_tipo FOREIGN KEY (id_tipo_propiedad) REFERENCES tipo_propiedad(id_tipo_propiedad)
    ON UPDATE RESTRICT ON DELETE SET NULL,
  CONSTRAINT fk_propiedad_creador FOREIGN KEY (creado_por) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_propiedad_ciudad ON propiedad(ciudad);
CREATE INDEX ix_propiedad_precio ON propiedad(precio);
CREATE INDEX ix_propiedad_creador ON propiedad(creado_por);

/* ---------------- Imágenes de propiedad ---------------- */
DROP TABLE IF EXISTS imagen_propiedad;

CREATE TABLE imagen_propiedad (
  id_imagen BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_propiedad BIGINT UNSIGNED NOT NULL,
  url VARCHAR(512) NOT NULL,
  descripcion VARCHAR(255) NULL,
  orden SMALLINT UNSIGNED NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_imagen),
  CONSTRAINT fk_img_propiedad_restrict FOREIGN KEY (id_propiedad)
    REFERENCES propiedad(id_propiedad)
    ON UPDATE RESTRICT
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Publicaciones ---------------- */
CREATE TABLE IF NOT EXISTS publicacion (
  id_publicacion BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_propiedad BIGINT UNSIGNED NOT NULL,
  id_estado TINYINT UNSIGNED NOT NULL,
  fecha_publicacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_inicio_publicacion DATE NULL,
  fecha_fin_publicacion DATE NULL,
  destacado BOOLEAN NOT NULL DEFAULT FALSE,
  visitas INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id_publicacion),
  CONSTRAINT fk_pub_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad(id_propiedad)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_pub_estado FOREIGN KEY (id_estado) REFERENCES estado_publicacion(id_estado)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Búsquedas guardadas ---------------- */
CREATE TABLE IF NOT EXISTS busqueda_guardada (
  id_busqueda BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario INT UNSIGNED NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  criterios JSON NOT NULL,
  publico BOOLEAN NOT NULL DEFAULT FALSE,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_busqueda),
  CONSTRAINT fk_busqueda_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Sesiones ---------------- */
CREATE TABLE IF NOT EXISTS sesion_login (
  id_sesion BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario INT UNSIGNED NOT NULL,
  origen_ip VARCHAR(45) NULL,
  user_agent VARCHAR(255) NULL,
  inicio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fin TIMESTAMP NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_sesion),
  CONSTRAINT fk_sesion_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Citas ---------------- */
CREATE TABLE IF NOT EXISTS cita (
  id_cita BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_propiedad BIGINT UNSIGNED NULL,
  id_organizador INT UNSIGNED NOT NULL,
  titulo VARCHAR(160) NOT NULL,
  descripcion TEXT NULL,
  fecha_inicio DATETIME NOT NULL,
  fecha_fin DATETIME NOT NULL,
  ubicacion VARCHAR(255) NULL,
  publico BOOLEAN NOT NULL DEFAULT FALSE,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_cita),
  CONSTRAINT fk_cita_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad(id_propiedad)
    ON UPDATE RESTRICT ON DELETE SET NULL,
  CONSTRAINT fk_cita_organizador FOREIGN KEY (id_organizador) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE TABLE IF NOT EXISTS cita_participante (
  id_cita BIGINT UNSIGNED NOT NULL,
  id_usuario INT UNSIGNED NOT NULL,
  rol_participacion VARCHAR(60) NULL,
  confirmado BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id_cita, id_usuario),
  CONSTRAINT fk_cp_cita FOREIGN KEY (id_cita) REFERENCES cita(id_cita)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_cp_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Chats ---------------- */
CREATE TABLE IF NOT EXISTS chat (
  id_chat BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tipo ENUM('SOPORTE','USUARIO_A_USUARIO','AGENTE_GRUPO') NOT NULL DEFAULT 'SOPORTE',
  asunto VARCHAR(160) NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  cerrado BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id_chat)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE TABLE IF NOT EXISTS chat_participante (
  id_chat BIGINT UNSIGNED NOT NULL,
  id_usuario INT UNSIGNED NOT NULL,
  last_read TIMESTAMP NULL,
  PRIMARY KEY (id_chat, id_usuario),
  CONSTRAINT fk_cp_chat FOREIGN KEY (id_chat) REFERENCES chat(id_chat)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_cp_user FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE TABLE IF NOT EXISTS mensaje_chat (
  id_mensaje BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_chat BIGINT UNSIGNED NOT NULL,
  id_usuario INT UNSIGNED NOT NULL,
  contenido TEXT NOT NULL,
  tipo_contenido ENUM('TEXTO','IMAGEN','ARCHIVO','VIDEO') NOT NULL DEFAULT 'TEXTO',
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  leido BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id_mensaje),
  CONSTRAINT fk_msg_chat FOREIGN KEY (id_chat) REFERENCES chat(id_chat)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_msg_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Testimonios ---------------- */
CREATE TABLE IF NOT EXISTS testimonio (
  id_testimonio BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario INT UNSIGNED NOT NULL,
  titulo VARCHAR(160) NULL,
  contenido TEXT NOT NULL,
  imagen_url VARCHAR(512) NULL,
  estado ENUM('PENDIENTE','APROBADO','RECHAZADO') NOT NULL DEFAULT 'PENDIENTE',
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_testimonio),
  CONSTRAINT fk_test_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Favoritos ---------------- */
CREATE TABLE IF NOT EXISTS favorito (
  id_usuario INT UNSIGNED NOT NULL,
  id_propiedad BIGINT UNSIGNED NOT NULL,
  marcado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario, id_propiedad),
  CONSTRAINT fk_fav_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_fav_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad(id_propiedad)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

/* ---------------- Semillas básicas ---------------- */
INSERT IGNORE INTO estado_publicacion (id_estado, nombre, descripcion) VALUES
  (1,'PUBLICADA','Visible públicamente'),
  (2,'PAUSADA','Publicación pausada'),
  (3,'ARCHIVADA','No visible');

INSERT IGNORE INTO tipo_propiedad (id_tipo_propiedad, nombre, descripcion) VALUES
  (1,'Apartamento','Unidad en edificio'),
  (2,'Casa','Casa independiente'),
  (3,'Finca','Propiedad rural');

INSERT IGNORE INTO rol (id_rol, nombre, descripcion) VALUES
  (1,'ADMIN','Administrador del sistema'),
  (2,'AGENTE','Agente inmobiliario'),
  (3,'CLIENTE','Cliente final');

/* ---------------- Restaurar SQL_MODE ---------------- */
SET SESSION sql_mode = @OLD_SQL_MODE;

/* ================= MER (resumen de relaciones) =================
1) usuario (1) -- (N) propiedad : propiedad.creado_por -> usuario.id_usuario
2) tipo_propiedad (1) -- (N) propiedad : propiedad.id_tipo_propiedad -> tipo_propiedad.id_tipo_propiedad
3) propiedad (1) -- (N) imagen_propiedad : imagen_propiedad.id_propiedad -> propiedad.id_propiedad
4) propiedad (1) -- (N) publicacion : publicacion.id_propiedad -> propiedad.id_propiedad
5) estado_publicacion (1) -- (N) publicacion : publicacion.id_estado -> estado_publicacion.id_estado
6) usuario (1) -- (N) busqueda_guardada : busqueda_guardada.id_usuario -> usuario.id_usuario
7) usuario (1) -- (N) sesion_login : sesion_login.id_usuario -> usuario.id_usuario
8) cita (1) -- (N) cita_participante -- (N) usuario
9) chat (1) -- (N) chat_participante -- (N) usuario
10) chat (1) -- (N) mensaje_chat : mensaje_chat.id_chat -> chat.id_chat
11) usuario (1) -- (N) mensaje_chat : mensaje_chat.id_usuario -> usuario.id_usuario
12) usuario (N) -- (M) rol : usuario_rol
13) usuario (1) -- (N) testimonio : testimonio.id_usuario -> usuario.id_usuario
14) usuario (N) -- (M) favorito -- (N) propiedad
===================================================== */
