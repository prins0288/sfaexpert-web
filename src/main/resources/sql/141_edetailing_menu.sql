-- 141: menu E-Detailing (Presentations, Show to Client, E-Detailing Report). Safe to re-run.

USE acme_db;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'E-Detailing', 'Product visuals shown to the clients', 'easel', NULL, NULL, '_SELF', 11, 1, 1
FROM DUAL WHERE @eroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @eroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Presentations', 'Make the visuals of the products (admin)', 'collection-play', 'edetail_admin', 'edetail/edetail-admin.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_admin');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Show to Client', 'Show a visual to a client and record the time', 'easel', 'edetail_play', 'edetail/edetail-play.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_play');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'E-Detailing Report', 'Who showed what to which client, and for how long', 'bar-chart-line', 'edetail_report', 'edetail/edetail-report.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_report');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('edetail_admin','edetail_play','edetail_report');

USE globex_db;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'E-Detailing', 'Product visuals shown to the clients', 'easel', NULL, NULL, '_SELF', 11, 1, 1
FROM DUAL WHERE @eroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @eroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Presentations', 'Make the visuals of the products (admin)', 'collection-play', 'edetail_admin', 'edetail/edetail-admin.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_admin');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Show to Client', 'Show a visual to a client and record the time', 'easel', 'edetail_play', 'edetail/edetail-play.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_play');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'E-Detailing Report', 'Who showed what to which client, and for how long', 'bar-chart-line', 'edetail_report', 'edetail/edetail-report.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_report');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('edetail_admin','edetail_play','edetail_report');

USE initech_db;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'E-Detailing', 'Product visuals shown to the clients', 'easel', NULL, NULL, '_SELF', 11, 1, 1
FROM DUAL WHERE @eroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @eroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Presentations', 'Make the visuals of the products (admin)', 'collection-play', 'edetail_admin', 'edetail/edetail-admin.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_admin');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Show to Client', 'Show a visual to a client and record the time', 'easel', 'edetail_play', 'edetail/edetail-play.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_play');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'E-Detailing Report', 'Who showed what to which client, and for how long', 'bar-chart-line', 'edetail_report', 'edetail/edetail-report.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_report');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('edetail_admin','edetail_play','edetail_report');

USE sfa_demo;
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'E-Detailing', 'Product visuals shown to the clients', 'easel', NULL, NULL, '_SELF', 11, 1, 1
FROM DUAL WHERE @eroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @eroot := (SELECT id FROM company_menu_self WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @eroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Presentations', 'Make the visuals of the products (admin)', 'collection-play', 'edetail_admin', 'edetail/edetail-admin.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_admin');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'Show to Client', 'Show a visual to a client and record the time', 'easel', 'edetail_play', 'edetail/edetail-play.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_play');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @eroot, p.emp_id, 'WEB', 'E-Detailing Report', 'Who showed what to which client, and for how long', 'bar-chart-line', 'edetail_report', 'edetail/edetail-report.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @eroot LIMIT 1) p WHERE @eroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'edetail_report');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('edetail_admin','edetail_play','edetail_report');
