-- =====================================================================
-- 1) TABLAS
-- =====================================================================
 
-- ---------------------------------------------------------------------
-- USUARIO: clientes y el administrador
-- ---------------------------------------------------------------------
CREATE TABLE usuario 
(
    id_usuario      INT PRIMARY KEY AUTO_INCREMENT,
    nombre          VARCHAR(100) NOT NULL,
    correo          VARCHAR(150) UNIQUE NOT NULL,
    telefono        VARCHAR(20) NOT NULL,
    hash_contrasena VARCHAR(255) NOT NULL,
    rol             ENUM('cliente', 'admin') NOT NULL DEFAULT 'cliente',
    fecha_creacion  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- MARCA y MODELO
-- ---------------------------------------------------------------------
CREATE TABLE marca 
(
    id_marca INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(60) UNIQUE NOT NULL
) ENGINE = InnoDB;
 
CREATE TABLE modelo 
(
    id_modelo INT PRIMARY KEY AUTO_INCREMENT,
    id_marca  INT NOT NULL,
    nombre    VARCHAR(80) UNIQUE NOT NULL
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- COCHE
-- itv: fecha de vencimiento de la ITV (NULL si no se conoce)
-- ---------------------------------------------------------------------
CREATE TABLE coche 
(
    id_coche           INT PRIMARY KEY AUTO_INCREMENT,
    id_modelo          INT NOT NULL,
    anio_matriculacion SMALLINT UNSIGNED NOT NULL,
    kilometros         INT UNSIGNED  NOT NULL DEFAULT 0,
    combustible        ENUM('gasolina', 'diesel', 'hibrido', 'electrico', 'glp', 'gnc') NOT NULL,
    cambio             ENUM('manual', 'automatico') NOT NULL,
    precio             DECIMAL(10,2) NOT NULL,
    itv                DATE NULL,
    descripcion        TEXT NOT NULL,
    estado             ENUM('disponible', 'reservado', 'vendido') NOT NULL DEFAULT 'disponible'
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- IMAGEN: varias fotos por coche
-- ---------------------------------------------------------------------
CREATE TABLE imagen 
(
    id_imagen INT PRIMARY KEY AUTO_INCREMENT,
    id_coche  INT NOT NULL,
    ruta      VARCHAR(255) NOT NULL,
    portada   TINYINT(1) NOT NULL DEFAULT 0
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- CHAT: conversación abierta por un cliente con el vendedor.
-- id_coche es opcional (NULL = chat general o sobre un encargo).
-- ---------------------------------------------------------------------
CREATE TABLE chat 
(
    id_chat        INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario     INT NOT NULL,
    id_coche       INT NULL,
    estado         ENUM('abierto', 'cerrado') NOT NULL DEFAULT 'abierto',
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- MENSAJE: id_usuario es quien lo envía (cliente o administrador)
-- ---------------------------------------------------------------------
CREATE TABLE mensaje 
(
    id_mensaje INT PRIMARY KEY AUTO_INCREMENT,
    id_chat    INT NOT NULL,
    id_usuario INT NOT NULL,
    texto      TEXT NOT NULL,
    enviado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    leido_en   DATETIME NULL
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- RESERVA
-- ---------------------------------------------------------------------
CREATE TABLE reserva 
(
    id_reserva       INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario       INT NOT NULL,
    id_coche         INT NOT NULL,
    estado           ENUM('pendiente', 'aceptada', 'rechazada', 'cancelada', 'caducada', 'completada') NOT NULL DEFAULT 'pendiente',
    creado_en        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    caduca_en        DATETIME NULL
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- ENCARGO: petición de búsqueda de un coche concreto.
-- marca y modelo son texto libre porque el coche pedido puede no existir todavía en el catálogo.
-- ---------------------------------------------------------------------
CREATE TABLE encargo 
(
    id_encargo  INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario  INT NOT NULL,
    marca       VARCHAR(60) NULL,
    modelo      VARCHAR(80) NULL,
    anio_min    SMALLINT UNSIGNED NULL,
    combustible ENUM('gasolina', 'diesel', 'hibrido', 'electrico', 'glp', 'gnc') NULL,
    cambio      ENUM('manual', 'automatico') NULL,
    precio_max  DECIMAL(10,2) NULL,
    notas       TEXT NULL,
    estado      ENUM('recibido', 'en_busqueda', 'con_propuestas', 'cerrado') NOT NULL DEFAULT 'recibido',
    creado_en   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- VENTA
-- ---------------------------------------------------------------------
CREATE TABLE venta 
(
    id_venta     INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario   INT NOT NULL,
    id_coche     INT NOT NULL,
    fecha        DATE NOT NULL,
    precio_final DECIMAL(10,2) NOT NULL
) ENGINE = InnoDB;
 
-- ---------------------------------------------------------------------
-- RESENA
-- ---------------------------------------------------------------------
CREATE TABLE resena 
(
    id_resena  INT Primary KEY AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    puntuacion TINYINT UNSIGNED NOT NULL,
    comentario TEXT NULL,
    respuesta  TEXT NULL,
    fecha      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;
 
 
-- =====================================================================
-- 2) CLAVES FORÁNEAS
-- =====================================================================
 
-- Marca 1:N Modelo
ALTER TABLE modelo
    ADD CONSTRAINT fk_modelo_marca
    FOREIGN KEY (id_marca) REFERENCES marca (id_marca)
    ON UPDATE CASCADE ON DELETE RESTRICT;
 
-- Modelo 1:N Coche
ALTER TABLE coche
    ADD CONSTRAINT fk_coche_modelo
    FOREIGN KEY (id_modelo) REFERENCES modelo (id_modelo)
    ON UPDATE CASCADE ON DELETE RESTRICT;
 
-- Coche 1:N Imagen (si se borra el coche, se borran sus fotos)
ALTER TABLE imagen
    ADD CONSTRAINT fk_imagen_coche
    FOREIGN KEY (id_coche) REFERENCES coche (id_coche)
    ON UPDATE CASCADE ON DELETE CASCADE;
 
-- Usuario 1:N Chat (si se borra el usuario, se borran sus chats)
ALTER TABLE chat
    ADD CONSTRAINT fk_chat_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE;
 
-- Coche 1:N Chat (si se borra el coche, el chat se conserva sin coche)
ALTER TABLE chat
    ADD CONSTRAINT fk_chat_coche
    FOREIGN KEY (id_coche) REFERENCES coche (id_coche)
    ON UPDATE CASCADE ON DELETE SET NULL;
 
-- Chat 1:N Mensaje
ALTER TABLE mensaje
    ADD CONSTRAINT fk_mensaje_chat
    FOREIGN KEY (id_chat) REFERENCES chat (id_chat)
    ON UPDATE CASCADE ON DELETE CASCADE;
 
-- Usuario 1:N Mensaje (remitente)
ALTER TABLE mensaje
    ADD CONSTRAINT fk_mensaje_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE;
 
-- Usuario 1:N Reserva
ALTER TABLE reserva
    ADD CONSTRAINT fk_reserva_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE;
 
-- Coche 1:N Reserva (no se puede borrar un coche con reservas)
ALTER TABLE reserva
    ADD CONSTRAINT fk_reserva_coche
    FOREIGN KEY (id_coche) REFERENCES coche (id_coche)
    ON UPDATE CASCADE ON DELETE RESTRICT;
 
-- Usuario 1:N Encargo
ALTER TABLE encargo
    ADD CONSTRAINT fk_encargo_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE;
 
-- Usuario 1:N Venta (no se puede borrar un usuario con compras registradas)
ALTER TABLE venta
    ADD CONSTRAINT fk_venta_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
    ON UPDATE CASCADE ON DELETE RESTRICT;
 
-- Coche 1:1 Venta (no se puede borrar un coche vendido)
ALTER TABLE venta
    ADD CONSTRAINT fk_venta_coche
    FOREIGN KEY (id_coche) REFERENCES coche (id_coche)
    ON UPDATE CASCADE ON DELETE RESTRICT;
 
-- Usuario 1:N Resena
ALTER TABLE resena
    ADD CONSTRAINT fk_resena_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE;
 