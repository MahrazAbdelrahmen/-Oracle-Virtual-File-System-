----------------------------- DATA DEFINITION---------------------------------
CREATE OR REPLACE TYPE FileRefs AS TABLE OF NUMBER;

CREATE OR REPLACE TYPE FileType AS OBJECT (
    id NUMBER,
    name VARCHAR2(255),
    parent_id REF FileType,
    is_directory CHAR(1),
    file_size NUMBER,
    file_content CLOB,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    symbolic_links SYS.ODCIVARCHAR2LIST,
    children FileRefs,


    mime_type_id NUMBER,
    thumbnail BLOB,
    preview_text CLOB
);


CREATE SEQUENCE mime_type_id_seq
START WITH 1
INCREMENT BY 1;


CREATE TABLE MimeTypes (
    mime_type_id NUMBER DEFAULT mime_type_id_seq.NEXTVAL PRIMARY KEY,
    mime_type VARCHAR2(100) NOT NULL UNIQUE,
    file_category VARCHAR2(50),
    description VARCHAR2(255)
);


CREATE TABLE Files OF FileType (
    CONSTRAINT pk_files PRIMARY KEY (id),
    CONSTRAINT chk_is_directory CHECK (is_directory IN ('Y', 'N')),
    CONSTRAINT fk_mime_type FOREIGN KEY (mime_type_id) REFERENCES MimeTypes(mime_type_id),
    CONSTRAINT chk_size_directory CHECK (
        (is_directory = 'N' AND file_size IS NOT NULL) OR
        (is_directory = 'Y' AND file_size IS NULL)
    ),
    SCOPE FOR (parent_id) IS Files
) OBJECT IDENTIFIER IS PRIMARY KEY
NESTED TABLE children STORE AS file_children_table;


CREATE OR REPLACE TYPE FileInfo AS OBJECT (
    id NUMBER,
    name VARCHAR2(255),
    is_directory CHAR(1),
    file_size NUMBER
);

CREATE OR REPLACE TYPE FileInfoList AS TABLE OF FileInfo;



-- Inserting a Root Directory (id will be automatically generated)
INSERT INTO Files (
    id,
    name,
    parent_id,
    is_directory,
    file_size,
    file_content,
    created_at,
    updated_at,
    symbolic_links,
    children,
    mime_type_id,
    thumbnail,
    preview_text
)
VALUES (
    1, -- Automatically generates a new ID
    'root',            -- Name of the root directory
    NULL,              -- Root directory has no parent
    'Y',               -- Mark it as a directory
    NULL,              -- No file size for directories
    NULL,              -- No file content for directories
    CURRENT_TIMESTAMP, -- Created at current timestamp
    CURRENT_TIMESTAMP, -- Updated at current timestamp
    NULL,              -- No symbolic links for the root directory
    FileRefs(),       -- No children initially
    NULL,              -- No mime type for a directory
    NULL,              -- No thumbnail for the directory
    NULL               -- No preview text for the directory
);



------ FILE INDEX
CREATE INDEX idx_files_parent_id ON Files(parent_id);
CREATE INDEX idx_files_name ON Files(name);



INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('image/jpeg', 'Image', 'JPEG Image');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('image/png', 'Image', 'PNG Image');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('image/gif', 'Image', 'GIF Image');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('image/bmp', 'Image', 'Bitmap Image');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('image/svg+xml', 'Image', 'SVG Image');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/pdf', 'Document', 'PDF Document');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/msword', 'Document', 'Microsoft Word Document');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'Document', 'Microsoft Word Document (OpenXML)');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/vnd.ms-excel', 'Document', 'Microsoft Excel Spreadsheet');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'Document', 'Microsoft Excel Spreadsheet (OpenXML)');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/zip', 'Archive', 'ZIP Archive');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/x-tar', 'Archive', 'TAR Archive');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/gzip', 'Archive', 'GZIP Archive');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('audio/mpeg', 'Audio', 'MP3 Audio');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('audio/wav', 'Audio', 'WAV Audio');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('audio/ogg', 'Audio', 'OGG Audio');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('audio/flac', 'Audio', 'FLAC Audio');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('video/mp4', 'Video', 'MP4 Video');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('video/mkv', 'Video', 'Matroska Video');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('text/plain-txt', 'Text', 'Plain Text File');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('text/html', 'Text', 'HTML File');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('text/css', 'Text', 'CSS Stylesheet');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/json', 'Data', 'JSON File');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/bin', 'Binary', 'Binary File');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/xml', 'Data', 'XML File');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('text/markdown', 'Text', 'Markdown File');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/x-sh', 'Executable', 'Shell Script');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/x-sh', 'Executable', 'Shell Script');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/x-python', 'Executable', 'Python Script');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/x-java', 'Executable', 'Java Source File');
INSERT INTO MimeTypes (mime_type, file_category, description) VALUES ('application/x-c', 'Executable', 'C Source File');




---------------------------USERS AND GROUPS--------------------------------------
CREATE OR REPLACE TYPE UserIDList AS VARRAY(10) OF NUMBER;

CREATE OR REPLACE TYPE GroupsIDList AS VARRAY(10) OF NUMBER;

CREATE TABLE Users (
    user_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    username VARCHAR2(255) NOT NULL UNIQUE,
    password_hash VARCHAR2(255) NOT NULL,
    user_groups GroupsIDList
);

CREATE TABLE Groups (
    group_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    group_name VARCHAR2(255) NOT NULL UNIQUE,
    users UserIDList
);

-- Creating a Default user
INSERT INTO Users (username, password_hash, user_groups)
VALUES ('default_user', 'default_hash_value', GroupsIDList(1));

-- Creating a Default Group
INSERT INTO Groups (group_name, users)
VALUES ('default_group', UserIDList(1));





--------------------------------------------------------------------------------
CREATE TABLE Permissions (
    permission_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    entity_type VARCHAR2(10) CHECK (entity_type IN ('FILE', 'DIR')),
    entity_id NUMBER NOT NULL, -- Links to a file or directory in Files
    owner_id NUMBER NOT NULL, -- Links to a user
    group_id NUMBER NOT NULL, -- Links to a group
    permissions VARCHAR2(9) NOT NULL CHECK (REGEXP_LIKE(permissions, '^[rwx-]{9}$')),
    FOREIGN KEY (entity_id) REFERENCES Files(id) ON DELETE CASCADE,
    FOREIGN KEY (owner_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (group_id) REFERENCES Groups(group_id) ON DELETE CASCADE
);


CREATE TABLE FileAccessAudit (
    audit_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    user_id NUMBER,
    file_id NUMBER,
    action_type CHAR(1) CHECK (action_type IN ('C', 'M', 'D')), -- 'C' = Create, 'M' = Modify, 'D' = Delete
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-----------------------------END DATA DEFINITION---------------------------------


--------------------------------------Sequences----------------------------------

CREATE SEQUENCE Files_SEQ
START WITH 2
INCREMENT BY 1
CACHE 20;

CREATE SEQUENCE Users_SEQ
START WITH 2
INCREMENT BY 1
NOCACHE
NOCYCLE;

CREATE SEQUENCE Groups_SEQ
START WITH 2
INCREMENT BY 1
NOCACHE
NOCYCLE;
--------------------------------------------------------------------------------




----------------------------- Start Triggers------------------------------------


----Triggers For Files:



-- Trigger: Automatically update timestamps
CREATE OR REPLACE TRIGGER trg_update_timestamp
BEFORE UPDATE ON Files
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/


--Trigger: Add Default Permission When Insert

CREATE OR REPLACE TRIGGER trg_default_permissions
AFTER INSERT ON Files
FOR EACH ROW
DECLARE
    v_user_id NUMBER := 1;  --  The default user has user_id = 1
    v_group_id NUMBER := 1;  -- The default group has group_id = 1
BEGIN
    INSERT INTO Permissions (entity_type, entity_id, owner_id, group_id, permissions)
    VALUES (
        CASE WHEN :NEW.is_directory = 'Y' THEN 'DIR' ELSE 'FILE' END, -- Entity type (FILE or DIR)
        :NEW.id,
        v_user_id,
        v_group_id,
        'rw-r--r--'
    );
END;
/


---Trigger: To Ensure That the name of the fime is unique
CREATE OR REPLACE TRIGGER trg_unique_name_per_dir
BEFORE INSERT OR UPDATE ON Files
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM Files
    WHERE parent_id = :NEW.parent_id AND name = :NEW.name AND id != :NEW.id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Duplicate file or directory name in the same parent directory'); -- THE CODE OF ERROR MEANS PROBABLY NOTHING, IT IS JUST USER DEFINED
    END IF;
END;
/


---Trigger: To enfore that every file has a parent and ensure that every file / DIR has a parent
CREATE OR REPLACE TRIGGER trg_enforce_parent_directory
BEFORE INSERT ON Files
FOR EACH ROW
DECLARE
    v_parent_is_directory CHAR(1);
BEGIN

    IF :NEW.parent_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20012, 'Every file or directory must have a parent.');
    END IF;

    SELECT is_directory
    INTO v_parent_is_directory
    FROM FILES
    WHERE id = DEREF(:NEW.parent_id).id;

    IF v_parent_is_directory = 'N' THEN
        RAISE_APPLICATION_ERROR(-20011, 'A file cannot contain another file/dir.');
    END IF;
END;
/








------Triggers: File Audit

CREATE OR REPLACE TRIGGER trg_file_insert_audit
AFTER INSERT ON Files
FOR EACH ROW
DECLARE
BEGIN
    INSERT INTO FileAccessAudit (user_id, file_id, action_type, action_timestamp)
    VALUES (1, :NEW.id, 'C', CURRENT_TIMESTAMP); -- 'C' for Create
END;
/

CREATE OR REPLACE TRIGGER trg_file_update_audit
AFTER UPDATE ON Files
FOR EACH ROW
DECLARE
BEGIN
    INSERT INTO FileAccessAudit (user_id, file_id, action_type, action_timestamp)
    VALUES (1, :NEW.id, 'M', CURRENT_TIMESTAMP); -- 'M' for Modify
END;
/

CREATE OR REPLACE TRIGGER trg_file_delete_audit
AFTER DELETE ON Files
FOR EACH ROW
DECLARE
BEGIN
    INSERT INTO FileAccessAudit (user_id, file_id, action_type, action_timestamp)
    VALUES (1, :OLD.id, 'D', CURRENT_TIMESTAMP); -- 'D' for Delete
END;
/


CREATE OR REPLACE TRIGGER trg_permission_audit
AFTER UPDATE ON Permissions
FOR EACH ROW
DECLARE
BEGIN
    INSERT INTO FileAccessAudit (user_id, file_id, action_type, action_timestamp)
    VALUES (USER, :NEW.entity_id, 'M', CURRENT_TIMESTAMP); -- 'M' for Modify (permissions change)
END;
/


---Users/Groups Trigger

CREATE OR REPLACE TRIGGER trg_password_complexity
BEFORE INSERT OR UPDATE ON Users
FOR EACH ROW
BEGIN
    IF LENGTH(:NEW.password_hash) < 8 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Password must be at least 8 characters long');
    END IF;

    IF REGEXP_LIKE(:NEW.password_hash, '[A-Z]') = FALSE THEN
        RAISE_APPLICATION_ERROR(-20006, 'Password must contain at least one uppercase letter');
    END IF;

    IF REGEXP_LIKE(:NEW.password_hash, '[a-z]') = FALSE THEN
        RAISE_APPLICATION_ERROR(-20007, 'Password must contain at least one lowercase letter');
    END IF;

    IF REGEXP_LIKE(:NEW.password_hash, '\d') = FALSE THEN
        RAISE_APPLICATION_ERROR(-20008, 'Password must contain at least one digit');
    END IF;

    IF REGEXP_LIKE(:NEW.password_hash, '[!@#$%^&*(),.?":{}|<>]') = FALSE THEN
        RAISE_APPLICATION_ERROR(-20009, 'Password must contain at least one special character');
    END IF;

END;
/



CREATE OR REPLACE TRIGGER trg_limit_users_per_group
BEFORE INSERT OR UPDATE ON Groups
FOR EACH ROW
DECLARE
    v_user_count NUMBER;
    v_user_id NUMBER;
BEGIN
    IF :NEW.users IS NOT NULL THEN
        v_user_count := :NEW.users.COUNT;
    ELSE
        v_user_count := 0;
    END IF;

    IF v_user_count > 10 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Group already has the maximum number of users (10)');
    END IF;

    IF :NEW.users IS NOT NULL AND v_user_count > 1 THEN
        FOR i IN 1 .. v_user_count LOOP
            v_user_id := :NEW.users(i);  -- Get the user ID

            FOR j IN i+1 .. v_user_count LOOP
                IF :NEW.users(j) = v_user_id THEN
                    RAISE_APPLICATION_ERROR(-20002, 'Duplicate user in the same group');
                END IF;
            END LOOP;
        END LOOP;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_limit_groups_per_user
BEFORE INSERT OR UPDATE ON Users
FOR EACH ROW
DECLARE
    v_group_count NUMBER;
    v_group_id NUMBER;
BEGIN
    IF :NEW.user_groups IS NOT NULL THEN
        v_group_count := :NEW.user_groups.COUNT;
    ELSE
        v_group_count := 0;
    END IF;

    IF v_group_count >= 10 THEN
        RAISE_APPLICATION_ERROR(-20003, 'User is already assigned to the maximum number of groups (10)');
    END IF;

    IF :NEW.user_groups IS NOT NULL AND v_group_count > 1 THEN
        FOR i IN 1 .. v_group_count LOOP
            v_group_id := :NEW.user_groups(i);

            FOR j IN i+1 .. v_group_count LOOP
                IF :NEW.user_groups(j) = v_group_id THEN
                    RAISE_APPLICATION_ERROR(-20004, 'Duplicate group assignment for the user');
                END IF;
            END LOOP;
        END LOOP;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_prevent_group_deletion
BEFORE DELETE ON Groups
FOR EACH ROW
DECLARE
    v_user_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_user_count
    FROM Users
    WHERE :OLD.group_id IN (SELECT COLUMN_VALUE FROM TABLE(:OLD.users));

    IF v_user_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'Group cannot be deleted as it has users associated with it.');
    END IF;
END;
/



------------------------------------FUNCTIONS/PROCS-----------------------------


CREATE OR REPLACE FUNCTION parse_permissions_numeric(perm_str IN VARCHAR2)
RETURN SYS.ODCIVARCHAR2LIST
IS
    result SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();

    FUNCTION perm_to_num(perm_part IN VARCHAR2) RETURN NUMBER IS
    BEGIN
        RETURN (CASE WHEN SUBSTR(perm_part, 1, 1) = 'r' THEN 4 ELSE 0 END +
                CASE WHEN SUBSTR(perm_part, 2, 1) = 'w' THEN 2 ELSE 0 END +
                CASE WHEN SUBSTR(perm_part, 3, 1) = 'x' THEN 1 ELSE 0 END);
    END;

BEGIN

    result.EXTEND(3);
    result(1) := 'Owner: ' || perm_to_num(SUBSTR(perm_str, 1, 3));
    result(2) := 'Group: ' || perm_to_num(SUBSTR(perm_str, 4, 3));
    result(3) := 'Others: ' || perm_to_num(SUBSTR(perm_str, 7, 3));

    RETURN result;
END;
/

CREATE OR REPLACE PROCEDURE grant_permissions(
    p_entity_type IN VARCHAR2,
    p_entity_id IN NUMBER,
    p_user_id IN NUMBER,
    p_group_id IN NUMBER,
    p_permissions IN VARCHAR2
) IS
BEGIN
    INSERT INTO Permissions (entity_type, entity_id, owner_id, group_id, permissions)
    VALUES (p_entity_type, p_entity_id, p_user_id, p_group_id, p_permissions);
    COMMIT;
END grant_permissions;
/


CREATE OR REPLACE FUNCTION ls_l(p_file_id IN NUMBER)
RETURN VARCHAR2 IS
    v_permissions VARCHAR2(9);
BEGIN
    SELECT permissions
    INTO v_permissions
    FROM Permissions
    WHERE entity_id = p_file_id AND entity_type = 'FILE'; -- Assuming 'FILE' entity type

    RETURN v_permissions;
END ls_l;
/


CREATE OR REPLACE PROCEDURE ln_proc(
    p_source_id IN NUMBER,      -- ID of the source file being linked
    p_target_name IN VARCHAR2,  -- Name of the symlink
    p_parent_id IN NUMBER       -- ID of the parent directory where symlink is created
) IS
    v_parent_ref REF FileType; -- Parent directory reference
    v_symbolic_links SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST(); -- List of symbolic links
BEGIN
    DECLARE
        v_is_directory CHAR(1);
    BEGIN
        SELECT is_directory
        INTO v_is_directory
        FROM Files
        WHERE id = p_source_id;
        IF v_is_directory = 'Y' THEN
            RAISE_APPLICATION_ERROR(-20001, 'Cannot create symlink for a directory.');
        END IF;
    END;

    SELECT REF(f)
    INTO v_parent_ref
    FROM Files f
    WHERE id = p_parent_id;
    v_symbolic_links.EXTEND(1);
    v_symbolic_links(1) := TO_CHAR(p_source_id); -- converting source ID to VARCHAR2 for the list
    DBMS_OUTPUT.PUT_LINE('Root directory not found.');
    INSERT INTO Files (id, name, parent_id, is_directory, symbolic_links, file_size)
    VALUES (
        Files_SEQ.NEXTVAL,        -- New ID for the symlink
        p_target_name,            -- Name of the symlink
        v_parent_ref,             -- Reference to the parent directory
        'N',                      -- Not a directory
        v_symbolic_links,         -- Nested table of symbolic links
        0
    );

    -- Commit
    COMMIT;
END ln_proc;
/

CREATE OR REPLACE PROCEDURE mv(
    p_file_id IN NUMBER,
    p_target_parent_id IN NUMBER
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_target_ref REF FileType;
BEGIN
    SELECT REF(f) INTO v_target_ref
    FROM Files f
    WHERE id = p_target_parent_id;

    UPDATE Files
    SET parent_id = v_target_ref
    WHERE id = p_file_id;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END mv;

CREATE OR REPLACE PROCEDURE cp(p_file_id IN NUMBER, p_target_parent_id IN NUMBER) IS
    v_target_ref REF FileType;
    v_file FileType;
BEGIN
    SELECT REF(f) INTO v_target_ref
    FROM Files f
    WHERE id = p_target_parent_id;

    SELECT VALUE(f) INTO v_file
    FROM Files f
    WHERE id = p_file_id;

    INSERT INTO Files (id, name, parent_id, is_directory, file_size, file_content)
    VALUES (
        Files_SEQ.NEXTVAL,
        v_file.name,
        v_target_ref,
        v_file.is_directory,
        v_file.file_size,
        v_file.file_content
    );

    COMMIT;
END cp;


---Resolving a symlink in recursive manner

CREATE OR REPLACE FUNCTION resolve_symlink(p_file_id IN NUMBER)
RETURN NUMBER IS
    v_target_id NUMBER;
    v_links SYS.ODCIVARCHAR2LIST;
BEGIN
    SELECT symbolic_links INTO v_links
    FROM Files
    WHERE id = p_file_id;

    IF v_links IS NULL OR v_links.COUNT = 0 THEN
        RETURN p_file_id; -- Not a symlink
    END IF;

    v_target_id := TO_NUMBER(v_links(1));

    RETURN resolve_symlink(v_target_id);
END resolve_symlink;


-- Function to Detect MIME Type
CREATE OR REPLACE FUNCTION detect_mime_type(
    p_file_name IN VARCHAR2
) RETURN NUMBER IS
    v_extension VARCHAR2(10);
    v_mime_type_id NUMBER;
BEGIN
    v_extension := LOWER(SUBSTR(p_file_name, INSTR(p_file_name, '.', -1) + 1));

    IF v_extension IS NULL OR v_extension = '' THEN
        RETURN NULL;
    END IF;

    BEGIN
        SELECT mime_type_id INTO v_mime_type_id
        FROM MimeTypes
        WHERE LOWER(mime_type) LIKE '%' || v_extension || '%'
        AND ROWNUM = 1;

        RETURN v_mime_type_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
        WHEN OTHERS THEN
            RETURN NULL;
    END;
END detect_mime_type;
/


-- Trigger to Automatically Set MIME Type on File Insert
CREATE OR REPLACE TRIGGER trg_set_mime_type
BEFORE INSERT OR UPDATE ON Files
FOR EACH ROW
DECLARE
    v_mime_type_id NUMBER;
BEGIN
    IF :NEW.is_directory = 'N' THEN
        v_mime_type_id := detect_mime_type(:NEW.name);

        IF v_mime_type_id IS NOT NULL THEN
            :NEW.mime_type_id := v_mime_type_id;
        ELSE
            DBMS_OUTPUT.PUT_LINE('No MIME type found for file: ' || :NEW.name);
        END IF;
    END IF;
END;
/


CREATE OR REPLACE FUNCTION get_file_dir_id(path IN VARCHAR2) RETURN NUMBER IS
    local_path VARCHAR2(4000);
    path_parts SYS.ODCIVARCHAR2LIST;
    current_parent REF FileType;
    current_id NUMBER;
    part_name VARCHAR2(255);
BEGIN
    local_path := path;

    -- removing trailing slash if present
    IF SUBSTR(local_path, -1) = '/' THEN
        local_path := SUBSTR(local_path, 1, LENGTH(local_path) - 1);
    END IF;

    -- we split the input path by '/' and store it in the list path_parts
    SELECT REGEXP_SUBSTR(local_path, '[^/]+', 1, LEVEL)
    BULK COLLECT INTO path_parts
    FROM DUAL
    CONNECT BY REGEXP_SUBSTR(local_path, '[^/]+', 1, LEVEL) IS NOT NULL;

    -- due to the limited system, at this point everything must start with root, maybe there is a global var to define $PWD ( we can use a package var, or a special table with triggers to make the process auto)
    IF path_parts(1) != 'root' THEN
        RAISE_APPLICATION_ERROR(-20003, 'Path must start with /root');
    END IF;

    -- ABSOLUTE PATH
    SELECT REF(f), f.id
    INTO current_parent, current_id
    FROM Files f
    WHERE f.name = 'root' AND f.parent_id IS NULL;

    -- looping around the path
    FOR i IN 2 .. path_parts.COUNT LOOP
        part_name := path_parts(i);
        SELECT REF(f), f.id
        INTO current_parent, current_id
        FROM Files f
        WHERE f.name = part_name AND f.parent_id = current_parent;
    END LOOP;

    RETURN current_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'Invalid path: "' || part_name || '" not found in the hierarchy');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20002, 'Unexpected error: ' || SQLERRM);
END;
/


CREATE OR REPLACE FUNCTION list_directory(dir_id NUMBER) RETURN FileInfoList PIPELINED IS
BEGIN
    FOR rec IN (
        SELECT id, name, is_directory, file_size
        FROM Files
        WHERE parent_id IS NOT NULL
          AND DEREF(parent_id).id = dir_id
    ) LOOP
        PIPE ROW(FileInfo(rec.id, rec.name, rec.is_directory, rec.file_size));
    END LOOP;

    RETURN;
END;
/


CREATE OR REPLACE FUNCTION get_path(file_id NUMBER) RETURN VARCHAR2 IS
    current_id NUMBER := file_id;
    current_name VARCHAR2(255);
    parent_ref REF FileType;
    path VARCHAR2(4000) := '';
BEGIN
    LOOP
        SELECT name, parent_id
        INTO current_name, parent_ref
        FROM Files
        WHERE id = current_id;

        path := '/' || current_name || path;

        IF parent_ref IS NULL THEN
            EXIT;
        END IF;

        SELECT DEREF(parent_ref).id INTO current_id FROM DUAL;
    END LOOP;

    RETURN path;
END;
/


















------------------------------Testing----------------------------------------


-- output enabled----------------------
SET SERVEROUTPUT ON;
SET ECHO ON;
SET FEEDBACK ON;
---------------------------------------



-- Inserting a file
DECLARE
    file_id NUMBER;
BEGIN
    INSERT INTO Files (
        id,
        name,
        parent_id,
        is_directory,
        file_size,
        file_content,
        created_at,
        updated_at,
        symbolic_links,
        children,
        mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'sample_file.text',
        (SELECT REF(f) FROM Files f WHERE f.id = 1),
        'N',                            -- It's a file
        1024,                           -- File size
        'This is a test file content.',
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP,
        NULL,                           -- No symbolic links
        NULL,                           -- No children (NULL for an empty collection)
        4                               -- Assuming mime_type_id = 1
    )
    RETURNING id INTO file_id;

    DBMS_OUTPUT.PUT_LINE('Inserted file with ID: ' || file_id);

    DBMS_OUTPUT.PUT_LINE('File path: ' || get_path(file_id));

    DBMS_OUTPUT.PUT_LINE('Permissions for the file:');
    FOR perm IN (
        SELECT * FROM Permissions WHERE entity_id = file_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Permission ID: ' || perm.permission_id ||
                             ', Permissions: ' || perm.permissions ||
                             ', Owner ID: ' || perm.owner_id);
    END LOOP;
END;
/













DECLARE
    file_id NUMBER;
BEGIN
    INSERT INTO Files (
        id,
        name,
        parent_id,
        is_directory,
        file_size,
        file_content,
        created_at,
        updated_at,
        symbolic_links,
        children,
        mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,              -- Automatically generates a new ID
        'sample_file1.txt',              -- File name
        (SELECT REF(f) FROM Files f WHERE f.id = 1), -- Parent ID (assuming parent directory with ID 1)
        'N',                            -- It's a file (not a directory)
        1024,                           -- File size
        'This is a test file content.', -- File content
        CURRENT_TIMESTAMP,              -- Created at current timestamp
        CURRENT_TIMESTAMP,              -- Updated at current timestamp
        NULL,                           -- No symbolic links
        NULL,                           -- No children (NULL for an empty collection)
        1                               -- Assuming mime_type_id = 1 (valid MIME type)
    )
    RETURNING id INTO file_id;

    DBMS_OUTPUT.PUT_LINE('Inserted file with ID: ' || file_id);

    DBMS_OUTPUT.PUT_LINE('File path: ' || get_path(file_id));

    DBMS_OUTPUT.PUT_LINE('Permissions for the file:');
    FOR perm IN (
        SELECT * FROM Permissions WHERE entity_id = file_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Permission ID: ' || perm.permission_id ||
                             ', Permissions: ' || perm.permissions ||
                             ', Owner ID: ' || perm.owner_id);
    END LOOP;
END;
/



-- Inserting a directory
DECLARE
    dir_id NUMBER;
BEGIN
    INSERT INTO Files (
        id,
        name,
        parent_id,
        is_directory,
        file_size,
        file_content,
        created_at,
        updated_at,
        symbolic_links,
        children,
        mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'my_directory',
        (SELECT REF(f) FROM Files f WHERE f.id = get_file_dir_id('/root')),
        'Y',
        NULL,
        NULL,                            -- No file content for directories
        CURRENT_TIMESTAMP,               -- Created at current timestamp
        CURRENT_TIMESTAMP,               -- Updated at current timestamp
        SYS.ODCIVARCHAR2LIST(),          -- Empty symbolic links
        FileRefs(),                      -- Empty children collection
        1                                -- MIME type ID for a directory (placeholder because it does not make sense to have a mime type)
    )
    RETURNING id INTO dir_id;

    DBMS_OUTPUT.PUT_LINE('Inserted directory with ID: ' || dir_id);

    DBMS_OUTPUT.PUT_LINE('Directory path: ' || get_path(dir_id));

END;
/





BEGIN
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('| ID    | Name                  | Type     |');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');

    FOR item IN (
        SELECT id, name, is_directory
        FROM TABLE(list_directory(89))
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            '| ' || RPAD(item.id, 5) || ' | ' ||
            RPAD(item.name, 20) || ' | ' ||
            CASE item.is_directory
                WHEN 'Y' THEN 'Directory'
                ELSE 'File'
            END || '   |'
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
END;
/




---- TRYING INSERTING TWO FILES WITH THE SAME NAME


BEGIN
    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL, 'duplicate_name.txt', (SELECT REF(f) FROM Files f WHERE f.id = get_file_dir_id('/root/my_directory/')),
        'N', 512, 'First file content', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, SYS.ODCIVARCHAR2LIST(), FileRefs(), 1
    );
    DBMS_OUTPUT.PUT_LINE('Inserted first file: duplicate_name.txt in /root/my_directory/');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error while inserting the first file: ' || SQLERRM);
END;
/

-- Attempting to insert a file with the same name in the same directory (must yield and exception that will shown in the dbms print)
BEGIN
    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL, 'duplicate_name.txt', (SELECT REF(f) FROM Files f WHERE f.id = get_file_dir_id('/root/my_directory/')),
        'N', 1024, 'Second file content', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, SYS.ODCIVARCHAR2LIST(), FileRefs(), 1
    );
    DBMS_OUTPUT.PUT_LINE('Inserted second file: duplicate_name.txt in /root/my_directory/');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error while inserting the second file: ' || SQLERRM);
END;
/




BEGIN
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('| ID    | Name                  | Type     |');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');

    FOR item IN (
        SELECT id, name, is_directory
        FROM TABLE(list_directory(97))
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            '| ' || RPAD(item.id, 5) || ' | ' ||
            RPAD(item.name, 20) || ' | ' ||
            CASE item.is_directory
                WHEN 'Y' THEN 'Directory'
                ELSE 'File'
            END || '   |'
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
END;
/



--- Creating a symbolic link:

BEGIN
    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL, 'original_file.txt',
        (SELECT REF(f) FROM Files f WHERE f.id = get_file_dir_id('/root/my_directory/')),
        'N', 1024, 'Original file content.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, SYS.ODCIVARCHAR2LIST(), FileRefs(), 1
    );
    DBMS_OUTPUT.PUT_LINE('Inserted file: original_file.txt into /root/my_directory/');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error inserting original file: ' || SQLERRM);
END;
/



DECLARE
    v_source_id NUMBER;
    v_root_id NUMBER;
    v_resolved_id NUMBER;
    v_source_name VARCHAR2(255) := 'original_file.txt';
    v_target_name VARCHAR2(255) := 'symlink_to_file5.txt';
    v_root_name VARCHAR2(255) := 'root';
    v_symlink_id NUMBER;
BEGIN
    SELECT id INTO v_source_id
    FROM Files
    WHERE name = v_source_name
    AND ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Fetched source ID for "' || v_source_name || '": ' || v_source_id);

    v_resolved_id := resolve_symlink(v_source_id);
    IF v_resolved_id = v_source_id THEN
        DBMS_OUTPUT.PUT_LINE('"' || v_source_name || '" is not a symlink. Using original file ID: ' || v_resolved_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Resolved symlink for "' || v_source_name || '": Resolved ID = ' || v_resolved_id);
    END IF;

    SELECT id INTO v_root_id
    FROM Files
    WHERE name = v_root_name
    AND ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Fetched root directory ID for "' || v_root_name || '": ' || v_root_id);

    ln_proc(
        p_source_id => v_resolved_id,
        p_target_name => v_target_name,
        p_parent_id => v_root_id
    );
    DBMS_OUTPUT.PUT_LINE('Created symbolic link: "' || v_target_name || '" in /' || v_root_name || '/ pointing to ID: ' || v_resolved_id);

    v_symlink_id := get_file_dir_id('/root/symlink_to_file5.txt');

    DBMS_OUTPUT.PUT_LINE('Fetched symbolic link ID for "' || v_target_name || '": ' || v_symlink_id);

    v_resolved_id := resolve_symlink(v_symlink_id);
    DBMS_OUTPUT.PUT_LINE('Resolved symbolic link "' || v_target_name || '" points to file ID: ' || v_resolved_id);


    FOR file_record IN (
            SELECT id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
            FROM Files
            WHERE id = v_resolved_id
    ) LOOP
            DBMS_OUTPUT.PUT_LINE('---------------------------------------');
            DBMS_OUTPUT.PUT_LINE('Name: ' || file_record.name);
            DBMS_OUTPUT.PUT_LINE('Is Directory: ' || file_record.is_directory);
            DBMS_OUTPUT.PUT_LINE('File Size: ' || file_record.file_size);
            DBMS_OUTPUT.PUT_LINE('---------------------------------------');
     END LOOP;


EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error during symbolic link creation: ' || SQLERRM);
END;
/


----MULTI LEVEL INSERTING


DECLARE
    v_file_list FileInfoList;
    v_root_id NUMBER;
    v_test_dir_id NUMBER;
    v_nested_dir_id NUMBER;
    v_full_path VARCHAR2(255);

    CURSOR file_cursor IS
        SELECT file_info.name
        FROM TABLE(list_directory(v_test_dir_id)) file_info;

BEGIN
    v_root_id := get_file_dir_id('/root');
    DBMS_OUTPUT.PUT_LINE('Root Directory ID: ' || v_root_id);

    DBMS_OUTPUT.PUT_LINE('Inserting directory: /root/level1_dir');
    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'level1_dir',
        (SELECT REF(f) FROM Files f WHERE f.id = v_root_id),
        'Y',
        NULL,
        NULL,
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP,
        SYS.ODCIVARCHAR2LIST(),
        FileRefs(),
        NULL
    );

    v_test_dir_id := get_file_dir_id('/root/level1_dir');
    DBMS_OUTPUT.PUT_LINE('Directory /root/level1_dir ID: ' || v_test_dir_id);

    DBMS_OUTPUT.PUT_LINE('Inserting directory: /root/level1_dir/level2_dir');
    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'level2_dir',
        (SELECT REF(f) FROM Files f WHERE f.id = v_test_dir_id),
        'Y',
        NULL,
        NULL,
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP,
        SYS.ODCIVARCHAR2LIST(),
        FileRefs(),
        NULL
    );

    v_nested_dir_id := get_file_dir_id('/root/level1_dir/level2_dir');
    DBMS_OUTPUT.PUT_LINE('Directory /root/level1_dir/level2_dir ID: ' || v_nested_dir_id);

    DBMS_OUTPUT.PUT_LINE('Listing contents of /root/level1_dir:');
    OPEN file_cursor;

    LOOP
        FETCH file_cursor INTO v_full_path;
        EXIT WHEN file_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_full_path || '/');
    END LOOP;

    CLOSE file_cursor;

    DBMS_OUTPUT.PUT_LINE('Listing contents of /root/level1_dir/level2_dir:');
    FOR file_record IN (
        SELECT name, is_directory
        FROM Files
        WHERE parent_id = (SELECT REF(f) FROM Files f WHERE f.id = v_test_dir_id) AND is_directory = 'Y'
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(file_record.name || '/');
    END LOOP;

    v_full_path := '/root/level1_dir/level2_dir';
    DBMS_OUTPUT.PUT_LINE('Full path of the newly created directory: ' || v_full_path);
END;
/








--USERS
DECLARE
    v_file_id NUMBER;
    v_user_id NUMBER;
    v_group_id NUMBER;
BEGIN


    INSERT INTO Users (
        username, password_hash, user_groups
    )
    VALUES (
        'test_user1',
        'StrongP@ss123',
        GroupsIDList(1)
    )
    RETURNING user_id INTO v_user_id;


    INSERT INTO Groups (
        group_name, users
    )
    VALUES (
        'test_group',
        UserIDList(v_user_id)
    )
    RETURNING group_id INTO v_group_id;

    v_file_id := get_file_dir_id('/root/level1_dir/level2_dir');

    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'restricted_file.txt',
        (SELECT REF(f) FROM Files f WHERE f.id = v_file_id),
        'N',
        1024,
        'Restricted content',
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP,
        SYS.ODCIVARCHAR2LIST(),
        FileRefs(),
        NULL
    );

    INSERT INTO Permissions (
        entity_type, entity_id, owner_id, group_id, permissions
    )
    VALUES (
        'FILE',
        get_file_dir_id('/root/level1_dir/level2_dir/restricted_file.txt'),
        v_user_id,  -- Owner ID
        v_group_id,  -- Group ID
        'rw-r-----'
    );
END;


-- MIME Type and File Metadata Advanced Tests
DECLARE
    v_file_id NUMBER;
    v_mime_type_id NUMBER;
BEGIN
    v_file_id := get_file_dir_id('/root/level1_dir');

    DBMS_OUTPUT.PUT_LINE('File ID for /root/level1_dir: ' || v_file_id);

    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'audio1.mp3',
        (SELECT REF(f) FROM Files f WHERE f.id = v_file_id),
        'N',
        5120,
        NULL,
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP,
        SYS.ODCIVARCHAR2LIST(),
        FileRefs(),
        NULL
    );

    DBMS_OUTPUT.PUT_LINE('Inserted audio.mp3 into /root/level1_dir');

    INSERT INTO Files (
        id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'video1.mp4',
        (SELECT REF(f) FROM Files f WHERE f.id = v_file_id),
        'N',
        10240,
        NULL,
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP,
        SYS.ODCIVARCHAR2LIST(),
        FileRefs(),
        NULL
    );

    DBMS_OUTPUT.PUT_LINE('Inserted video.mp4 into /root/level1_dir');

    SELECT mime_type_id INTO v_mime_type_id
    FROM MimeTypes
    WHERE mime_type = 'audio/mpeg';

    DBMS_OUTPUT.PUT_LINE('MIME type ID for audio/mpeg: ' || v_mime_type_id);
END;

-- Error Handling and Edge Cases
DECLARE
    v_error_caught BOOLEAN := FALSE;
BEGIN
    BEGIN
        INSERT INTO Files (
            id, name, parent_id, is_directory, file_size, file_content, created_at, updated_at, symbolic_links, children, mime_type_id
        )
        VALUES (
            Files_SEQ.NEXTVAL,
            'invalid_nested_file1.bin',
            (SELECT REF(f) FROM Files f WHERE f.id = get_file_dir_id('/root/sample_file.text/')),
            'N',
            1024,
            'Invalid file content',
            CURRENT_TIMESTAMP,
            CURRENT_TIMESTAMP,
            SYS.ODCIVARCHAR2LIST(),
            FileRefs(),
            NULL
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_error_caught := TRUE;
            DBMS_OUTPUT.PUT_LINE('Expected error caught: ' || SQLERRM);
    END;

    IF v_error_caught THEN
        DBMS_OUTPUT.PUT_LINE('Error handling was triggered as expected.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('No error occurred.');
    END IF;
END;




---JSON SAMPLE EXAMPLE


DECLARE
    v_json_content CLOB := '{"id": 1, "name": "sample_file", "type": "json", "content": "This is a sample file.", "metadata": {"created": "2024-06-09", "tags": ["sample", "test"]}}';
    v_image_content BLOB;
    v_file_size_json NUMBER;
    v_file_size_image NUMBER;
    v_root_id NUMBER;
BEGIN
    v_root_id := get_file_dir_id('/root');
    v_file_size_json := LENGTH(v_json_content);

    DBMS_OUTPUT.PUT_LINE('JSON Content Analysis:');
    DBMS_OUTPUT.PUT_LINE('-------------------');
    DBMS_OUTPUT.PUT_LINE('Total Size: ' || v_file_size_json || ' bytes');

    DECLARE
        v_json_obj JSON_OBJECT_T;
    BEGIN
        v_json_obj := JSON_OBJECT_T(v_json_content);

        DBMS_OUTPUT.PUT_LINE('JSON Structure Details:');
        DBMS_OUTPUT.PUT_LINE('ID: ' || v_json_obj.GET_NUMBER('id'));
        DBMS_OUTPUT.PUT_LINE('Name: ' || v_json_obj.GET_STRING('name'));
        DBMS_OUTPUT.PUT_LINE('Type: ' || v_json_obj.GET_STRING('type'));

        IF v_json_obj.HAS('metadata') THEN
            DECLARE
                v_metadata JSON_OBJECT_T;
                v_tags JSON_ARRAY_T;
            BEGIN
                v_metadata := TREAT(v_json_obj.GET('metadata') AS JSON_OBJECT_T);
                DBMS_OUTPUT.PUT_LINE('Metadata:');
                DBMS_OUTPUT.PUT_LINE('  Created: ' || v_metadata.GET_STRING('created'));

                v_tags := v_metadata.GET_ARRAY('tags');
                DBMS_OUTPUT.PUT_LINE('  Tags: ' || v_tags.TO_STRING);
            END;
        END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('Inserting JSON file into Files table...');
    INSERT INTO Files (
        id,
        name,
        parent_id,
        is_directory,
        file_size,
        file_content,
        created_at,
        updated_at,
        symbolic_links,
        children,
        mime_type_id,
        thumbnail,
        preview_text
    )
    VALUES (
        Files_SEQ.NEXTVAL,
        'sample1.json',
        (SELECT REF(f) FROM Files f WHERE f.id = v_root_id),
        'N',
        v_file_size_json,
        v_json_content,
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP,
        SYS.ODCIVARCHAR2LIST(),
        FileRefs(),
        NULL,
        NULL,
        NULL
    );

    DBMS_OUTPUT.PUT_LINE('JSON file inserted successfully.');
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Transaction committed.');

    DECLARE
        v_file_content CLOB;
        v_json_obj JSON_OBJECT_T;
        v_json_content VARCHAR2(4000);
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Retrieving and Parsing JSON content from Files table...');

        SELECT file_content INTO v_file_content
        FROM Files
        WHERE name = 'sample1.json';

        v_json_content := DBMS_LOB.SUBSTR(v_file_content, 4000, 1);
        DBMS_OUTPUT.PUT_LINE('Raw JSON Content: ' || v_json_content);

        v_json_obj := JSON_OBJECT_T(v_file_content);

        DBMS_OUTPUT.PUT_LINE('Parsed JSON Details:');
        DBMS_OUTPUT.PUT_LINE('-------------------');
        DBMS_OUTPUT.PUT_LINE('Content Type: ' || v_json_obj.GET_STRING('type'));
        DBMS_OUTPUT.PUT_LINE('Content Description: ' || v_json_obj.GET_STRING('content'));

       DBMS_OUTPUT.PUT_LINE('JSON Validation: ' ||
        CASE
            WHEN v_file_content IS JSON THEN 'Valid'
            ELSE 'Invalid'
        END
       );

    END;
END;



---cp, rm, mv

DECLARE
    v_file_id NUMBER;
    v_target_parent_id NUMBER;
BEGIN
    v_file_id := get_file_dir_id('/root/symlink_to_file5.txt');
    v_target_parent_id := get_file_dir_id('/root/level1_dir/');

    DBMS_OUTPUT.PUT_LINE('Moving file ID: ' || v_file_id);

    mv(v_file_id, v_target_parent_id);

    DECLARE
        v_new_parent_id REF FileType;
    BEGIN
        SELECT parent_id INTO v_new_parent_id
        FROM Files f
        WHERE f.id = v_file_id;

        DBMS_OUTPUT.PUT_LINE('File ID ' || v_file_id);
    END;

    v_file_id := get_file_dir_id('/root/sample1.json');
    v_target_parent_id := get_file_dir_id('/root/level1_dir/level2_dir');

    DBMS_OUTPUT.PUT_LINE('Copying file ID: ' || v_file_id);

    cp(v_file_id, v_target_parent_id);

    DECLARE
        v_copied_file_name VARCHAR2(255);
    BEGIN
        SELECT name INTO v_copied_file_name
        FROM Files f
        WHERE f.parent_id = (SELECT REF(f) FROM Files f WHERE f.id = v_target_parent_id)
        AND f.name = 'sample1.json';

        DBMS_OUTPUT.PUT_LINE('Copied file name: ' || v_copied_file_name);
    END;


END;


