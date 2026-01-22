-- Connect to FREEPDB1
-- Connect to FREEPDB1
-- ALTER SESSION SET CONTAINER = FREEPDB1;

-- Drop existing objects in correct order
DROP TABLE sister_cities CASCADE CONSTRAINTS;
DROP TABLE cities CASCADE CONSTRAINTS;
DROP TABLE countries CASCADE CONSTRAINTS;
DROP TABLE continents CASCADE CONSTRAINTS;
DROP TABLE borders CASCADE CONSTRAINTS;

DROP SEQUENCE sister_city_seq;
DROP SEQUENCE continent_seq;
DROP SEQUENCE country_seq;
DROP SEQUENCE city_seq;
DROP SEQUENCE border_seq;

CREATE TABLE continents (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL
);

CREATE TABLE countries (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    code VARCHAR2(5) NOT NULL,
    continent_id NUMBER,
    CONSTRAINT fk_continent FOREIGN KEY (continent_id) REFERENCES continents(id)
);

CREATE TABLE cities (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    population NUMBER NOT NULL,
    country_id NUMBER,
    capital NUMBER(1) DEFAULT 0,
    latitude NUMBER,
    longitude NUMBER,
    CONSTRAINT fk_country FOREIGN KEY (country_id) REFERENCES countries(id)
);

CREATE TABLE sister_cities (
    id NUMBER PRIMARY KEY,
    city_id1 NUMBER NOT NULL,
    city_id2 NUMBER NOT NULL,
    CONSTRAINT fk_city1 FOREIGN KEY (city_id1) REFERENCES cities(id),
    CONSTRAINT fk_city2 FOREIGN KEY (city_id2) REFERENCES cities(id),
    CONSTRAINT uk_sister_cities UNIQUE (city_id1, city_id2),
    CONSTRAINT chk_different_cities CHECK (city_id1 != city_id2)
);

CREATE TABLE borders (
                         id NUMBER PRIMARY KEY,
                         country_id NUMBER NOT NULL,
                         neighbor_id NUMBER NOT NULL,
                         CONSTRAINT fk_border_country FOREIGN KEY (country_id) REFERENCES countries(id),
                         CONSTRAINT fk_border_neighbor FOREIGN KEY (neighbor_id) REFERENCES countries(id),
                         CONSTRAINT uk_border UNIQUE (country_id, neighbor_id),
                         CONSTRAINT chk_different_countries CHECK (country_id != neighbor_id)
    );

/
CREATE SEQUENCE border_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE continent_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE country_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE city_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE sister_city_seq START WITH 1 INCREMENT BY 1;
/

CREATE OR REPLACE TRIGGER borders_trigger
BEFORE INSERT ON borders
FOR EACH ROW
BEGIN
SELECT border_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/
CREATE OR REPLACE TRIGGER continents_trigger
BEFORE INSERT ON continents
FOR EACH ROW
BEGIN
    SELECT continent_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

CREATE OR REPLACE TRIGGER countries_trigger
BEFORE INSERT ON countries
FOR EACH ROW
BEGIN
    SELECT country_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

CREATE OR REPLACE TRIGGER cities_trigger
BEFORE INSERT ON cities
FOR EACH ROW
BEGIN
    SELECT city_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

CREATE OR REPLACE TRIGGER sister_cities_trigger
BEFORE INSERT ON sister_cities
FOR EACH ROW
BEGIN
    SELECT sister_city_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/
INSERT INTO continents (name) VALUES
('Europe'),
('Asia'),
('Africa'),
('North America'),
('South America'),
('Australia'),
('Antarctica');

INSERT INTO countries (name, code, continent_id) VALUES
                                                     ('Albania', 'AL', 1),
                                                     ('Andorra', 'AD', 1),
                                                     ('Austria', 'AT', 1),
                                                     ('Belarus', 'BY', 1),
                                                     ('Belgium', 'BE', 1),
                                                     ('Bosnia and Herzegovina', 'BA', 1),
                                                     ('Bulgaria', 'BG', 1),
                                                     ('Croatia', 'HR', 1),
                                                     ('Czech Republic', 'CZ', 1),
                                                     ('Denmark', 'DK', 1),
                                                     ('Estonia', 'EE', 1),
                                                     ('Finland', 'FI', 1),
                                                     ('France', 'FR', 1),
                                                     ('Germany', 'DE', 1),
                                                     ('Greece', 'GR', 1),
                                                     ('Hungary', 'HU', 1),
                                                     ('Iceland', 'IS', 1),
                                                     ('Ireland', 'IE', 1),
                                                     ('Italy', 'IT', 1),
                                                     ('Kosovo', 'XK', 1),
                                                     ('Latvia', 'LV', 1),
                                                     ('Liechtenstein', 'LI', 1),
                                                     ('Lithuania', 'LT', 1),
                                                     ('Luxembourg', 'LU', 1),
                                                     ('Malta', 'MT', 1),
                                                     ('Moldova', 'MD', 1),
                                                     ('Monaco', 'MC', 1),
                                                     ('Montenegro', 'ME', 1),
                                                     ('Netherlands', 'NL', 1),
                                                     ('North Macedonia', 'MK', 1),
                                                     ('Norway', 'NO', 1),
                                                     ('Poland', 'PL', 1),
                                                     ('Portugal', 'PT', 1),
                                                     ('Romania', 'RO', 1),
                                                     ('Russia', 'RU', 1),
                                                     ('San Marino', 'SM', 1),
                                                     ('Serbia', 'RS', 1),
                                                     ('Slovakia', 'SK', 1),
                                                     ('Slovenia', 'SI', 1),
                                                     ('Spain', 'ES', 1),
                                                     ('Sweden', 'SE', 1),
                                                     ('Switzerland', 'CH', 1),
                                                     ('Ukraine', 'UA', 1),
                                                     ('United Kingdom', 'GB', 1),
                                                     ('Vatican City', 'VA', 1);

INSERT INTO borders (country_id, neighbor_id) VALUES
                                                  (1, 6), (1, 8), (1, 15), (1, 20),
                                                  (2, 13),
                                                  (3, 5), (3, 8), (3, 9), (3, 14), (3, 16), (3, 38), (3, 39),
                                                  (4, 16), (4, 32), (4, 35), (4, 43),
                                                  (5, 13), (5, 14),
                                                  (6, 28), (6, 37), (6, 30), (6, 8),
                                                  (7, 15), (7, 16), (7, 30), (7, 34), (7, 37),
                                                  (8, 39), (8, 30),
                                                  (9, 14), (9, 16), (9, 38),
                                                  (10, 14),
                                                  (11, 21), (11, 35),
                                                  (12, 41), (12, 35), (12, 11),
                                                  (13, 14), (13, 29), (13, 40), (13, 42), (13, 5), (13, 24), (13, 2),
                                                  (14, 29), (14, 42), (14, 38),
                                                  (15, 30),
                                                  (16, 38), (16, 32),
                                                  (17, 31),
                                                  (19, 36), (19, 39), (19, 42),
                                                  (20, 37),
                                                  (21, 23), (21, 35),
                                                  (22, 42),
                                                  (23, 32), (23, 43),
                                                  (24, 14),
                                                  (25, 19),
                                                  (26, 34), (26, 43),
                                                  (27, 13),
                                                  (28, 37),
                                                  (29, 42), (29, 5),
                                                  (30, 37),
                                                  (31, 41), (31, 35),
                                                  (32, 34), (32, 43),
                                                  (33, 40),
                                                  (34, 43),
                                                  (35, 43),
                                                  (37, 34),
                                                  (38, 39),
                                                  (39, 42),
                                                  (40, 44),
                                                  (41, 35);
INSERT INTO cities (name, population, country_id, capital, latitude, longitude) VALUES
                                                                                    ('Bucharest', 1800000, 34, 1, 44, 26),
                                                                                    ('Paris', 2200000, 13, 1, 48, 2),
                                                                                    ('Berlin', 3600000, 14, 1, 52, 13),
                                                                                    ('Madrid', 3200000, 40, 1, 40, -3),
                                                                                    ('Vienna', 1900000, 3, 1, 48, 16),
                                                                                    ('Rome', 2800000, 19, 1, 41, 12),
                                                                                    ('Warsaw', 1800000, 32, 1, 52, 21),
                                                                                    ('Budapest', 1750000, 16, 1, 47, 19),
                                                                                    ('Brussels', 1200000, 5, 1, 50, 4),
                                                                                    ('Sofia', 1300000, 7, 1, 42, 23);
commit;
exit;

