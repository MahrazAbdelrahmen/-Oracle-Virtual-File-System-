# Oracle Virtual File System (VFS)

> **University Practical – Module: Systèmes de Gestion de Bases de Données (SGBD)**

## Overview

This project was developed as part of a university practical for the SGBD module. It simulates a hierarchical virtual file system implemented entirely within an Oracle Database environment. The work explores Oracle’s object relational features and how they can be used to model a realistic and functional file system, that includes support for directories, files, symbolic links, and Unix style permissions for users.


---

## Features

* **Hierarchical Structure**  
  Files and directories are structured in a recursive parent-child format, beginning at a `root` node.

* **Object-Relational Model**  
  Utilizes Oracle’s `CREATE TYPE` system and `REF` semantics to build a native object-style data structure within the relational model.

* **File Operations API**  
  A set of PL/SQL procedures mimics Unix-like commands:
  - `ls`: List directory contents
  - `mv`: Move files or directories
  - `cp`: Copy files
  - `ln`: Create symbolic links

* **Permissions System**  
  Has a Unix style `rwx` permissions model, with user/group/others access controls.

* **Auditing**  
  Triggers log file creation, updates, and deletions to an audit table for traceability.

* **Metadata Management**  
  MIME types are auto assigned based on file extensions. Text is stored using `CLOB`, while binary content uses `BLOB`.

* **Symbolic Links**  
  Supports symbolic link creation and recursive resolution through a simple dereferencing function (still need some work).

---

## Schema Design

The virtual file system’s structure is centered around the `FileType` object and the `Files` object table.

- **`FileType` (Object Type)**  
  Represents a file or directory, with attributes like `name`, `parent_id` (a `REF` to another `FileType`), `is_directory`, and `file_size`.

- **`Files` (Object Table)**  
  Stores all file system entries, using nested tables to track directory contents.

- **`MimeTypes`**  
  A small lookup table mapping file extensions to MIME types.

- **`Permissions`**  
  Maps access rights (`rwx`) to users and groups for each file or directory.

- **`Users` & `Groups`**  
  Simple tables for managing users and groups involved in the permission system.


---

---

## Known Issues & Future Improvements

This project is a proof-of-concept and has areas for future development:

* **Security:** The current password management system I used is for demonstration only and it should be replaced with a robust security model already provided by Oracle like the `DBMS_CRYPTO` (check https://docs.oracle.com/en/database/oracle/oracle-database/21/arpls/DBMS_CRYPTO.html) before any real world use (probably).
* **Feature Gaps:**
    * There is a need for implementing a robust permission enforcement within the API.
---
## More Info: 

-  **Prerequisites**  
   You’ll need an Oracle Database instance in my case it was 21c with permissions to create types, tables, triggers, and procedures.