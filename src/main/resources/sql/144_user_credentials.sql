-- 144: User Credentials report (user name / password, login as the user, share by mail) + the share settings (login link, Play Store / App Store links). Safe to re-run.

USE acme_db;
CREATE TABLE IF NOT EXISTS credential_share_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(500) NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='login share: LOGIN_URL, PLAY_URL, IOS_URL, APP_NAME, SUPPORT_TEXT';
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Administration', 'Administration', 'shield-lock', NULL, NULL, '_SELF', 30, 1, 1
FROM DUAL WHERE @aroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @aroot, p.emp_id, 'WEB', 'User Credentials', 'User names and passwords, login as a user, share by mail', 'key', 'user_credentials', 'admin/user-credentials.html', '_SELF', 90, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @aroot LIMIT 1) p WHERE @aroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'user_credentials');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'user_credentials';

USE globex_db;
CREATE TABLE IF NOT EXISTS credential_share_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(500) NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='login share: LOGIN_URL, PLAY_URL, IOS_URL, APP_NAME, SUPPORT_TEXT';
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Administration', 'Administration', 'shield-lock', NULL, NULL, '_SELF', 30, 1, 1
FROM DUAL WHERE @aroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @aroot, p.emp_id, 'WEB', 'User Credentials', 'User names and passwords, login as a user, share by mail', 'key', 'user_credentials', 'admin/user-credentials.html', '_SELF', 90, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @aroot LIMIT 1) p WHERE @aroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'user_credentials');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'user_credentials';

USE initech_db;
CREATE TABLE IF NOT EXISTS credential_share_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(500) NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='login share: LOGIN_URL, PLAY_URL, IOS_URL, APP_NAME, SUPPORT_TEXT';
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Administration', 'Administration', 'shield-lock', NULL, NULL, '_SELF', 30, 1, 1
FROM DUAL WHERE @aroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @aroot, p.emp_id, 'WEB', 'User Credentials', 'User names and passwords, login as a user, share by mail', 'key', 'user_credentials', 'admin/user-credentials.html', '_SELF', 90, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @aroot LIMIT 1) p WHERE @aroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'user_credentials');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'user_credentials';

USE sfa_demo;
CREATE TABLE IF NOT EXISTS credential_share_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(500) NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='login share: LOGIN_URL, PLAY_URL, IOS_URL, APP_NAME, SUPPORT_TEXT';
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Administration', 'Administration', 'shield-lock', NULL, NULL, '_SELF', 30, 1, 1
FROM DUAL WHERE @aroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @aroot := (SELECT id FROM company_menu_self WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @aroot, p.emp_id, 'WEB', 'User Credentials', 'User names and passwords, login as a user, share by mail', 'key', 'user_credentials', 'admin/user-credentials.html', '_SELF', 90, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @aroot LIMIT 1) p WHERE @aroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'user_credentials');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page = 'user_credentials';
