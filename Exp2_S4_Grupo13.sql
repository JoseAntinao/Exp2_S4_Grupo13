-- Caso 1
SELECT
    -- 1. Nombre Completo Trabajador 
    UPPER(T.NOMBRE) || ' ' || UPPER(T.APPATERNO) || ' ' || UPPER(T.APMATERNO) AS "Nombre Completo Trabajador",

    -- 2. RUT Trabajador 
    TO_CHAR(T.NUMRUT, '99G999G999') || '-' || T.DVRUT AS "RUT Trabajador",

    -- 3. Tipo Trabajador
    TT.DESC_CATEGORIA AS "Tipo Trabajador",

    -- 4. Ciudad Trabajador (usando INITCAP)
    INITCAP(CC.NOMBRE_CIUDAD) AS "Ciudad Trabajador",

    -- 5. Sueldo Base 
    TO_CHAR(ROUND(T.SUELDO_BASE), '$999G999G999') AS "Sueldo Base"

FROM
    TRABAJADOR T
INNER JOIN
    TIPO_TRABAJADOR TT ON (T.ID_CATEGORIA_T = TT.ID_CATEGORIA) -- JOIN para Tipo Trabajador
INNER JOIN
    COMUNA_CIUDAD CC ON (T.ID_CIUDAD = CC.ID_CIUDAD)     -- JOIN para Ciudad

-- Restricción de Datos
WHERE
    T.SUELDO_BASE BETWEEN 650000 AND 3000000

--  Ordenamiento
ORDER BY
    "Ciudad Trabajador" DESC,
    "Sueldo Base" ASC;

-- caso 2
SELECT
    -- RUT Trabajador 
    TO_CHAR(T.NUMRUT, '99G999G999') || '-' || T.DVRUT AS "RUT Trabajador",

    -- Nombre Trabajador 
    INITCAP(T.NOMBRE) || ' ' || INITCAP(T.APPATERNO) AS "Nombre Trabajador",

    -- Cantidad de Tickets Vendidos
    COUNT(TC.NRO_TICKET) AS "Total Tickets",

    -- Total Vendido 
    TO_CHAR(ROUND(SUM(TC.MONTO_TICKET)), '$999G999G999') AS "Total Vendido",

    -- Comisión Total 
    TO_CHAR(ROUND(SUM(CT.VALOR_COMISION)), '$999G999') AS "Comisión Total",

    -- Tipo Trabajador
    TT.DESC_CATEGORIA AS "Tipo Trabajador",

    -- Ciudad Trabajador
    INITCAP(CC.NOMBRE_CIUDAD) AS "Ciudad Trabajador"

FROM
    TRABAJADOR T
INNER JOIN
    TIPO_TRABAJADOR TT ON (T.ID_CATEGORIA_T = TT.ID_CATEGORIA)
INNER JOIN
    COMUNA_CIUDAD CC ON (T.ID_CIUDAD = CC.ID_CIUDAD)
INNER JOIN
    TICKETS_CONCIERTO TC ON (T.NUMRUT = TC.NUMRUT_T)
INNER JOIN
    COMISIONES_TICKET CT ON (TC.NRO_TICKET = CT.NRO_TICKET)

-- 1. Restricción de Datos  cajeros
WHERE
    UPPER(TT.DESC_CATEGORIA) = 'CAJERO'

-- 2. Agrupación por Trabajador
GROUP BY
    T.NUMRUT, T.DVRUT, T.NOMBRE, T.APPATERNO, TT.DESC_CATEGORIA, CC.NOMBRE_CIUDAD

-- 3. Restricción de Grupos (Total Vendido > $50.000)
HAVING
    SUM(TC.MONTO_TICKET) > 50000

-- 4. Ordenamiento (Total Vendido de forma descendente)
ORDER BY
    "Total Vendido" DESC;
    
    
-- Caso 3
SELECT
    -- 1. RUT Trabajador
    TO_CHAR(T.NUMRUT, '99G999G999') || '-' || T.DVRUT AS "RUT Trabajador",

    -- 2. Nombre Trabajador 
    INITCAP(T.NOMBRE) || ' ' || UPPER(T.APPATERNO) AS "Nombre Trabajador",

    -- 3. Año Ingreso
    EXTRACT(YEAR FROM T.FECING) AS "Año Ingreso",

    -- 4. Años Antigüedad 
    TRUNC(MONTHS_BETWEEN(SYSDATE, T.FECING) / 12) AS "Años Antigüedad",

    -- 5. Num. Cargas Familiares 
    NVL(COUNT(AF.NUMRUT_CARGA), 0) AS "Num. Cargas Familiares",

    -- 6. Nombre Isapre (Con INITCAP)
    INITCAP(I.NOMBRE_ISAPRE) AS "Nombre Isapre",

    -- 7. Sueldo Base
    TO_CHAR(ROUND(T.SUELDO_BASE), '$999G999G999') AS "Sueldo Base",

    -- 8. Bono Fonasa (1% del sueldo si es FONASA)
    TO_CHAR(
        ROUND(
            CASE
                WHEN UPPER(I.NOMBRE_ISAPRE) = 'FONASA' THEN T.SUELDO_BASE * 0.01
                ELSE 0
            END
        ),
        '$99G999'
    ) AS "Bono Fonasa",

    -- 9. Bono Antigüedad (10% si <= 10 años, 15% si >= 11 años)
    TO_CHAR(
        ROUND(
            T.SUELDO_BASE *
            CASE
                WHEN TRUNC(MONTHS_BETWEEN(SYSDATE, T.FECING) / 12) <= 10 THEN 0.10
                ELSE 0.15
            END
        ),
        '$999G999G999'
    ) AS "Bono Antigüedad",

    -- 10. Nombre AFP
    INITCAP(A.NOMBRE_AFP) AS "Nombre AFP",

    -- 11. Estado Civil 
    INITCAP(EC.DESC_ESTCIVIL) AS "Estado Civil"

FROM
    TRABAJADOR T
INNER JOIN
    ISAPRE I ON (T.COD_ISAPRE = I.COD_ISAPRE)
INNER JOIN
    AFP A ON (T.COD_AFP = A.COD_AFP)
INNER JOIN
    EST_CIVIL ECIV ON (T.NUMRUT = ECIV.NUMRUT_T) -- Estado civil ACTIVO
INNER JOIN
    ESTADO_CIVIL EC ON (ECIV.ID_ESTCIVIL_EST = EC.ID_ESTCIVIL)
LEFT JOIN
    ASIGNACION_FAMILIAR AF ON (T.NUMRUT = AF.NUMRUT_T) -- LEFT JOIN para contar cargas

-- Restricción de Datos: Estado Civil ACTIVO 
WHERE
    ECIV.FECTER_ESTCIVIL IS NULL OR ECIV.FECTER_ESTCIVIL > SYSDATE

-- Agrupar por todos los campos individuales para que COUNT(AF.NUMRUT_CARGA) funcione
GROUP BY
    T.NUMRUT, T.DVRUT, T.NOMBRE, T.APPATERNO, T.FECING, I.NOMBRE_ISAPRE, T.SUELDO_BASE, A.NOMBRE_AFP, EC.DESC_ESTCIVIL

-- Ordenamiento por RUT ascendente
ORDER BY
    T.NUMRUT ASC;