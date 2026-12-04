USE deteccion_de_fraude;
SELECT * FROM clientes;
# Columnas
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_TYPE,
    COLUMN_KEY
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'deteccion_de_fraude'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

#Tablas
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'deteccion_de_fraude'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

# primera prueba: ¿Cuál es la cuantía total de las transacciones registradas?
SELECT SUM(cuantia) AS total_cuantia
FROM transacciones;

# segunda prueba "¿Cuál es la cuantía total de las transacciones agrupada por tipo de operación?"

SELECT tipo_operacion.tipo, SUM(transacciones.cuantia) AS total_cuantia
FROM transacciones
JOIN tipo_operacion ON transacciones.tipo_id = tipo_operacion.tipo_id
GROUP BY tipo_operacion.tipo;    


# Hecho por nonostros
SELECT ROUND(SUM(tr.cuantia),2) AS total_transaccion, ti.tipo
FROM transacciones tr

INNER JOIN tipo_operacion ti 
ON ti.tipo_id = tr.tipo_id

GROUP BY ti.tipo;

# Elmodelo entrega una respuesta similar

# prueba 3 ¿Que cliente a recibido mas transacciones durante el mes de septiembre de 2025?

# En esta el modelo tuvo varios problamas hasta lograr corregirlo y que diera una respuesta viable.

SELECT c.cuenta_id, c.cuenta, COUNT(*) AS num_transacciones
FROM clientes c
JOIN balance b ON c.cuenta_id = b.cuenta_id
JOIN transacciones t ON b.t_id = t.t_id
JOIN tiempo ti ON t.t_id = ti.t_id
WHERE b.origen_destino = 0
AND YEAR(ti.tiempo) = 2025
AND MONTH(ti.tiempo) = 9
GROUP BY c.cuenta_id, c.cuenta
ORDER BY num_transacciones DESC
LIMIT 1;

#prueba 4
#¿Cuál es el importe total de las transacciones enviadas por cada cliente durante el primer trimestre de 2025, ordenado de mayor a menor?
# lo modificamos manualmente para que sea el tercer trimestre, donde si tenemos datos.

SELECT 
    c.cuenta,
    SUM(tr.cuantia) AS total_importe
FROM balance AS b
JOIN clientes AS c
ON b.cuenta_id = c.cuenta_id
JOIN transacciones AS tr
ON b.t_id = tr.t_id
JOIN tiempo AS ti
ON tr.t_id = ti.t_id
WHERE ti.tiempo BETWEEN '2025-07-01' AND '2025-09-30'
AND b.origen_destino = 1
GROUP BY c.cuenta
ORDER BY total_importe DESC;

#prueba 5 "¿Cuántas transacciones fraudulentas se registraronbpor mes durante 2025, ordenadas cronológicamente?
SELECT 
    MONTH(ti.tiempo) AS mes,
    COUNT(*) AS num_transacciones_fraudulentas
FROM transacciones t
JOIN tiempo ti ON t.t_id = ti.t_id
JOIN es_fraude ef ON ti.t_id = ef.t_id
WHERE YEAR(ti.tiempo) = 2025
AND ef.fraude = 1
GROUP BY MONTH(ti.tiempo)
ORDER BY mes;

#prueba 6
# ¿Cuál fue el importe total de las transacciones de cada tipo durante el segundo trimestre de 2025, ordenado de mayor a menor?
# lo modificamos manualmente para que sea el tercer trimestre, donde si tenemos datos.
 
 # Qwen no logra realizar entregar una consulta valida por lo que pasamos a trabajar con gemini-3.8-flash

SELECT top.tipo, SUM(t.cuantia) AS importe_total
FROM transacciones t
JOIN tipo_operacion top ON t.tipo_id = top.tipo_id
JOIN tiempo ti ON t.t_id = ti.t_id
WHERE YEAR(ti.tiempo) = 2025
  AND QUARTER(ti.tiempo) = 2
GROUP BY top.tipo
ORDER BY importe_total DESC;

# Realizada ahora por gemini-3.8-flash
# prueba 7 "¿número de transacciones por tipo de operación durante 2025?"
SELECT op.tipo, COUNT(*) AS num_transacciones
FROM transacciones t
JOIN tipo_operacion op ON t.tipo_id = op.tipo_id
JOIN tiempo ti ON t.t_id = ti.t_id
WHERE YEAR(ti.tiempo) = 2025
GROUP BY op.tipo;
# Realizada ahora por gemini-3.8-flash
# prueba 8 "¿En que meses ocurren mas fraudes?"
SELECT MONTH(ti.tiempo) AS mes, COUNT(*) AS num_fraudes
FROM transacciones t
JOIN tiempo ti ON t.t_id = ti.t_id
JOIN es_fraude ef ON ti.t_id = ef.t_id
WHERE ef.fraude = 1
GROUP BY MONTH(ti.tiempo)
ORDER BY num_fraudes DESC;

#Ejemplos incluidos en el promt
#EJEMPLO 1 ¿Cuáles son las transacciones enviadas?
SELECT t.t_id, t.cuantia
FROM transacciones t
JOIN balance b ON t.t_id = b.t_id
WHERE b.origen_destino = 1;

#EJEMPLO 2 ¿Cuáles son las transacciones enviadas por el cliente con cuenta 'C1231006815'?

SELECT t.t_id, t.cuantia
FROM clientes c
JOIN balance b ON c.cuenta_id = b.cuenta_id
JOIN transacciones t ON b.t_id = t.t_id
WHERE c.cuenta = 'C1231006815'
  AND b.origen_destino = 1;

#EJEMPLO 3 ¿Cuántas transacciones recibió cada cliente durante septiembre de 2025?

SELECT c.cuenta_id, c.cuenta, COUNT(*) AS num_transacciones
FROM clientes c
JOIN balance b ON c.cuenta_id = b.cuenta_id
JOIN transacciones t ON b.t_id = t.t_id
JOIN tiempo ti ON t.t_id = ti.t_id
WHERE b.origen_destino = 0
AND YEAR(ti.tiempo) = 2025
AND MONTH(ti.tiempo) = 9
GROUP BY c.cuenta_id, c.cuenta;


# EJEMPLO 4 ¿Cuántas transacciones se realizaron por mes durante 2025, ordenadas cronológicamente?

SELECT 
    MONTH(ti.tiempo) AS mes,
    COUNT(*) AS num_transacciones
FROM transacciones t
JOIN tiempo ti ON t.t_id = ti.t_id
WHERE YEAR(ti.tiempo) = 2025
GROUP BY MONTH(ti.tiempo)
ORDER BY mes;

# EJEMPLO 5 ¿Cuántas transacciones fraudulentas se realizaron durante diciembre de 2025?

SELECT COUNT(*) AS num_transacciones_fraudulentas
FROM transacciones t
JOIN tiempo ti ON t.t_id = ti.t_id
JOIN es_fraude ef ON ti.t_id = ef.t_id
WHERE YEAR(ti.tiempo) = 2025
AND MONTH(ti.tiempo) = 12
AND ef.fraude = 1;