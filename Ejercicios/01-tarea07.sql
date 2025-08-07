CREATE OR REPLACE FUNCTION country_region() RETURNS TABLE (
	ID CHARACTER(2),
	NAME VARCHAR(40),
	REGION VARCHAR(25)
) AS $$

BEGIN
RETURN QUERY
	SELECT country_id,country_name,region_name FROM countries INNER JOIN regions ON countries.region_id = regions.region_id;
END;

$$ LANGUAGE PLPGSQL;

select * from country_region();

--------------------------------------------------------------------
-- PROCEDIMIENTOS ALMACENADOS


CREATE OR REPLACE PROCEDURE insert_region_proc(int,varchar) as $$
BEGIN
	INSERT INTO regions(region_id,region_name) VALUES ($1, $2);
	ROLLBACK;
END;
$$ LANGUAGE PLPGSQL;

-- SE MANDA A LLAMAR EL PROCEDIMIENTO ALMACENADOS

CALL insert_region_proc(5,'Central America');



-----------------------------------------------------------
CREATE OR REPLACE PROCEDURE insert_region_proc(int,varchar) as $$
BEGIN
	INSERT INTO regions(region_id,region_name) VALUES ($1, $2);
    -- NOS MUESTRA QUE VALORES SE VAN A INSERTAR
	RAISE NOTICE 'VARIABLE 1: %, %',$1, $2;
    -- AL HACER EL ROLLBACK NO GUARDA LOS CAMBIOS
	-- ROLLBACK;
    COMMIT;
END;
$$ LANGUAGE PLPGSQL;



-----------------------------------------------------------------

-- ENCRIPTAR Y VERIFICAR CONTRASEÑAS

CREATE EXTENSION pgcrypto;

INSERT INTO
    USERS (username, password)
VALUES
    ('Patricio', crypt('123456', gen_salt('bf')));



SELECT
    *
FROM
    "USERS"
WHERE
    USERNAME = 'Patricio'
    AND PASSWORD = crypt('123456', password);



-- PROCEDIMIENTO ALMACENADO DE VERIFICACION DE CONTRASEÑAS
CREATE OR REPLACE PROCEDURE user_login(user_name VARCHAR, user_password VARCHAR) AS $$
DECLARE
	was_found BOOLEAN;
BEGIN

SELECT
    COUNT(*) INTO was_found
FROM
    "users"
WHERE
    username = user_name
    AND password = crypt(user_password, password);

	IF(was_found = false) THEN
		RAISE EXCEPTION 'Usuario y contraseña no son correctas';
	END IF;

	UPDATE "users" SET last_login = now() WHERE username = user_name;

	RAISE NOTICE 'Usuario encontrado %', was_found;

END;


$$ LANGUAGE PLPGSQL;

CALL user_login('Patricio','123456');














-- PROCEDIMIENTO ALMACENADO DE VERIFICACION DE CONTRASEÑAS
-- ACTUALIZAR TABLA SESSION_FAILED CUANDO NO EXISTE USUARIO
CREATE OR REPLACE PROCEDURE user_login(user_name VARCHAR, user_password VARCHAR) AS $$
DECLARE
	was_found BOOLEAN;
BEGIN

SELECT
    COUNT(*) INTO was_found
FROM
    "users"
WHERE
    username = user_name
    AND password = crypt(user_password, password);

	IF(was_found = false) THEN
		RAISE EXCEPTION 'Usuario y contraseña no son correctas';
		INSERT INTO session_failed(username,"when") VALUES (user_name, now());
		COMMIT;
	END IF;

	UPDATE "users" SET last_login = now() WHERE username = user_name;
    COMMIT;
	RAISE NOTICE 'Usuario encontrado %', was_found;

END;


$$ LANGUAGE PLPGSQL;








-----------------------------------------------------------------------

CALL USER_LOGIN ('Patricio', '123456');

-- CREA UN TRIGGER
CREATE OR REPLACE TRIGGER CREATE_SESSION_TRIGGER
AFTER
UPDATE ON "users" FOR EACH ROW
EXECUTE PROCEDURE CREATE_SESSION_LOG ();

-- CREA UNA FUNCION PARA EL DISPARADOR TRIGGER
CREATE OR REPLACE FUNCTION CREATE_SESSION_LOG () RETURNS TRIGGER AS $$
BEGIN
	INSERT INTO "session" (user_id,last_login) VALUES (NEW.id,now());
	RETURN NEW;
END;

$$ LANGUAGE PLPGSQL;



-------------------------------------------------------------------------
-- CREAR UN TRIGGER CON UN WHEN
-- CREA UN TRIGGER
CREATE OR REPLACE TRIGGER CREATE_SESSION_TRIGGER
AFTER
UPDATE ON "users" FOR EACH ROW
WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login)
EXECUTE PROCEDURE CREATE_SESSION_LOG ();