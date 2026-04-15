-- Cloud Backup & Recovery System SQL
-- Database: cloud_backup_recovery

DROP DATABASE IF EXISTS cloud_backup_recovery;
CREATE DATABASE cloud_backup_recovery;
USE cloud_backup_recovery;

CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Files (
    file_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_size INT UNSIGNED NOT NULL,
    file_type VARCHAR(50),
    upload_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active','deleted','archived') DEFAULT 'active',
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE Backups (
    backup_id INT AUTO_INCREMENT PRIMARY KEY,
    file_id INT NOT NULL,
    backup_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    version INT NOT NULL,
    storage_location VARCHAR(255) DEFAULT 'cloud',
    FOREIGN KEY (file_id) REFERENCES Files(file_id) ON DELETE CASCADE,
    UNIQUE KEY idx_file_version (file_id, version)
);

CREATE TABLE RecoveryLogs (
    recovery_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    file_id INT NOT NULL,
    recovery_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    recovery_mode ENUM('full','partial') DEFAULT 'full',
    notes TEXT,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (file_id) REFERENCES Files(file_id) ON DELETE CASCADE
);

CREATE TABLE StorageNodes (
    node_id INT AUTO_INCREMENT PRIMARY KEY,
    node_name VARCHAR(100) NOT NULL,
    region VARCHAR(100) NOT NULL,
    capacity_gb INT UNSIGNED NOT NULL,
    status ENUM('online','offline','maintenance') DEFAULT 'online'
);

CREATE TABLE FileBackups (
    file_id INT NOT NULL,
    backup_id INT NOT NULL,
    node_id INT NOT NULL,
    PRIMARY KEY (file_id, backup_id, node_id),
    FOREIGN KEY (file_id) REFERENCES Files(file_id) ON DELETE CASCADE,
    FOREIGN KEY (backup_id) REFERENCES Backups(backup_id) ON DELETE CASCADE,
    FOREIGN KEY (node_id) REFERENCES StorageNodes(node_id) ON DELETE RESTRICT
);

DELIMITER $$
CREATE PROCEDURE sp_add_user(
    IN p_name VARCHAR(100),
    IN p_email VARCHAR(150),
    IN p_password VARCHAR(255)
)
BEGIN
    INSERT INTO Users(name, email, password)
    VALUES(p_name, p_email, p_password);
END$$

CREATE PROCEDURE sp_upload_file(
    IN p_user_id INT,
    IN p_file_name VARCHAR(255),
    IN p_file_size INT,
    IN p_file_type VARCHAR(50)
)
BEGIN
    INSERT INTO Files(user_id, file_name, file_size, file_type)
    VALUES(p_user_id, p_file_name, p_file_size, p_file_type);
END$$

CREATE PROCEDURE sp_create_backup(IN p_file_id INT)
BEGIN
    DECLARE next_version INT;
    SELECT COALESCE(MAX(version), 0) + 1
    INTO next_version
    FROM Backups
    WHERE file_id = p_file_id;

    INSERT INTO Backups(file_id, version)
    VALUES(p_file_id, next_version);
END$$

CREATE PROCEDURE sp_recover_file(
    IN p_user_id INT,
    IN p_file_id INT,
    IN p_recovery_mode ENUM('full','partial'),
    IN p_notes TEXT
)
BEGIN
    INSERT INTO RecoveryLogs(user_id, file_id, recovery_mode, notes)
    VALUES(p_user_id, p_file_id, p_recovery_mode, p_notes);
END$$
DELIMITER ;

INSERT INTO Users(name, email, password)
VALUES
    ('Asha Patel', 'asha.patel@example.com', 'securepass1'),
    ('Ravi Singh', 'ravi.singh@example.com', 'securepass2');

INSERT INTO StorageNodes(node_name, region, capacity_gb)
VALUES
    ('Node-Delhi', 'Asia Pacific', 5000),
    ('Node-Mumbai', 'Asia Pacific', 7000),
    ('Node-London', 'Europe', 6000);

INSERT INTO Files(user_id, file_name, file_size, file_type)
VALUES
    (1, 'financial_report_q1.pdf', 125000, 'pdf'),
    (1, 'customer_data.csv', 450000, 'csv'),
    (2, 'source_code.zip', 850000, 'zip');

INSERT INTO Backups(file_id, version)
VALUES
    (1, 1),
    (2, 1),
    (3, 1);

INSERT INTO FileBackups(file_id, backup_id, node_id)
VALUES
    (1, 1, 1),
    (2, 2, 2),
    (3, 3, 3);

INSERT INTO RecoveryLogs(user_id, file_id, recovery_mode, notes)
VALUES
    (1, 1, 'full', 'Recovered Q1 report after accidental deletion');

CREATE VIEW user_backup_summary AS
SELECT
    u.user_id,
    u.name,
    COUNT(DISTINCT f.file_id) AS files_uploaded,
    COUNT(DISTINCT b.backup_id) AS backups_created,
    COUNT(DISTINCT r.recovery_id) AS recoveries_logged
FROM Users u
LEFT JOIN Files f ON u.user_id = f.user_id
LEFT JOIN Backups b ON f.file_id = b.file_id
LEFT JOIN RecoveryLogs r ON u.user_id = r.user_id
GROUP BY u.user_id, u.name;

-- Sample queries
-- SELECT * FROM user_backup_summary;
-- CALL sp_add_user('Nisha Rao', 'nisha.rao@example.com', 'securepass3');
-- CALL sp_upload_file(2, 'presentation_final.pptx', 320000, 'pptx');
-- CALL sp_create_backup(3);
-- CALL sp_recover_file(1, 2, 'partial', 'Recovered latest customer dataset');
