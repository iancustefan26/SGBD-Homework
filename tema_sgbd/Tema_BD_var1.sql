
DROP PROCEDURE create_table;
/
DROP TYPE varchar2_matrix;
/
DROP TYPE varchar2_array;
/
DROP TYPE number_array;
/
CREATE OR REPLACE TYPE varchar2_array IS TABLE OF VARCHAR2(5000);
/
CREATE OR REPLACE TYPE varchar2_matrix IS TABLE OF varchar2_array;
/
CREATE OR REPLACE TYPE number_array IS TABLE OF NUMBER;
/
CREATE OR REPLACE PROCEDURE create_table(
    p_table_name IN VARCHAR2,
    p_column_names IN varchar2_array,
    p_column_types IN varchar2_array,
    p_types_length IN number_array,
    p_column_constraints IN varchar2_array,
    v_fisier in UTL_FILE.FILE_TYPE
)
AS
BEGIN
    -- DBMS_OUTPUT.PUT_LINE(
    --     CHR(10) || 'CREATE TABLE '|| p_table_name || '('
    -- );
    UTL_FILE.PUT_LINE(v_fisier, CHR(10) || 'CREATE TABLE '|| p_table_name || '(');
    FOR i IN p_column_names.first..p_column_names.last LOOP
    --   DBMS_OUTPUT.PUT_LINE(
    --     '   ' || p_column_names(i) || ' ' || p_column_types(i) || ' ' || p_column_constraints(i) || ','
    --   );
        UTL_FILE.PUT(v_fisier,
         '   ' 
         || p_column_names(i) || ' ' 
         || p_column_types(i)
         );
         IF p_types_length(i) <> 0 THEN
            UTL_FILE.PUT(v_fisier, '(' || p_types_length(i) || ')');
         END IF;
         UTL_FILE.PUT(v_fisier,
            ' ' || p_column_constraints(i)
         );
         IF i = p_column_names.last THEN
            UTL_FILE.PUT_LINE(v_fisier, '');
        ELSE UTL_FILE.PUT_LINE(v_fisier, ',');
        END IF;
    END LOOP;
    -- DBMS_OUTPUT.PUT_LINE(');' || CHR(10) || '/');
    UTL_FILE.PUT_LINE(v_fisier, ');' || CHR(10) || '/');
END;

/

CREATE OR REPLACE PROCEDURE create_object_source(
    p_code_lines IN varchar2_array,
    v_fisier in UTL_FILE.FILE_TYPE
)
AS
BEGIN
    -- DBMS_OUTPUT.PUT_LINE(
    --     'CREATE OR REPLACE '
    -- );
    UTL_FILE.PUT_LINE(v_fisier, 'CREATE OR REPLACE ');
    FOR i IN p_code_lines.first..p_code_lines.last LOOP
        -- DBMS_OUTPUT.PUT(p_code_lines(i));
        UTL_FILE.PUTF(v_fisier, p_code_lines(i));
    END LOOP;
    -- DBMS_OUTPUT.PUT_LINE(CHR(10) || '/');
    UTL_FILE.PUT_LINE(v_fisier, '/');
END;

/
CREATE OR REPLACE PROCEDURE create_view(
    name VARCHAR2,
    p_comanda_select VARCHAR2,
    v_fisier in UTL_FILE.FILE_TYPE
)
AS
BEGIN
    -- DBMS_OUTPUT.PUT_LINE(
    --     'CREATE OR REPLACE VIEW ' || name || ' AS ' || p_comanda_select || ';'
    -- );
    -- DBMS_OUTPUT.PUT_LINE(CHR(10) || '/');
    UTL_FILE.PUT_LINE(v_fisier, 'CREATE OR REPLACE VIEW ' || name || ' AS ' || p_comanda_select || ';');
    UTL_FILE.PUT_LINE(v_fisier, CHR(10) || '/');
END;
/

/
CREATE OR REPLACE PROCEDURE create_object_sources(v_fisier in UTL_FILE.FILE_TYPE) -- triggers, procedures, functions, types, objects
AS
    v_code varchar2_array;
BEGIN
    FOR obj IN (SELECT DISTINCT NAME, TYPE FROM USER_SOURCE) LOOP
        SELECT TEXT BULK COLLECT INTO v_code FROM USER_SOURCE WHERE name = obj.name AND type = obj.type;
        create_object_source(v_code, v_fisier);
    END LOOP;
END;
/
CREATE OR REPLACE PROCEDURE create_views(v_fisier in UTL_FILE.FILE_TYPE) 
AS
BEGIN
    FOR v IN (SELECT VIEW_NAME, TEXT FROM USER_VIEWS) LOOP
        create_view(
            v.VIEW_NAME,
            V.TEXT,
            v_fisier
        );
    END LOOP;
END;
/

CREATE OR REPLACE PROCEDURE insert_table(
    p_table_name IN VARCHAR2,
    p_values IN varchar2_array,
    p_value_types IN varchar2_array,
    v_fisier in UTL_FILE.FILE_TYPE
)   
AS
BEGIN
    UTL_FILE.PUT_LINE(v_fisier, 'INSERT INTO '|| p_table_name || ' VALUES(');
    FOR i IN p_values.first..p_values.last LOOP
        IF p_value_types(i) LIKE '%CHAR%' THEN
            UTL_FILE.PUT(v_fisier, '''' || p_values(i) || '''');
        ELSE 
            UTL_FILE.PUT(v_fisier, 'CAST(''' || p_values(i) || ''' AS ' || p_value_types(i) || ')');
        END IF;
        IF i = p_values.last THEN
            UTL_FILE.PUT_LINE(v_fisier, CHR(10) || ');');
        ELSE UTL_FILE.PUT_LINE(v_fisier, ',');
        END IF;
    END LOOP;
    UTL_FILE.PUT_LINE(v_fisier, '/');
END;

/

CREATE OR REPLACE PROCEDURE create_tables(v_fisier in UTL_FILE.FILE_TYPE) -- tables
AS
    v_table_name VARCHAR2(512);
    v_column_types varchar2_array;
    v_column_names varchar2_array;
    v_column_constraints varchar2_array;
    v_types_length number_array;
    v_constraint_number NUMBER := 0;
    v_null_constraint varchar2(2) := '';
    v_length NUMBER;
    v_values varchar2_array;
    v_cursor_id     INTEGER;
    v_ok            INTEGER;
    v_col_cnt       INTEGER;
    v_desc_tab      DBMS_SQL.DESC_TAB2;
    v_val           VARCHAR2(4000);
BEGIN
    FOR i IN (SELECT table_name FROM USER_TABLES) LOOP
        SELECT COLUMN_NAME BULK COLLECT INTO v_column_names FROM USER_TAB_COLUMNS WHERE TABLE_NAME LIKE '%'||i.table_name||'%';
        SELECT DATA_TYPE BULK COLLECT INTO v_column_types FROM USER_TAB_COLUMNS WHERE TABLE_NAME LIKE '%'||i.table_name||'%';
        v_column_constraints := varchar2_array();
        v_types_length := number_array();
        v_column_constraints.extend(v_column_names.COUNT);
        v_types_length.extend(v_column_names.COUNT);
        FOR j IN v_column_names.first..v_column_names.last LOOP
            v_column_constraints(j) := '';
            v_types_length(j) := 0;
            -- not null constraint
             SELECT DISTINCT NULLABLE
             INTO v_null_constraint
            FROM USER_TAB_COLUMNS
             WHERE COLUMN_NAME = v_column_names(j)
                AND TABLE_NAME = i.table_name;
            IF v_null_constraint = 'N' THEN
                v_column_constraints(j) := 'NOT NULL';
            END IF;
            -----------
            -- char column length decl
            SELECT CHAR_COL_DECL_LENGTH INTO v_length FROM USER_TAB_COLUMNS 
                WHERE COLUMN_NAME = v_column_names(j)
                AND TABLE_NAME = i.table_name;
            IF v_length IS NOT NULL THEN
                v_types_length(j) := v_length;
            END IF;
            ------
        END LOOP;
        create_table(
            i.table_name,
            v_column_names,
            v_column_types,
            v_types_length,
            v_column_constraints,
            v_fisier
        );
        v_cursor_id := DBMS_SQL.OPEN_CURSOR;
    DBMS_SQL.PARSE(v_cursor_id, 'SELECT * FROM ' || i.table_name, DBMS_SQL.NATIVE);

    -- Describe columns
    DBMS_SQL.DESCRIBE_COLUMNS2(v_cursor_id, v_col_cnt, v_desc_tab);

    -- Define all columns as VARCHAR2
    FOR j IN v_column_names.first..v_column_names.last LOOP
        DBMS_SQL.DEFINE_COLUMN(v_cursor_id, j, v_val, 4000);
    END LOOP;

    -- Execute the statement
    v_ok := DBMS_SQL.EXECUTE(v_cursor_id);
    -- Fetch each row
    WHILE DBMS_SQL.FETCH_ROWS(v_cursor_id) > 0 LOOP
        v_values := varchar2_array();
        v_values.extend(v_column_names.count);
        FOR j IN v_column_names.first..v_column_names.last LOOP
            DBMS_SQL.COLUMN_VALUE(v_cursor_id, j, v_val);
            v_values(j) := v_val;
        END LOOP;

        -- Call your procedure with dynamic values
        insert_table(
            i.table_name,
            v_values,
            v_column_types,  -- You need to build this elsewhere
            v_fisier
        );

    END LOOP;

    -- Close the cursor
    DBMS_SQL.CLOSE_CURSOR(v_cursor_id);

        -- FOR table_row IN (SELECT * FROM i.table_name) LOOP
        --     v_values := varchar2_array();
        --     FOR j IN table_row.first..table_row.last LOOP
        --         v_values(j) := CAST(table_row(j) as VARCHAR2);
        --     END LOOP;
        --     insert_table(
        --         i.table_name,
        --         v_values,
        --         v_column_types,
        --         v_fisier
        --     );
        -- END LOOP;
    END LOOP;
END;

-- FOR j IN v_column_names.first..v_column_names.last LOOP
--             SELECT DISTINCT NULLABLE INTO v_null_constraint FROM USER_TAB_COLUMNS WHERE COLUMN_NAME LIKE '%'||v_column_names(j)||'%' AND TABLE_NAME LIKE LIKE '%'||i.table_name||'%';
--             IF v_null_constraint LIKE '%N%' THEN
--                 v_column_constraints.extend();
--                 v_column_constraints(v_constraint_number) := 'NOT NULL';
--                 v_constraint_number := v_constraint_number + 1;
--             END IF;
--         END LOOP;

/  
-- CREATE OR REPLACE DIRECTORY TEMA_SGBD as '/opt/oracle/tema_sgbd';

-- DECLARE
--   v_fisier UTL_FILE.FILE_TYPE;
-- BEGIN
--   v_fisier:=UTL_FILE.FOPEN('TEMA_SGBD','myfile.txt','W');
--   UTL_FILE.PUTF(v_fisier,'abcdefg');
--   UTL_FILE.FCLOSE(v_fisier);
-- END;

DECLARE
  v_fisier UTL_FILE.FILE_TYPE;
BEGIN
  v_fisier:=UTL_FILE.FOPEN('TEMA_SGBD','db_deep_copy.sql','W');
  create_tables(v_fisier); --tables + populate
  create_views(v_fisier); -- views
  create_object_sources(v_fisier); -- triggers, procedures, functions, types, objects, packages
  UTL_FILE.FCLOSE(v_fisier);
END;

-- DECLARE
--     v_select VARCHAR2(32767);
-- BEGIN
--     SELECT TEXT INTO v_select FROM USER_VIEWS WHERE VIEW_NAME LIKE '%BURS%';
--     create_view('BURSIERI_FRUNTASI', v_select);
-- END;

-- DECLARE
--     v_code varchar2_array;
-- BEGIN
--     SELECT TEXT BULK COLLECT INTO v_code FROM USER_SOURCE WHERE name like '%CREATE_TABLE%';
--     create_object_source(v_code );
-- END;

-- BEGIN
--     create_table(
--         'STUDENT',
--         3,
--         v_varchar2_array('id', 'nume', 'prenume'),
--         v_varchar2_array('NUMBER', 'VARCHAR2(256)', 'VARCHAR2(256)'),
--         v_varchar2_array(
--             'PRIMARY KEY NOT NULL',
--             'NOT NULL',
--             'NOT NULL DEFAULT 0'
--         )
--     );
-- END;
--   SELECT * FROM USER_SOURCE;
--   SELECT * FROM USER_DEPENDENCIES;
--   SELECT * FROM USER_TABLES;
--   SELECT * FROM USER_TAB_COLUMNS;
--       SELECT * from dict_columns where table_name like '%USER%TAB%COLUMNS' and column_name like '%DECL%';