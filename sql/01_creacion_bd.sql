#DROP DATABASE IF EXISTS deteccion_de_fraude;
#CREATE DATABASE deteccion_de_fraude;

USE deteccion_de_fraude;


CREATE TABLE tiempo (
t_id INT PRIMARY KEY,
tiempo DATETIME
);


CREATE TABLE tipo_operacion (
tipo_id TINYINT PRIMARY KEY,
tipo VARCHAR(8)
);

CREATE TABLE clientes (
cuenta_id INT AUTO_INCREMENT PRIMARY KEY,
cuenta VARCHAR(12)
);

CREATE TABLE es_fraude (
t_id INT PRIMARY KEY,
fraude TINYINT,
FOREIGN KEY (t_id) REFERENCES tiempo(t_id)
);



CREATE TABLE alarma_fraude (
t_id INT PRIMARY KEY,
mensaje_alarma VARCHAR (16),
FOREIGN KEY (t_id) REFERENCES tiempo(t_id)
);

CREATE TABLE transacciones (
t_id INT PRIMARY KEY,
cuantia DECIMAL(12,2),
tipo_id TINYINT,
FOREIGN KEY (tipo_id) REFERENCES tipo_operacion(tipo_id),
FOREIGN KEY (t_id) REFERENCES tiempo(t_id)
);

#DROP TABLE balance;

CREATE TABLE balance (
	t_id INT,
    balance_prev DECIMAL(12,2),
    balance_post DECIMAL(12,2),
    cuenta_id INT,
    origen_destino TINYINT,
   FOREIGN KEY (cuenta_id) REFERENCES clientes (cuenta_id),
   FOREIGN KEY (t_id) REFERENCES transacciones (t_id),
   PRIMARY KEY (t_id , origen_destino)
);



#### ANTE DE IMPORTAR LOS DATOS
#### 1-En MySQL Workbench, ve al menú superior: Edit > Preferences.
#### 2-En la lista de la izquierda, selecciona SQL Editor.
#### 3-Busca la sección que dice MySQL Session:
####	-DBMS connection read timeout interval (in seconds): Cámbialo de 30 a 1200 (esto te da 20 minutos).
####	-DBMS connection keep-alive interval (in seconds): Cámbialo a 1200.
#### 4-Haz clic en OK.
#### 5-IMPORTANTE: Cierra la pestaña del SQL y vuelve a abrir tu conexión para que el cambio surta efecto.


# ir a la configuración de tu conexión en MySQL Workbench, buscar la pestaña Advanced, y 
#en el cuadro Others añadir: OPT_LOCAL_INFILE=1 si ya esta y aun asi no funciona.
#Usar los siguientes dos para activarlo.

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

# Poner los datos en la carpeta C: para evitar que de errores por no poder tomar los datos desde los usuarios
-- El @dummy es para que no coja esa columna del CSV
-- se tardara unos 5 min

LOAD DATA LOCAL INFILE 'C:/SQL-DF/tiempo.csv'
INTO TABLE tiempo 
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
LINES TERMINATED BY '\r\n' 
IGNORE 1 LINES 
(@dummy, t_id, @temp_fecha)
SET tiempo = STR_TO_DATE(@temp_fecha, '%Y-%m-%d %H:%i:%s');

-- Verificamos los primeros 5
SELECT * FROM tiempo LIMIT 5;
SELECT COUNT(*) FROM tiempo ;

-- Para cargar el CSV de alarma_fraude y tipo_operacion
-- Ingresamos los datos con Tabla Data Import Wizard al ser pocos datos

SELECT * FROM tipo_operacion;

SELECT * FROM alarma_fraude;


-- Seguimos con es_fraude:

LOAD DATA LOCAL INFILE 'C:/SQL-DF/es_fraude.csv'
INTO TABLE es_fraude
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' 
IGNORE 1 LINES
(t_id, @valor_texto) 
SET fraude = CASE 
    WHEN TRIM(REPLACE(@valor_texto, '\r', '')) = 'True' THEN 1 
    WHEN TRIM(REPLACE(@valor_texto, '\r', '')) = '1' THEN 1
    ELSE 0 
END;

SELECT * FROM es_fraude LIMIT 5;
SELECT count(t_id) FROM es_fraude ;


LOAD DATA LOCAL INFILE 'C:/SQL-DF/clientes.id'
INTO TABLE clientes
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
-- CAMBIO CLAVE: Quitamos el \r y dejamos solo el \n
LINES TERMINATED BY '\n' 
IGNORE 1 LINES
(@dummy, cuenta);

SELECT * FROM clientes LIMIT 5 ;
SELECT count(cuenta) FROM clientes;

-- Tabla transacciones

LOAD DATA LOCAL INFILE 'C:/SQL-DF/transacciones+tipo.csv'
INTO TABLE transacciones
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
-- CAMBIO CLAVE: Quitamos el \r y dejamos solo el \n
LINES TERMINATED BY '\n' 
IGNORE 1 LINES
(t_id, cuantia, @dummy, @dummy, tipo_id );

SELECT * FROM transacciones LIMIT 5 ;
SELECT count(t_id) FROM transacciones;


-- Dividimos los datos de la tabla balance en 2 por lo pesado que es
-- La carga toma entre 10 a 20 min.
LOAD DATA LOCAL INFILE 'C:/SQL-DF/balance 1-2.csv'
INTO TABLE balance
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
-- CAMBIO CLAVE: Quitamos el \r y dejamos solo el \n
LINES TERMINATED BY '\n' 
IGNORE 1 LINES
(t_id, origen_destino, balance_prev, balance_post, cuenta_id);

LOAD DATA LOCAL INFILE 'C:/SQL-DF/balance 2-2.csv'
INTO TABLE balance
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
-- CAMBIO CLAVE: Quitamos el \r y dejamos solo el \n
LINES TERMINATED BY '\n' 
IGNORE 1 LINES
(t_id, origen_destino, balance_prev, balance_post, cuenta_id);

-- Siempre revisar que se ha subido todo bien
SELECT * FROM balance LIMIT 10;
SELECT COUNT(t_id),COUNT(balance_prev),COUNT(balance_post),COUNT(cuenta_id) , COUNT(origen_destino) FROM balance;


