SELECT
	NAME,
	SUBSTRING(NAME, 0, (POSITION(' ' IN NAME))) AS FIRST_NAME,
	SUBSTRING(NAME, (POSITION(' ' IN NAME)+1) ) AS last_NAME
FROM
    USUARIOS


UPDATE USUARIOS
SET
	FIRST_NAME = SUBSTRING(NAME, 0, (POSITION(' ' IN NAME))),
	LAST_NAME = SUBSTRING(NAME, (POSITION(' ' IN NAME) + 1))

SELECT email,SUBSTRING(email, POSITION('@' IN email)+1) as domain FROM usuarioT

SELECT COUNT(*),COUNTRY FROM USUARIOT GROUP BY COUNTRY HAVING COUNT(*)>5 ORDER BY COUNT(*) DESC;
-- 1. Ver todos los registros


-- 2. Ver el registro cuyo id sea igual a 10


-- 3. Quiero todos los registros que cuyo primer nombre sea Jim (engañosa)


-- 4. Todos los registros cuyo segundo nombre es Alexander


-- 5. Cambiar el nombre del registro con id = 1, por tu nombre Ej:'Fernando Herrera'


-- 6. Borrar el último registro de la tabla

ALTER TABLE country ADD PRIMARY KEY (code);

ALTER TABLE country ADD CHECK (surfacearea>=0)

ALTER TABLE COUNTRY ADD CHECK(
	(CONTINENT = 'Asia'::text) OR
	(CONTINENT = 'South America'::text) OR
	(CONTINENT = 'North America'::text) OR
	(CONTINENT = 'Oceania'::text) OR
	(CONTINENT = 'Antarctica'::text) OR
	(CONTINENT = 'Africa'::text) OR
	(CONTINENT = 'Europe'::text) OR
	(CONTINENT = 'Central America'::text)
)


ALTER TABLE COUNTRY DROP CONSTRAINT "country_continent_check";


CREATE UNIQUE INDEX "unique_country_name" ON country(name)


ALTER TABLE city ADD CONSTRAINT fk_country_code FOREIGN KEY (countrycode) REFERENCES country(code)



--insertar en una tabla nueva desde una tabla ya creada
INSERT INTO
	CONTINENT (NAME)
SELECT DISTINCT
	CONTINENT
FROM
	COUNTRY
ORDER BY
	CONTINENT ASC

--Todos los datos de una tabla
INSERT INTO country_bk
SELECT * FROM country




SELECT
	A.NAME,
	A.CONTINENT,
	(
		SELECT
			"code"
		FROM
			CONTINENT B
		WHERE
			B.NAME = A.CONTINENT
	)
FROM
	COUNTRY A


UPDATE COUNTRY A SET CONTINENT =(
		SELECT
			"code"
		FROM
			CONTINENT B
		WHERE
			B.NAME = A.CONTINENT
	);






ALTER TABLE COUNTRY
ALTER COLUMN CONTINENT TYPE INT4 USING continent::integer





