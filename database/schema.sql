-- NOIR 2.4.1 | Reconstructed schema for a NEW, empty MySQL 8 database.
-- Select the intended database in the SQL client before running this file.
-- No DROP, TRUNCATE, example users, credentials or historical data are included.
-- This is a reconstruction, not a restoration of the deleted database.
-- Keep database credentials and actual PINs outside source control.

CREATE TABLE IF NOT EXISTS usuarios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    nombre VARCHAR(255) NOT NULL,
    sexo VARCHAR(50) NOT NULL DEFAULT 'No especificado',
    foto LONGTEXT NULL,
    rol ENUM('miembro', 'admin') NOT NULL DEFAULT 'miembro',
    saldo DECIMAL(18,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id),
    UNIQUE KEY uq_usuarios_codigo (codigo),
    UNIQUE KEY uq_usuarios_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS evento (
    id INT UNSIGNED NOT NULL,
    titulo VARCHAR(255) NOT NULL,
    fecha VARCHAR(255) NOT NULL DEFAULT '',
    hora VARCHAR(255) NOT NULL DEFAULT '',
    descripcion LONGTEXT NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS items (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    categoria ENUM('modelos', 'mercancia', 'juguetes', 'lenceria', 'miscelaneo') NOT NULL,
    nombre VARCHAR(255) NOT NULL,
    imagen LONGTEXT NOT NULL,
    precio DECIMAL(18,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id),
    KEY idx_items_categoria_id (categoria, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS resenas (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    item_id INT UNSIGNED NOT NULL,
    usuario_codigo VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    estrellas TINYINT UNSIGNED NOT NULL,
    comentario TEXT NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_resenas_item_usuario (item_id, usuario_codigo),
    KEY idx_resenas_usuario (usuario_codigo),
    CONSTRAINT fk_resenas_item FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE,
    CONSTRAINT fk_resenas_usuario FOREIGN KEY (usuario_codigo) REFERENCES usuarios (codigo) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS contactos (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_codigo VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    contacto_codigo VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_contactos_par (usuario_codigo, contacto_codigo),
    KEY idx_contactos_contacto (contacto_codigo),
    CONSTRAINT fk_contactos_usuario FOREIGN KEY (usuario_codigo) REFERENCES usuarios (codigo) ON DELETE CASCADE,
    CONSTRAINT fk_contactos_contacto FOREIGN KEY (contacto_codigo) REFERENCES usuarios (codigo) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS mensajes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    remitente_codigo VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    destinatario_codigo VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    mensaje LONGTEXT NOT NULL,
    fecha TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    leido TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    KEY idx_mensajes_conversacion (remitente_codigo, destinatario_codigo, id),
    KEY idx_mensajes_destinatario (destinatario_codigo, remitente_codigo, leido, id),
    CONSTRAINT fk_mensajes_remitente FOREIGN KEY (remitente_codigo) REFERENCES usuarios (codigo) ON DELETE CASCADE,
    CONSTRAINT fk_mensajes_destinatario FOREIGN KEY (destinatario_codigo) REFERENCES usuarios (codigo) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS noir_chat_media (
    message_id BIGINT UNSIGNED NOT NULL,
    mime VARCHAR(32) NOT NULL,
    content MEDIUMBLOB NOT NULL,
    expires_at DATETIME NULL,
    PRIMARY KEY (message_id),
    KEY idx_noir_chat_expiration (expires_at),
    CONSTRAINT fk_noir_chat_media_mensaje FOREIGN KEY (message_id) REFERENCES mensajes (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Before first login, create a single administrator in the private SQL client.
-- Use a NEW, unique secret (up to 20 characters), not a short or reused PIN.
-- The following is an example template only; do not run with literal placeholders:
-- INSERT INTO usuarios (codigo, nombre, rol) VALUES ('REPLACE_WITH_NEW_SECRET', 'REPLACE_WITH_ALIAS', 'admin');
-- Before deploying with a new database, set a NEW SESSION_SECRET in Render
-- to invalidate old sessions: user IDs may be reused by the new database.
-- Then verify the schema, bootstrap admin login, member creation, catalog,
-- balance operations, reviews, contacts, text chat and private photos.
