-- 148: unlisted client approval - the employee asks to add an unlisted client to his list at check-in; the admin / manager approves it into the client list (choosing the area) with a full history. Safe to re-run.

USE acme_db;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'add_to_list');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN add_to_list TINYINT NOT NULL DEFAULT 0 COMMENT ''1 = the employee asks to add this client to his client list'' AFTER approval_status', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'approved_area_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN approved_area_id BIGINT NULL COMMENT ''the area the client was added into (the approver may change it)'' AFTER approved_at', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'client_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN client_id BIGINT NULL COMMENT ''client_master row made on approval'' AFTER approved_area_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'reject_reason');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN reject_reason VARCHAR(250) NULL AFTER client_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
CREATE TABLE IF NOT EXISTS unlisted_approval_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, summary_id BIGINT UNSIGNED NULL, dcr_id BIGINT UNSIGNED NULL, emp_id VARCHAR(40) NOT NULL, client_name VARCHAR(150) NULL, client_type_id BIGINT NULL,
  action VARCHAR(10) NOT NULL COMMENT 'APPROVE / REJECT', client_id BIGINT NULL COMMENT 'client_master row made', client_code VARCHAR(30) NULL, area_from BIGINT NULL COMMENT 'area of the visit', area_to BIGINT NULL COMMENT 'area it was added into',
  by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, by_user VARCHAR(100) NULL, by_role VARCHAR(20) NULL, action_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_ual_emp (emp_id, action_at), KEY ix_ual_at (action_at), KEY ix_ual_sum (summary_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='history of the approval of unlisted clients into the client list';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Unlisted Client Approval', 'Unlisted clients visited in the DCR: approve them into the client list, choose the area, see the history', 'person-plus', 'unlistedapproval', 'dcr/unlisted-approval.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'clientretag' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'unlistedapproval');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'unlistedapproval';

USE globex_db;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'add_to_list');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN add_to_list TINYINT NOT NULL DEFAULT 0 COMMENT ''1 = the employee asks to add this client to his client list'' AFTER approval_status', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'approved_area_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN approved_area_id BIGINT NULL COMMENT ''the area the client was added into (the approver may change it)'' AFTER approved_at', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'client_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN client_id BIGINT NULL COMMENT ''client_master row made on approval'' AFTER approved_area_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'reject_reason');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN reject_reason VARCHAR(250) NULL AFTER client_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
CREATE TABLE IF NOT EXISTS unlisted_approval_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, summary_id BIGINT UNSIGNED NULL, dcr_id BIGINT UNSIGNED NULL, emp_id VARCHAR(40) NOT NULL, client_name VARCHAR(150) NULL, client_type_id BIGINT NULL,
  action VARCHAR(10) NOT NULL COMMENT 'APPROVE / REJECT', client_id BIGINT NULL COMMENT 'client_master row made', client_code VARCHAR(30) NULL, area_from BIGINT NULL COMMENT 'area of the visit', area_to BIGINT NULL COMMENT 'area it was added into',
  by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, by_user VARCHAR(100) NULL, by_role VARCHAR(20) NULL, action_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_ual_emp (emp_id, action_at), KEY ix_ual_at (action_at), KEY ix_ual_sum (summary_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='history of the approval of unlisted clients into the client list';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Unlisted Client Approval', 'Unlisted clients visited in the DCR: approve them into the client list, choose the area, see the history', 'person-plus', 'unlistedapproval', 'dcr/unlisted-approval.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'clientretag' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'unlistedapproval');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'unlistedapproval';

USE initech_db;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'add_to_list');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN add_to_list TINYINT NOT NULL DEFAULT 0 COMMENT ''1 = the employee asks to add this client to his client list'' AFTER approval_status', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'approved_area_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN approved_area_id BIGINT NULL COMMENT ''the area the client was added into (the approver may change it)'' AFTER approved_at', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'client_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN client_id BIGINT NULL COMMENT ''client_master row made on approval'' AFTER approved_area_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'reject_reason');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN reject_reason VARCHAR(250) NULL AFTER client_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
CREATE TABLE IF NOT EXISTS unlisted_approval_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, summary_id BIGINT UNSIGNED NULL, dcr_id BIGINT UNSIGNED NULL, emp_id VARCHAR(40) NOT NULL, client_name VARCHAR(150) NULL, client_type_id BIGINT NULL,
  action VARCHAR(10) NOT NULL COMMENT 'APPROVE / REJECT', client_id BIGINT NULL COMMENT 'client_master row made', client_code VARCHAR(30) NULL, area_from BIGINT NULL COMMENT 'area of the visit', area_to BIGINT NULL COMMENT 'area it was added into',
  by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, by_user VARCHAR(100) NULL, by_role VARCHAR(20) NULL, action_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_ual_emp (emp_id, action_at), KEY ix_ual_at (action_at), KEY ix_ual_sum (summary_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='history of the approval of unlisted clients into the client list';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Unlisted Client Approval', 'Unlisted clients visited in the DCR: approve them into the client list, choose the area, see the history', 'person-plus', 'unlistedapproval', 'dcr/unlisted-approval.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'clientretag' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'unlistedapproval');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'unlistedapproval';

USE sfa_demo;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'add_to_list');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN add_to_list TINYINT NOT NULL DEFAULT 0 COMMENT ''1 = the employee asks to add this client to his client list'' AFTER approval_status', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'approved_area_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN approved_area_id BIGINT NULL COMMENT ''the area the client was added into (the approver may change it)'' AFTER approved_at', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'client_id');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN client_id BIGINT NULL COMMENT ''client_master row made on approval'' AFTER approved_area_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'dcr_unlisted_client_summary' AND column_name = 'reject_reason');
SET @s := IF(@c = 0, 'ALTER TABLE dcr_unlisted_client_summary ADD COLUMN reject_reason VARCHAR(250) NULL AFTER client_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
CREATE TABLE IF NOT EXISTS unlisted_approval_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, summary_id BIGINT UNSIGNED NULL, dcr_id BIGINT UNSIGNED NULL, emp_id VARCHAR(40) NOT NULL, client_name VARCHAR(150) NULL, client_type_id BIGINT NULL,
  action VARCHAR(10) NOT NULL COMMENT 'APPROVE / REJECT', client_id BIGINT NULL COMMENT 'client_master row made', client_code VARCHAR(30) NULL, area_from BIGINT NULL COMMENT 'area of the visit', area_to BIGINT NULL COMMENT 'area it was added into',
  by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, by_user VARCHAR(100) NULL, by_role VARCHAR(20) NULL, action_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(250) NULL,
  PRIMARY KEY (id), KEY ix_ual_emp (emp_id, action_at), KEY ix_ual_at (action_at), KEY ix_ual_sum (summary_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='history of the approval of unlisted clients into the client list';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Unlisted Client Approval', 'Unlisted clients visited in the DCR: approve them into the client list, choose the area, see the history', 'person-plus', 'unlistedapproval', 'dcr/unlisted-approval.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'clientretag' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'unlistedapproval');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'unlistedapproval';
