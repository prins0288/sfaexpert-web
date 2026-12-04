-- 147: data transfer / copy of clients, retailers, parties and areas between employees, state change of an employee (with or without data), history and rollback. Safe to re-run.

USE acme_db;
CREATE TABLE IF NOT EXISTS data_transfer_batch (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, mode VARCHAR(10) NOT NULL COMMENT 'TRANSFER / COPY / STATE (state change of one employee)',
  from_emp VARCHAR(40) NOT NULL, from_name VARCHAR(160) NULL, to_emp VARCHAR(40) NULL, to_name VARCHAR(160) NULL,
  options_json TEXT NULL COMMENT 'what was chosen: client types, areas, with / without data, state / HQ', note VARCHAR(300) NULL,
  clients_n INT NOT NULL DEFAULT 0, areas_moved_n INT NOT NULL DEFAULT 0, areas_created_n INT NOT NULL DEFAULT 0,
  status VARCHAR(12) NOT NULL DEFAULT 'DONE' COMMENT 'DONE / ROLLED_BACK / PARTIAL (rolled back only in part)',
  done_by VARCHAR(40) NULL COMMENT 'emp_id of the logged-in user who did it', done_by_user VARCHAR(100) NULL, done_by_name VARCHAR(160) NULL, done_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  rolled_back_by VARCHAR(40) NULL, rolled_back_name VARCHAR(160) NULL, rolled_back_at DATETIME NULL, rollback_note VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_dtb_from (from_emp, done_at), KEY ix_dtb_to (to_emp, done_at), KEY ix_dtb_at (done_at)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='data transfer / copy / state change: one row per action, who did it and from which employee to which';
CREATE TABLE IF NOT EXISTS data_transfer_item (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, batch_id BIGINT UNSIGNED NOT NULL, entity VARCHAR(8) NOT NULL COMMENT 'CLIENT / AREA / EMP', entity_id BIGINT NULL, entity_code VARCHAR(60) NULL, entity_name VARCHAR(200) NULL, extra VARCHAR(80) NULL COMMENT 'client type name ...',
  action VARCHAR(12) NOT NULL COMMENT 'MOVED / CREATED (a copy or a new area) / REUSED (an area of the same name was already there) / UPDATED', old_json TEXT NULL, new_json TEXT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'APPLIED' COMMENT 'APPLIED / ROLLED_BACK / SKIPPED', note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_dti_batch (batch_id), KEY ix_dti_entity (entity, entity_id), CONSTRAINT fk_dti_batch FOREIGN KEY (batch_id) REFERENCES data_transfer_batch (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='what changed in a data transfer: the old and the new values, so that it can be rolled back';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Data Transfer / Copy', 'Move or copy the clients, retailers, parties and areas of an employee to another employee, or change the state of an employee', 'arrow-left-right', 'datatransfer', 'master/data-transfer.html', '_SELF', 60, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'datatransfer');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Transfer History', 'Every transfer, copy and state change with who did it, and roll back', 'clock-history', 'transferhistory', 'master/transfer-history.html', '_SELF', 61, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'transferhistory');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('datatransfer','transferhistory');

USE globex_db;
CREATE TABLE IF NOT EXISTS data_transfer_batch (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, mode VARCHAR(10) NOT NULL COMMENT 'TRANSFER / COPY / STATE (state change of one employee)',
  from_emp VARCHAR(40) NOT NULL, from_name VARCHAR(160) NULL, to_emp VARCHAR(40) NULL, to_name VARCHAR(160) NULL,
  options_json TEXT NULL COMMENT 'what was chosen: client types, areas, with / without data, state / HQ', note VARCHAR(300) NULL,
  clients_n INT NOT NULL DEFAULT 0, areas_moved_n INT NOT NULL DEFAULT 0, areas_created_n INT NOT NULL DEFAULT 0,
  status VARCHAR(12) NOT NULL DEFAULT 'DONE' COMMENT 'DONE / ROLLED_BACK / PARTIAL (rolled back only in part)',
  done_by VARCHAR(40) NULL COMMENT 'emp_id of the logged-in user who did it', done_by_user VARCHAR(100) NULL, done_by_name VARCHAR(160) NULL, done_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  rolled_back_by VARCHAR(40) NULL, rolled_back_name VARCHAR(160) NULL, rolled_back_at DATETIME NULL, rollback_note VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_dtb_from (from_emp, done_at), KEY ix_dtb_to (to_emp, done_at), KEY ix_dtb_at (done_at)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='data transfer / copy / state change: one row per action, who did it and from which employee to which';
CREATE TABLE IF NOT EXISTS data_transfer_item (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, batch_id BIGINT UNSIGNED NOT NULL, entity VARCHAR(8) NOT NULL COMMENT 'CLIENT / AREA / EMP', entity_id BIGINT NULL, entity_code VARCHAR(60) NULL, entity_name VARCHAR(200) NULL, extra VARCHAR(80) NULL COMMENT 'client type name ...',
  action VARCHAR(12) NOT NULL COMMENT 'MOVED / CREATED (a copy or a new area) / REUSED (an area of the same name was already there) / UPDATED', old_json TEXT NULL, new_json TEXT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'APPLIED' COMMENT 'APPLIED / ROLLED_BACK / SKIPPED', note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_dti_batch (batch_id), KEY ix_dti_entity (entity, entity_id), CONSTRAINT fk_dti_batch FOREIGN KEY (batch_id) REFERENCES data_transfer_batch (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='what changed in a data transfer: the old and the new values, so that it can be rolled back';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Data Transfer / Copy', 'Move or copy the clients, retailers, parties and areas of an employee to another employee, or change the state of an employee', 'arrow-left-right', 'datatransfer', 'master/data-transfer.html', '_SELF', 60, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'datatransfer');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Transfer History', 'Every transfer, copy and state change with who did it, and roll back', 'clock-history', 'transferhistory', 'master/transfer-history.html', '_SELF', 61, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'transferhistory');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('datatransfer','transferhistory');

USE initech_db;
CREATE TABLE IF NOT EXISTS data_transfer_batch (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, mode VARCHAR(10) NOT NULL COMMENT 'TRANSFER / COPY / STATE (state change of one employee)',
  from_emp VARCHAR(40) NOT NULL, from_name VARCHAR(160) NULL, to_emp VARCHAR(40) NULL, to_name VARCHAR(160) NULL,
  options_json TEXT NULL COMMENT 'what was chosen: client types, areas, with / without data, state / HQ', note VARCHAR(300) NULL,
  clients_n INT NOT NULL DEFAULT 0, areas_moved_n INT NOT NULL DEFAULT 0, areas_created_n INT NOT NULL DEFAULT 0,
  status VARCHAR(12) NOT NULL DEFAULT 'DONE' COMMENT 'DONE / ROLLED_BACK / PARTIAL (rolled back only in part)',
  done_by VARCHAR(40) NULL COMMENT 'emp_id of the logged-in user who did it', done_by_user VARCHAR(100) NULL, done_by_name VARCHAR(160) NULL, done_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  rolled_back_by VARCHAR(40) NULL, rolled_back_name VARCHAR(160) NULL, rolled_back_at DATETIME NULL, rollback_note VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_dtb_from (from_emp, done_at), KEY ix_dtb_to (to_emp, done_at), KEY ix_dtb_at (done_at)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='data transfer / copy / state change: one row per action, who did it and from which employee to which';
CREATE TABLE IF NOT EXISTS data_transfer_item (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, batch_id BIGINT UNSIGNED NOT NULL, entity VARCHAR(8) NOT NULL COMMENT 'CLIENT / AREA / EMP', entity_id BIGINT NULL, entity_code VARCHAR(60) NULL, entity_name VARCHAR(200) NULL, extra VARCHAR(80) NULL COMMENT 'client type name ...',
  action VARCHAR(12) NOT NULL COMMENT 'MOVED / CREATED (a copy or a new area) / REUSED (an area of the same name was already there) / UPDATED', old_json TEXT NULL, new_json TEXT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'APPLIED' COMMENT 'APPLIED / ROLLED_BACK / SKIPPED', note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_dti_batch (batch_id), KEY ix_dti_entity (entity, entity_id), CONSTRAINT fk_dti_batch FOREIGN KEY (batch_id) REFERENCES data_transfer_batch (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='what changed in a data transfer: the old and the new values, so that it can be rolled back';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Data Transfer / Copy', 'Move or copy the clients, retailers, parties and areas of an employee to another employee, or change the state of an employee', 'arrow-left-right', 'datatransfer', 'master/data-transfer.html', '_SELF', 60, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'datatransfer');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Transfer History', 'Every transfer, copy and state change with who did it, and roll back', 'clock-history', 'transferhistory', 'master/transfer-history.html', '_SELF', 61, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'transferhistory');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('datatransfer','transferhistory');

USE sfa_demo;
CREATE TABLE IF NOT EXISTS data_transfer_batch (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, mode VARCHAR(10) NOT NULL COMMENT 'TRANSFER / COPY / STATE (state change of one employee)',
  from_emp VARCHAR(40) NOT NULL, from_name VARCHAR(160) NULL, to_emp VARCHAR(40) NULL, to_name VARCHAR(160) NULL,
  options_json TEXT NULL COMMENT 'what was chosen: client types, areas, with / without data, state / HQ', note VARCHAR(300) NULL,
  clients_n INT NOT NULL DEFAULT 0, areas_moved_n INT NOT NULL DEFAULT 0, areas_created_n INT NOT NULL DEFAULT 0,
  status VARCHAR(12) NOT NULL DEFAULT 'DONE' COMMENT 'DONE / ROLLED_BACK / PARTIAL (rolled back only in part)',
  done_by VARCHAR(40) NULL COMMENT 'emp_id of the logged-in user who did it', done_by_user VARCHAR(100) NULL, done_by_name VARCHAR(160) NULL, done_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  rolled_back_by VARCHAR(40) NULL, rolled_back_name VARCHAR(160) NULL, rolled_back_at DATETIME NULL, rollback_note VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_dtb_from (from_emp, done_at), KEY ix_dtb_to (to_emp, done_at), KEY ix_dtb_at (done_at)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='data transfer / copy / state change: one row per action, who did it and from which employee to which';
CREATE TABLE IF NOT EXISTS data_transfer_item (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, batch_id BIGINT UNSIGNED NOT NULL, entity VARCHAR(8) NOT NULL COMMENT 'CLIENT / AREA / EMP', entity_id BIGINT NULL, entity_code VARCHAR(60) NULL, entity_name VARCHAR(200) NULL, extra VARCHAR(80) NULL COMMENT 'client type name ...',
  action VARCHAR(12) NOT NULL COMMENT 'MOVED / CREATED (a copy or a new area) / REUSED (an area of the same name was already there) / UPDATED', old_json TEXT NULL, new_json TEXT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'APPLIED' COMMENT 'APPLIED / ROLLED_BACK / SKIPPED', note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_dti_batch (batch_id), KEY ix_dti_entity (entity, entity_id), CONSTRAINT fk_dti_batch FOREIGN KEY (batch_id) REFERENCES data_transfer_batch (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='what changed in a data transfer: the old and the new values, so that it can be rolled back';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Data Transfer / Copy', 'Move or copy the clients, retailers, parties and areas of an employee to another employee, or change the state of an employee', 'arrow-left-right', 'datatransfer', 'master/data-transfer.html', '_SELF', 60, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'datatransfer');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Transfer History', 'Every transfer, copy and state change with who did it, and roll back', 'clock-history', 'transferhistory', 'master/transfer-history.html', '_SELF', 61, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'transferhistory');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('datatransfer','transferhistory');
