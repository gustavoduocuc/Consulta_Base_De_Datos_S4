-- Caso 1: Listado de trabajadores
SELECT 
  UPPER(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS "Nombre Completo Trabajador",
  TO_CHAR(t.numrut, '99G999G999') || '-' || t.dvrut AS "RUT Trabajador",
  UPPER(tt.desc_categoria) AS "Tipo Trabajador",
  UPPER(cc.nombre_ciudad) AS "Ciudad Trabajador",
  TO_CHAR(t.sueldo_base, '$9G999G999') AS "Sueldo Base"
FROM 
  trabajador t
JOIN 
  tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
JOIN 
  comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
WHERE 
  t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY 
  "Ciudad Trabajador" DESC,
  t.sueldo_base ASC;
  
-- Caso 2: Listado Cajeros
SELECT 
  TO_CHAR(t.numrut, '99G999G999') || '-' || t.dvrut AS "RUT Trabajador",
  INITCAP(t.nombre) || ' ' || UPPER(t.appaterno) AS "Nombre Trabajador",
  COUNT(tc.nro_ticket) AS "Total Tickets",
  TO_CHAR(SUM(tc.monto_ticket), '$9G999G999') AS "Total Vendido",
  TO_CHAR(SUM(NVL(ct.valor_comision, 0)), '$9G999G999') AS "Comisión Total",
  UPPER(tt.desc_categoria) AS "Tipo Trabajador",
  UPPER(cc.nombre_ciudad) AS "Ciudad Trabajador"
FROM 
  trabajador t
JOIN 
  tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
JOIN 
  comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
JOIN 
  tickets_concierto tc ON t.numrut = tc.numrut_t
LEFT JOIN 
  comisiones_ticket ct ON tc.nro_ticket = ct.nro_ticket
WHERE 
  UPPER(tt.desc_categoria) = 'CAJERO'
GROUP BY 
  t.numrut, t.dvrut, t.nombre, t.appaterno, tt.desc_categoria, cc.nombre_ciudad
HAVING 
  SUM(tc.monto_ticket) > 50000
ORDER BY 
  SUM(tc.monto_ticket) DESC;
  
-- Caso 3: Listado de Bonificaciones
SELECT 
  TO_CHAR(t.numrut, '99G999G999') AS "RUT Trabajador",
  INITCAP(t.nombre) || ' ' || INITCAP(t.appaterno) AS "Trabajador Nombre",
  EXTRACT(YEAR FROM t.fecing) AS "Año Ingreso",
  EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing) AS "Años Antigüedad",
  NVL(COUNT(af.numrut_carga), 0) AS "Num. Cargas Familiares",
  INITCAP(i.nombre_isapre) AS "Nombre Isapre",
  TO_CHAR(t.sueldo_base, '$9G999G999') AS "Sueldo Base",
  
  -- Bono Fonasa
    CASE 
      WHEN LOWER(i.nombre_isapre) = 'fonasa' THEN TO_CHAR(t.sueldo_base * 0.01, '$9G999G999')
      ELSE TO_CHAR(0, '99G999G999')
    END AS "Bono Fonasa",
  
  -- Bono Antigüedad (usando CASE directamente)
  TO_CHAR(
    CASE 
      WHEN (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) <= 10 THEN t.sueldo_base * 0.10
      ELSE t.sueldo_base * 0.15
    END,
    '$9G999G999'
  ) AS "Bono Antigüedad",

  INITCAP(a.nombre_afp) AS "Nombre AFP",
  UPPER(ec.desc_estcivil) AS "Estado Civil"

FROM 
  trabajador t
JOIN 
  isapre i ON t.cod_isapre = i.cod_isapre
JOIN 
  afp a ON t.cod_afp = a.cod_afp
JOIN 
  est_civil ecv ON t.numrut = ecv.numrut_t
JOIN 
  estado_civil ec ON ec.id_estcivil = ecv.id_estcivil_est
LEFT JOIN 
  asignacion_familiar af ON af.numrut_t = t.numrut

WHERE 
  ecv.fecter_estcivil IS NULL OR ecv.fecter_estcivil > SYSDATE

GROUP BY 
  t.numrut, t.nombre, t.appaterno, t.fecing, t.sueldo_base, 
  i.nombre_isapre, a.nombre_afp, ec.desc_estcivil

ORDER BY 
  t.numrut;