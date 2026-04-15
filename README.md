# Cloud Backup & Recovery System

## Project Overview
This project implements a cloud-based backup and recovery system for a DBMS course submission. The database tracks users, files, backup versions, recovery logs, and storage nodes.

## Files in this Project
- `database.sql` - Full SQL script with schema, sample data, stored procedures, views, and sample queries.
- `README.md` - Project documentation and usage instructions.

## Database Schema
Tables included:
- `Users`: system users and credentials
- `Files`: uploaded files and metadata
- `Backups`: file backup instances and version tracking
- `RecoveryLogs`: records of recovery actions
- `StorageNodes`: cloud storage nodes and regions
- `FileBackups`: mapping of backups to storage nodes

## Setup Instructions
1. Open MySQL Workbench or another MySQL client.
2. Load `database.sql`.
3. Execute the script to create the database and tables.

## Usage Examples
- View the current summary:
  - `SELECT * FROM user_backup_summary;`
- Add a user:
  - `CALL sp_add_user('Nisha Rao', 'nisha.rao@example.com', 'securepass3');`
- Upload a file:
  - `CALL sp_upload_file(2, 'presentation_final.pptx', 320000, 'pptx');`
- Create a backup for a file:
  - `CALL sp_create_backup(3);`
- Log a recovery operation:
  - `CALL sp_recover_file(1, 2, 'partial', 'Recovered latest customer dataset');`

## Notes
- The script uses `AUTO_INCREMENT` for all primary keys.
- The `sp_create_backup` procedure automatically increments backup versions for each file.
- The view `user_backup_summary` provides a consolidated report per user.

## Recommended Extensions
- Add a `Users` password hash mechanism for security.
- Build a simple web UI for upload, backup, and recovery actions.
- Add audit logging for file downloads and restore history.
