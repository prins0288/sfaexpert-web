-- 149: employee targets - target types (setting), monthly targets (item-wise or per employee), history log, menu. Safe to re-run.

USE acme_db;
CREATE TABLE IF NOT EXISTS target_type (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, code VARCHAR(30) NOT NULL, name VARCHAR(100) NOT NULL,
  basis VARCHAR(5) NOT NULL DEFAULT 'ITEM' COMMENT 'ITEM = a quantity for every item, EMP = one figure for the employee',
  unit_label VARCHAR(30) NULL COMMENT 'Qty / Rs / Calls ...', rate_basis VARCHAR(10) NULL COMMENT 'default rate of an item-wise target: PTS / PTR / MRP / PURCHASE / SAMPLE',
  conditional_allowed TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'items can be marked as conditional targets', sort_order INT NOT NULL DEFAULT 100, is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_target_type_code (code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='the kinds of target the company sets (setting)';
CREATE TABLE IF NOT EXISTS emp_target (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 = a target of the employee (not item-wise)',
  qty DECIMAL(14,2) NOT NULL, rate DECIMAL(12,2) NULL COMMENT 'rate used for the value (item-wise targets)', rate_basis VARCHAR(10) NULL, value DECIMAL(16,2) NOT NULL DEFAULT 0, conditional TINYINT(1) NOT NULL DEFAULT 0,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_emp_target (type_id, emp_id, t_year, t_month, item_id), KEY ix_emp_target_emp (emp_id, t_year, t_month), KEY ix_emp_target_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='monthly targets of employees';
CREATE TABLE IF NOT EXISTS emp_target_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, action VARCHAR(8) NOT NULL COMMENT 'FEED / UPDATE / COPY / DELETE', type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  old_qty DECIMAL(14,2) NULL, new_qty DECIMAL(14,2) NULL, by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, at_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(200) NULL,
  PRIMARY KEY (id), KEY ix_etl_emp (emp_id, t_year, t_month), KEY ix_etl_at (at_time)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who fed / changed / copied / deleted which target';
INSERT INTO target_type (code, name, basis, unit_label, rate_basis, conditional_allowed, sort_order) SELECT 'SALES_ITEM', 'Sales target (item-wise)', 'ITEM', 'Qty', 'PTS', 1, 10 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type);
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'SALES_VALUE', 'Sales value target', 'EMP', 'Rs', 20 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_VALUE') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'CALLS', 'Calls target', 'EMP', 'Calls', 30 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'CALLS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'NEW_CLIENTS', 'New clients target', 'EMP', 'Clients', 40 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'NEW_CLIENTS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Employee Target', 'Feed, update, copy, view and delete the targets of employees', 'bullseye', 'emptarget', 'master/employee-target.html', '_SELF', 62, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'emptarget');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'emptarget';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Target Types', 'The kinds of target the company sets (item-wise, sales value, calls ...)', 'sliders', 'targettypes', 'master/target-types.html', '_SELF', 63, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'targettypes');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'targettypes';

USE globex_db;
CREATE TABLE IF NOT EXISTS target_type (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, code VARCHAR(30) NOT NULL, name VARCHAR(100) NOT NULL,
  basis VARCHAR(5) NOT NULL DEFAULT 'ITEM' COMMENT 'ITEM = a quantity for every item, EMP = one figure for the employee',
  unit_label VARCHAR(30) NULL COMMENT 'Qty / Rs / Calls ...', rate_basis VARCHAR(10) NULL COMMENT 'default rate of an item-wise target: PTS / PTR / MRP / PURCHASE / SAMPLE',
  conditional_allowed TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'items can be marked as conditional targets', sort_order INT NOT NULL DEFAULT 100, is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_target_type_code (code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='the kinds of target the company sets (setting)';
CREATE TABLE IF NOT EXISTS emp_target (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 = a target of the employee (not item-wise)',
  qty DECIMAL(14,2) NOT NULL, rate DECIMAL(12,2) NULL COMMENT 'rate used for the value (item-wise targets)', rate_basis VARCHAR(10) NULL, value DECIMAL(16,2) NOT NULL DEFAULT 0, conditional TINYINT(1) NOT NULL DEFAULT 0,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_emp_target (type_id, emp_id, t_year, t_month, item_id), KEY ix_emp_target_emp (emp_id, t_year, t_month), KEY ix_emp_target_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='monthly targets of employees';
CREATE TABLE IF NOT EXISTS emp_target_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, action VARCHAR(8) NOT NULL COMMENT 'FEED / UPDATE / COPY / DELETE', type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  old_qty DECIMAL(14,2) NULL, new_qty DECIMAL(14,2) NULL, by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, at_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(200) NULL,
  PRIMARY KEY (id), KEY ix_etl_emp (emp_id, t_year, t_month), KEY ix_etl_at (at_time)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who fed / changed / copied / deleted which target';
INSERT INTO target_type (code, name, basis, unit_label, rate_basis, conditional_allowed, sort_order) SELECT 'SALES_ITEM', 'Sales target (item-wise)', 'ITEM', 'Qty', 'PTS', 1, 10 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type);
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'SALES_VALUE', 'Sales value target', 'EMP', 'Rs', 20 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_VALUE') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'CALLS', 'Calls target', 'EMP', 'Calls', 30 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'CALLS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'NEW_CLIENTS', 'New clients target', 'EMP', 'Clients', 40 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'NEW_CLIENTS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Employee Target', 'Feed, update, copy, view and delete the targets of employees', 'bullseye', 'emptarget', 'master/employee-target.html', '_SELF', 62, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'emptarget');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'emptarget';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Target Types', 'The kinds of target the company sets (item-wise, sales value, calls ...)', 'sliders', 'targettypes', 'master/target-types.html', '_SELF', 63, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'targettypes');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'targettypes';

USE initech_db;
CREATE TABLE IF NOT EXISTS target_type (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, code VARCHAR(30) NOT NULL, name VARCHAR(100) NOT NULL,
  basis VARCHAR(5) NOT NULL DEFAULT 'ITEM' COMMENT 'ITEM = a quantity for every item, EMP = one figure for the employee',
  unit_label VARCHAR(30) NULL COMMENT 'Qty / Rs / Calls ...', rate_basis VARCHAR(10) NULL COMMENT 'default rate of an item-wise target: PTS / PTR / MRP / PURCHASE / SAMPLE',
  conditional_allowed TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'items can be marked as conditional targets', sort_order INT NOT NULL DEFAULT 100, is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_target_type_code (code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='the kinds of target the company sets (setting)';
CREATE TABLE IF NOT EXISTS emp_target (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 = a target of the employee (not item-wise)',
  qty DECIMAL(14,2) NOT NULL, rate DECIMAL(12,2) NULL COMMENT 'rate used for the value (item-wise targets)', rate_basis VARCHAR(10) NULL, value DECIMAL(16,2) NOT NULL DEFAULT 0, conditional TINYINT(1) NOT NULL DEFAULT 0,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_emp_target (type_id, emp_id, t_year, t_month, item_id), KEY ix_emp_target_emp (emp_id, t_year, t_month), KEY ix_emp_target_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='monthly targets of employees';
CREATE TABLE IF NOT EXISTS emp_target_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, action VARCHAR(8) NOT NULL COMMENT 'FEED / UPDATE / COPY / DELETE', type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  old_qty DECIMAL(14,2) NULL, new_qty DECIMAL(14,2) NULL, by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, at_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(200) NULL,
  PRIMARY KEY (id), KEY ix_etl_emp (emp_id, t_year, t_month), KEY ix_etl_at (at_time)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who fed / changed / copied / deleted which target';
INSERT INTO target_type (code, name, basis, unit_label, rate_basis, conditional_allowed, sort_order) SELECT 'SALES_ITEM', 'Sales target (item-wise)', 'ITEM', 'Qty', 'PTS', 1, 10 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type);
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'SALES_VALUE', 'Sales value target', 'EMP', 'Rs', 20 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_VALUE') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'CALLS', 'Calls target', 'EMP', 'Calls', 30 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'CALLS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'NEW_CLIENTS', 'New clients target', 'EMP', 'Clients', 40 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'NEW_CLIENTS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Employee Target', 'Feed, update, copy, view and delete the targets of employees', 'bullseye', 'emptarget', 'master/employee-target.html', '_SELF', 62, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'emptarget');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'emptarget';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Target Types', 'The kinds of target the company sets (item-wise, sales value, calls ...)', 'sliders', 'targettypes', 'master/target-types.html', '_SELF', 63, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'targettypes');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'targettypes';

USE sfa_demo;
CREATE TABLE IF NOT EXISTS target_type (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, code VARCHAR(30) NOT NULL, name VARCHAR(100) NOT NULL,
  basis VARCHAR(5) NOT NULL DEFAULT 'ITEM' COMMENT 'ITEM = a quantity for every item, EMP = one figure for the employee',
  unit_label VARCHAR(30) NULL COMMENT 'Qty / Rs / Calls ...', rate_basis VARCHAR(10) NULL COMMENT 'default rate of an item-wise target: PTS / PTR / MRP / PURCHASE / SAMPLE',
  conditional_allowed TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'items can be marked as conditional targets', sort_order INT NOT NULL DEFAULT 100, is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_target_type_code (code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='the kinds of target the company sets (setting)';
CREATE TABLE IF NOT EXISTS emp_target (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 = a target of the employee (not item-wise)',
  qty DECIMAL(14,2) NOT NULL, rate DECIMAL(12,2) NULL COMMENT 'rate used for the value (item-wise targets)', rate_basis VARCHAR(10) NULL, value DECIMAL(16,2) NOT NULL DEFAULT 0, conditional TINYINT(1) NOT NULL DEFAULT 0,
  created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_emp_target (type_id, emp_id, t_year, t_month, item_id), KEY ix_emp_target_emp (emp_id, t_year, t_month), KEY ix_emp_target_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='monthly targets of employees';
CREATE TABLE IF NOT EXISTS emp_target_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, action VARCHAR(8) NOT NULL COMMENT 'FEED / UPDATE / COPY / DELETE', type_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, t_year SMALLINT NOT NULL, t_month TINYINT NOT NULL, item_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  old_qty DECIMAL(14,2) NULL, new_qty DECIMAL(14,2) NULL, by_emp VARCHAR(40) NULL, by_name VARCHAR(160) NULL, at_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, note VARCHAR(200) NULL,
  PRIMARY KEY (id), KEY ix_etl_emp (emp_id, t_year, t_month), KEY ix_etl_at (at_time)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who fed / changed / copied / deleted which target';
INSERT INTO target_type (code, name, basis, unit_label, rate_basis, conditional_allowed, sort_order) SELECT 'SALES_ITEM', 'Sales target (item-wise)', 'ITEM', 'Qty', 'PTS', 1, 10 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type);
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'SALES_VALUE', 'Sales value target', 'EMP', 'Rs', 20 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_VALUE') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'CALLS', 'Calls target', 'EMP', 'Calls', 30 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'CALLS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO target_type (code, name, basis, unit_label, sort_order) SELECT 'NEW_CLIENTS', 'New clients target', 'EMP', 'Clients', 40 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM target_type WHERE code = 'NEW_CLIENTS') AND EXISTS (SELECT 1 FROM target_type WHERE code = 'SALES_ITEM');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Employee Target', 'Feed, update, copy, view and delete the targets of employees', 'bullseye', 'emptarget', 'master/employee-target.html', '_SELF', 62, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'emptarget');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'emptarget';
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Target Types', 'The kinds of target the company sets (item-wise, sales value, calls ...)', 'sliders', 'targettypes', 'master/target-types.html', '_SELF', 63, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'passwordreset' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'targettypes');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'targettypes';
