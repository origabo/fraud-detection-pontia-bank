USE deteccion_de_fraude;
# 1  Calcular la media diaria de la cuantía de las transacciones.
# Aranguren
SELECT ROUND(AVG(tr.cuantia),2) AS media_diaria, DATE(ti.tiempo) AS dia
FROM transacciones tr
INNER JOIN tiempo ti 
ON ti.t_id = tr.t_id
WHERE DATE (ti.tiempo) >= "2025-09-01" AND DATE (ti.tiempo) < "2025-10-01"
GROUP BY DATE(ti.tiempo);

# 2 Calcular la cuantía total de las transacciones.
# Aranguren
SELECT ROUND(SUM(cuantia),2) AS cuantia_total_transacciones
FROM transacciones tr
INNER JOIN tiempo ti 
ON ti.t_id = tr.t_id
WHERE DATE (ti.tiempo) >= "2025-09-01" AND DATE (ti.tiempo) < "2025-10-01"
;
#La cuantia total de las transacciones de septiembre es 1143369816773.11


# EXTRA#cuantia total por tipo de transaccion

#SELECT ROUND(SUM(tr.cuantia),2) AS total_transaccion, ti.tipo
#FROM transacciones tr

#INNER JOIN tipo_operacion ti 
#ON ti.tipo_id = tr.tipo_id
#INNER JOIN tiempo ti 
#ON ti.t_id = tr.t_id

#WHERE DATE (ti.tiempo) >= "2025-09-01" AND DATE (ti.tiempo) < "2025-10-01"
#GROUP BY ti.tipo;

# 3 ¿Qué días del mes se han producido más transacciones y cuántas?
# Aranguren
SELECT COUNT(tr.t_id)  AS N_transacciones, DATE(ti.tiempo) AS dia
FROM transacciones tr
INNER JOIN tiempo ti 
ON ti.t_id = tr.t_id
WHERE DATE (ti.tiempo) >= "2025-09-01" AND DATE (ti.tiempo) < "2025-10-01"
GROUP BY DATE(ti.tiempo)
ORDER BY N_transacciones DESC;
#el día con mas transacciones es el 02 de septiembre con 474748 transacciones, seguido por el 9 con 458981 y el día 8 con 436250

# 4 ¿A qué horas del día se producen más transacciones y cuántas?
# Aranguren

SELECT COUNT(tr.t_id)  AS N_transacciones, HOUR(ti.tiempo) AS hora
FROM (
    SELECT t_id, tiempo 
    FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01'
) ti

INNER JOIN transacciones tr
ON ti.t_id = tr.t_id

GROUP BY HOUR(ti.tiempo)
ORDER BY N_transacciones DESC;

#Ha las 2 AM se producen mas transacciones siendo estas 645925, seguido de la 1 AM con 579818 y las 3 AM con 553582

# 5 ¿Cuáles son los 5 clientes que han transferido -más- dinero y cuánto?
# Aranguren

SELECT SUM(tr.cuantia) AS total_importe, cl.cuenta, tip.tipo
FROM (SELECT tipo_id, tipo FROM tipo_operacion
WHERE tipo = 'TRANSFER' )tip
INNER JOIN transacciones tr
ON tip.tipo_id = tr.tipo_id
INNER JOIN balance b
ON b.t_id = tr.t_id
AND b.origen_destino = 1
INNER JOIN clientes cl
ON cl.cuenta_id = b.cuenta_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = tr.t_id
GROUP BY cl.cuenta, tip.tipo
ORDER BY total_importe DESC
LIMIT 5;

# 6 ¿Cuáles son los 5 clientes que han transferido -menos- dinero y cuánto?
#Aranguren 
SELECT SUM(tr.cuantia) AS total_importe, cl.cuenta, tip.tipo
FROM (SELECT tipo_id, tipo FROM tipo_operacion
WHERE tipo = 'TRANSFER' )tip
INNER JOIN transacciones tr
ON tip.tipo_id = tr.tipo_id
INNER JOIN balance b
ON b.t_id = tr.t_id
AND b.origen_destino = 1
INNER JOIN clientes cl
ON cl.cuenta_id = b.cuenta_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = tr.t_id
GROUP BY cl.cuenta, tip.tipo
ORDER BY total_importe ASC
LIMIT 5;

#Oriol
SELECT clientes.cuenta, SUM(tr.cuantia) AS transferencias
FROM transacciones tr
JOIN tipo_operacion tip ON tip.tipo_id = tr.tipo_id
JOIN balance b          ON b.t_id = tr.t_id
JOIN clientes           ON clientes.cuenta_id = b.cuenta_id
JOIN tiempo ti          ON ti.t_id = tr.t_id

WHERE tip.tipo = 'TRANSFER'
  AND b.origen_destino = 1
  AND ti.tiempo >= '2025-09-01'
  AND ti.tiempo <  '2025-10-01'
GROUP BY clientes.cuenta
ORDER BY transferencias ASC, clientes.cuenta ASC
LIMIT 5;

# 7 ¿Cuáles son los 10 clientes que han recibido más dinero y cuánto?
#Aranguren
SELECT SUM(tr.cuantia) AS total_importe, cl.cuenta
FROM (SELECT * FROM balance
WHERE  origen_destino = 0) b

INNER JOIN  transacciones tr
ON b.t_id = tr.t_id
INNER JOIN clientes cl
ON cl.cuenta_id = b.cuenta_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = tr.t_id

GROUP BY cl.cuenta
ORDER BY total_importe DESC
LIMIT 10;

#Oriol
SELECT clientes.cuenta, SUM(cuantia) AS dinero_total
FROM transacciones 

JOIN balance ON transacciones.t_id = balance.t_id
JOIN clientes ON balance.cuenta_id = clientes.cuenta_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = transacciones.t_id

WHERE origen_destino = 0
GROUP BY clientes.cuenta
ORDER BY dinero_total DESC
LIMIT 10;

# Ambos dan el mismo resultado

# 8 ¿Cuáles son los 3 clientes con mejor balance a lo largo del mes (aquellos que al restarle al
#dinero recibido el dinero enviado se quedan con un mejor resultado) y cuál ha sido su balance?

# Aranguren
SELECT cl.cuenta , 
SUM(CASE 
WHEN b.origen_destino = 0 THEN +tr.cuantia   
WHEN b.origen_destino = 1 THEN -tr.cuantia  
ELSE 0 END) AS balance_neto
FROM balance b

INNER JOIN transacciones tr ON b.t_id = tr.t_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = tr.t_id
INNER JOIN clientes cl ON cl.cuenta_id = b.cuenta_id

GROUP BY cl.cuenta
ORDER BY balance_neto DESC
LIMIT 3;

#Oriol
SELECT clientes.cuenta, 
SUM(CASE WHEN origen_destino = 0 THEN cuantia ELSE 0 END) - SUM(CASE WHEN origen_destino = 1 THEN cuantia ELSE 0 END) AS balance_total
FROM transacciones

JOIN balance ON transacciones.t_id = balance.t_id
JOIN clientes ON balance.cuenta_id = clientes.cuenta_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = transacciones.t_id
GROUP BY clientes.cuenta
ORDER BY balance_total DESC
LIMIT 3;

# 9 ¿Cuáles son los 3 clientes con peor balance a lo largo de todo el mes y cuál ha sido?
#Aranguren
SELECT clientes.cuenta, 
SUM(CASE WHEN origen_destino = 0 THEN cuantia ELSE 0 END) - SUM(CASE WHEN origen_destino = 1 THEN cuantia ELSE 0 END) AS balance_total
FROM transacciones

JOIN balance ON transacciones.t_id = balance.t_id
JOIN clientes ON balance.cuenta_id = clientes.cuenta_id
JOIN tiempo ON transacciones.t_id = tiempo.t_id

WHERE tiempo.tiempo >= '2025-09-01'
  AND tiempo.tiempo < '2025-10-01'

GROUP BY clientes.cuenta
ORDER BY balance_total ASC
LIMIT 3;

#Oriol
SELECT clientes.cuenta, 
SUM(CASE WHEN origen_destino = 0 THEN cuantia ELSE 0 END) - SUM(CASE WHEN origen_destino = 1 THEN cuantia ELSE 0 END) AS balance_total
FROM transacciones

JOIN balance ON transacciones.t_id = balance.t_id
JOIN clientes ON balance.cuenta_id = clientes.cuenta_id
JOIN tiempo ON transacciones.t_id = tiempo.t_id

WHERE tiempo.tiempo >= '2025-09-01'
  AND tiempo.tiempo < '2025-10-01'
  
GROUP BY clientes.cuenta
ORDER BY balance_total ASC
LIMIT 3;

# 10  ¿Cuántas transacciones fraudulentas se han producido?
#Aranguren
SELECT COUNT(fraude) AS transacciones_fraudulentas 
FROM es_fraude es
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
 ON ti.t_id = es.t_id
WHERE fraude = 1;

#Oriol
SELECT COUNT(*) AS transacciones_fraudulentas
FROM es_fraude es
JOIN tiempo ti ON ti.t_id = es.t_id
WHERE es.fraude = 1
  AND ti.tiempo >= '2025-09-01'
  AND ti.tiempo <  '2025-10-01'
;

#11.- Diferenciar entre las transacciones que han producido alarma si son fraudulentas o no 

#Juan P
SELECT es.fraude, COUNT(*) AS cantidad

FROM alarma_fraude af

INNER JOIN   (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') t 
ON t.t_id = af.t_id
INNER JOIN es_fraude es 
ON es.t_id = af.t_id

GROUP BY fraude;

#Oriol
SELECT es_fraude.fraude, COUNT(*) AS cantidad
FROM alarma_fraude
JOIN es_fraude ON alarma_fraude.t_id = es_fraude.t_id
JOIN tiempo ti ON ti.t_id = alarma_fraude.t_id
WHERE ti.tiempo >= '2025-09-01'
  AND ti.tiempo <  '2025-10-01'
GROUP BY es_fraude.fraude;


# 12  ¿Cuántas transacciones se producen por cada tipo de operación?

#Aranguren, Oriol y Juan Pablo, mismo resultado
# sin filtro
SELECT ti.tipo, COUNT(t_id) AS total_transaccion 
FROM transacciones tr
INNER JOIN tipo_operacion ti 
ON ti.tipo_id = tr.tipo_id
GROUP BY ti.tipo;

# con filtro
SELECT ti.tipo, COUNT(tr.t_id) AS total_transaccion 
FROM transacciones tr
INNER JOIN tipo_operacion ti 
ON ti.tipo_id = tr.tipo_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') tim
    ON tim.t_id = tr.t_id
GROUP BY ti.tipo;

#Oriol, con filtro
SELECT tipo_operacion.tipo, COUNT(*) AS cantidad
FROM transacciones
JOIN tipo_operacion ON tipo_operacion.tipo_id = transacciones.tipo_id
JOIN tiempo ti      ON ti.t_id = transacciones.t_id
WHERE ti.tiempo >= '2025-09-01'
  AND ti.tiempo <  '2025-10-01'
GROUP BY tipo_operacion.tipo;

# 13 ¿Cuál es la cuantía total de cada tipo de transacción que realizan los 5 clientes que han transferido más dinero?

#Oriol 
SELECT clientes.cuenta, tipo_operacion.tipo, SUM(cuantia) AS cuantia_total
FROM transacciones

JOIN tipo_operacion ON tipo_operacion.tipo_id = transacciones.tipo_id
JOIN balance ON transacciones.t_id = balance.t_id
JOIN clientes ON balance.cuenta_id = clientes.cuenta_id
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = transacciones.t_id
WHERE clientes.cuenta IN (
    SELECT cuenta
    FROM (SELECT clientes.cuenta FROM transacciones
        JOIN tipo_operacion ON tipo_operacion.tipo_id = transacciones.tipo_id
        JOIN balance ON transacciones.t_id = balance.t_id
        JOIN clientes ON balance.cuenta_id = clientes.cuenta_id
	INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = transacciones.t_id
        WHERE tipo = 'transfer' AND origen_destino = 1
        GROUP BY clientes.cuenta
        ORDER BY SUM(cuantia) DESC
        LIMIT 5
    ) AS top_clientes)
    
GROUP BY clientes.cuenta, tipo_operacion.tipo;

#Juan Pablo 
#Se hace un dense rank de los clientes por su total transferido
SELECT  b.cuenta_id, DENSE_RANK() OVER (ORDER BY SUM(tr.cuantia) DESC) AS rango FROM balance b
INNER JOIN transacciones tr ON tr.t_id = b.t_id
WHERE origen_destino = 1
GROUP BY b.cuenta_id;

#Comprobamos que este dense rank se ha hecho bien con el total transferido por cliente
SELECT  b.cuenta_id, SUM(tr.cuantia) AS total_transferido FROM balance b
LEFT JOIN transacciones tr ON tr.t_id = b.t_id
WHERE origen_destino = 1
GROUP BY b.cuenta_id
ORDER BY total_transferido DESC;

# Consulta final
##Usamos una funcion ventana con la primera consulta y sacamos a los 5 clientes que mas cuantia han transferido por tipo de transaccion
WITH cinco_primeros AS (
SELECT  b.cuenta_id, 
		DENSE_RANK() OVER (ORDER BY SUM(tr.cuantia) DESC) AS rango FROM balance b
	INNER JOIN transacciones tr ON tr.t_id = b.t_id
	WHERE origen_destino = 1
	GROUP BY b.cuenta_id
)
SELECT c.cuenta_id,tr.tipo_id, SUM(tr.cuantia) AS cuantia_total, rango FROM cinco_primeros c
RIGHT JOIN balance b ON b.cuenta_id = c.cuenta_id
INNER JOIN transacciones tr ON tr.t_id = b.t_id
WHERE origen_destino = 1 AND rango <= 5
GROUP BY c.cuenta_id, tr.tipo_id
limit 30;

#Oriol y Juan pablo  (con y sin filtro mismo rsultado)

# 14 Para cada transacción, calcular el porcentaje de incremento del balance del destinatario.
#Juan pablo 

SELECT b.t_id, balance_prev, balance_post,
      ROUND(IFNULL(((balance_post - balance_prev) / balance_prev ),0),2)*100 AS porcentaje_incremento
FROM balance b
INNER JOIN (SELECT * FROM tiempo 
    WHERE tiempo >= '2025-09-01' AND tiempo < '2025-10-01') ti
    ON ti.t_id = b.t_id
WHERE origen_destino = 0
ORDER BY porcentaje_incremento DESC;

#Oriol
SELECT b.t_id,
       (b.balance_post - b.balance_prev) / b.balance_prev * 100 AS porcentaje_incremento
FROM balance b
JOIN tiempo ti ON ti.t_id = b.t_id
WHERE b.origen_destino = 0
  AND ti.tiempo >= '2025-09-01'
  AND ti.tiempo <  '2025-10-01'
;


# 15 Suponiendo que si no se dispone de información del balance anterior y posterior de un cliente (ya sea emisor o receptor de la operación) no es cliente de Pontia Bank S.L., 
# a)¿cuánto dinero en total ha recibido Pontia Bank S.L. (desde destinatarios externos) y cuánto ha emitido (a destinatarios externos)? ¿Cuál es la cuantía media y total de las 
# operaciones realizadas entre #dos clientes de Pontia Bank S.L.?
#Juan p
SELECT count(*) from balance b
INNER JOIN tiempo t on t.t_id = b.t_id
WHERE balance_prev = 0 AND balance_post = 0 AND MONTH(tiempo) = 09;

#Los destinatarios externos están involucrados en 4.404.209 transacciones

# b)¿cuánto dinero en total ha recibido Pontia Bank S.L. (desde destinatarios externos) y cuánto ha emitido (a destinatarios externos)?
SELECT b.origen_destino, COUNT(b.balance_prev), SUM(tr.cuantia) as Emitido_Recibido from balance b
INNER JOIN transacciones tr ON tr.t_id = b.t_id
INNER JOIN tiempo t on t.t_id = b.t_id
WHERE balance_prev = 0 AND balance_post = 0 AND MONTH(tiempo) = 09
GROUP BY origen_destino;

#PONTIA BANK HA EMITIDO 62.353.712.622,68€ A CUENTAS EXTERNAS

#PONTIA BANK HA RECIBIDO 446.856.957.440,82€ DE CUENTAS EXTERNAS

# c)¿Cuál es la cuantía media y total de las operaciones realizadas entre dos clientes de Pontia Bank S.L.?
SELECT 
	ROUND((AVG(tr.cuantia)/2),2) as cuantia_media, 
	ROUND((SUM(tr.cuantia)/2),2) as cuantia_total
    FROM balance b
INNER JOIN transacciones tr ON tr.t_id = b.t_id
INNER JOIN tiempo t on t.t_id = b.t_id
WHERE (balance_prev > 0 OR balance_post > 0) AND MONTH(tiempo) = 09;

#EL RESULTADO FINAL SE DIVIDE EN 2 YA QUE SE ESTÁ TINIENDO EN CUENTA TANTO LA CUENTA DE ORIGEN COMO LA DE DESTINO EN CADA TRANSACCION, POR LO QUE SE ELIMINA ESTA DUPLICIDAD EN LAS OPERACIONES QUE SE REALIZAN
#MEDIA:106.926.46€
#TOTAL:888.764.481.741.36€

# Oriol
# a) ¿cuánto dinero en total ha recibido Pontia Bank S.L. (desde destinatarios externos)?
### no pueden ser destinatarios externos. Hemos cambiado el enunciado a emisores externos

WITH clasif AS (
  SELECT tr.cuantia,
         (bo.balance_prev <> 0 OR bo.balance_post <> 0) AS origen_cliente,
         (bd.balance_prev <> 0 OR bd.balance_post <> 0) AS destino_cliente
  FROM transacciones tr
  JOIN tiempo  ti ON ti.t_id = tr.t_id
  JOIN balance bo ON bo.t_id = tr.t_id AND bo.origen_destino = 1
  JOIN balance bd ON bd.t_id = tr.t_id AND bd.origen_destino = 0
  WHERE ti.tiempo >= '2025-09-01'
    AND ti.tiempo <  '2025-10-01'
)
SELECT SUM(cuantia) AS total_recibido
FROM clasif
WHERE origen_cliente = 0
  AND destino_cliente = 1;

### Resultado 15.a PontiaBank ha recibido 436.577.032.681,60 de emisores externos.

# b) ¿cuánto ha emitido (a destinatarios externos)?

WITH clasif AS (
  SELECT tr.cuantia,
         (bo.balance_prev <> 0 OR bo.balance_post <> 0) AS origen_cliente,
         (bd.balance_prev <> 0 OR bd.balance_post <> 0) AS destino_cliente
  FROM transacciones tr
  JOIN tiempo  ti ON ti.t_id = tr.t_id
  JOIN balance bo ON bo.t_id = tr.t_id AND bo.origen_destino = 1
  JOIN balance bd ON bd.t_id = tr.t_id AND bd.origen_destino = 0
  WHERE ti.tiempo >= '2025-09-01'
    AND ti.tiempo <  '2025-10-01'
)
SELECT SUM(cuantia) AS total_emitido
FROM clasif
WHERE origen_cliente = 1
  AND destino_cliente = 0;

### Resultado 15.b PontiaBank ha emitido 52.073.787.863,46 a destinatarios externos.

# c) ¿Cuál es la cuantía media y total de las operaciones realizadas entre dos clientes de Pontia Bank S.L.?

WITH clasif AS (
  SELECT tr.cuantia,
         (bo.balance_prev <> 0 OR bo.balance_post <> 0) AS origen_cliente,
         (bd.balance_prev <> 0 OR bd.balance_post <> 0) AS destino_cliente
  FROM transacciones tr
  JOIN tiempo  ti ON ti.t_id = tr.t_id
  JOIN balance bo ON bo.t_id = tr.t_id AND bo.origen_destino = 1
  JOIN balance bd ON bd.t_id = tr.t_id AND bd.origen_destino = 0
  WHERE ti.tiempo >= '2025-09-01'
    AND ti.tiempo <  '2025-10-01'
)
SELECT ROUND(AVG(cuantia), 2) AS cuantia_media,
       SUM(cuantia)           AS cuantia_total
FROM clasif
WHERE origen_cliente = 1
  AND destino_cliente = 1;
  
### La cuantía media de las operaciones realizadas entre clientes Pontia BANK S.L. es de 236.219,99

### La cuantía total de las operaciones realizadas entre clientes Pontia BANK S.L. es de 644.439.071.468,83