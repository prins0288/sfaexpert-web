-- 143: e-detailing PLAN: the MR plans which slides to show to which client, shows the plan later (or shows without a plan). Run after 140-142. Safe to re-run.

USE acme_db;
CREATE TABLE IF NOT EXISTS edetail_plan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none', client_id BIGINT NULL, client_name VARCHAR(200) NULL,
  plan_date DATE NULL, note VARCHAR(500) NULL, status VARCHAR(10) NOT NULL DEFAULT 'PLANNED' COMMENT 'PLANNED / DONE / CANCELLED', done_at DATETIME NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_plan_emp (emp_id, status, plan_date), KEY ix_edetail_plan_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: which slides the MR will show to which client';
CREATE TABLE IF NOT EXISTS edetail_plan_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, plan_id BIGINT UNSIGNED NOT NULL, slide_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_plan_slide (plan_id, slide_id), CONSTRAINT fk_edetail_ps_plan FOREIGN KEY (plan_id) REFERENCES edetail_plan (id) ON DELETE CASCADE, CONSTRAINT fk_edetail_ps_slide FOREIGN KEY (slide_id) REFERENCES edetail_slide (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'plan_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN plan_id BIGINT UNSIGNED NULL COMMENT ''the plan this showing came from (NULL = shown without a plan)'' AFTER emp_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'My Visual Plan', 'Plan which slides to show to which client', 'calendar-check', 'edetail_plan', 'edetail/edetail-plan.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_plan');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'edetail_plan';

USE globex_db;
CREATE TABLE IF NOT EXISTS edetail_plan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none', client_id BIGINT NULL, client_name VARCHAR(200) NULL,
  plan_date DATE NULL, note VARCHAR(500) NULL, status VARCHAR(10) NOT NULL DEFAULT 'PLANNED' COMMENT 'PLANNED / DONE / CANCELLED', done_at DATETIME NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_plan_emp (emp_id, status, plan_date), KEY ix_edetail_plan_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: which slides the MR will show to which client';
CREATE TABLE IF NOT EXISTS edetail_plan_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, plan_id BIGINT UNSIGNED NOT NULL, slide_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_plan_slide (plan_id, slide_id), CONSTRAINT fk_edetail_ps_plan FOREIGN KEY (plan_id) REFERENCES edetail_plan (id) ON DELETE CASCADE, CONSTRAINT fk_edetail_ps_slide FOREIGN KEY (slide_id) REFERENCES edetail_slide (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'plan_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN plan_id BIGINT UNSIGNED NULL COMMENT ''the plan this showing came from (NULL = shown without a plan)'' AFTER emp_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'My Visual Plan', 'Plan which slides to show to which client', 'calendar-check', 'edetail_plan', 'edetail/edetail-plan.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_plan');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'edetail_plan';

USE initech_db;
CREATE TABLE IF NOT EXISTS edetail_plan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none', client_id BIGINT NULL, client_name VARCHAR(200) NULL,
  plan_date DATE NULL, note VARCHAR(500) NULL, status VARCHAR(10) NOT NULL DEFAULT 'PLANNED' COMMENT 'PLANNED / DONE / CANCELLED', done_at DATETIME NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_plan_emp (emp_id, status, plan_date), KEY ix_edetail_plan_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: which slides the MR will show to which client';
CREATE TABLE IF NOT EXISTS edetail_plan_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, plan_id BIGINT UNSIGNED NOT NULL, slide_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_plan_slide (plan_id, slide_id), CONSTRAINT fk_edetail_ps_plan FOREIGN KEY (plan_id) REFERENCES edetail_plan (id) ON DELETE CASCADE, CONSTRAINT fk_edetail_ps_slide FOREIGN KEY (slide_id) REFERENCES edetail_slide (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'plan_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN plan_id BIGINT UNSIGNED NULL COMMENT ''the plan this showing came from (NULL = shown without a plan)'' AFTER emp_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'My Visual Plan', 'Plan which slides to show to which client', 'calendar-check', 'edetail_plan', 'edetail/edetail-plan.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_plan');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'edetail_plan';

USE sfa_demo;
CREATE TABLE IF NOT EXISTS edetail_plan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none', client_id BIGINT NULL, client_name VARCHAR(200) NULL,
  plan_date DATE NULL, note VARCHAR(500) NULL, status VARCHAR(10) NOT NULL DEFAULT 'PLANNED' COMMENT 'PLANNED / DONE / CANCELLED', done_at DATETIME NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_plan_emp (emp_id, status, plan_date), KEY ix_edetail_plan_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: which slides the MR will show to which client';
CREATE TABLE IF NOT EXISTS edetail_plan_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, plan_id BIGINT UNSIGNED NOT NULL, slide_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_plan_slide (plan_id, slide_id), CONSTRAINT fk_edetail_ps_plan FOREIGN KEY (plan_id) REFERENCES edetail_plan (id) ON DELETE CASCADE, CONSTRAINT fk_edetail_ps_slide FOREIGN KEY (slide_id) REFERENCES edetail_slide (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'plan_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN plan_id BIGINT UNSIGNED NULL COMMENT ''the plan this showing came from (NULL = shown without a plan)'' AFTER emp_id', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'My Visual Plan', 'Plan which slides to show to which client', 'calendar-check', 'edetail_plan', 'edetail/edetail-plan.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_plan');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'edetail_plan';
