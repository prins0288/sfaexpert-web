-- 139: menu Learning (My Learning, Courses, Assign Training, Training Results). Safe to re-run.

USE acme_db;
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Learning', 'Induction and training (LMS)', 'mortarboard', NULL, NULL, '_SELF', 10, 1, 1
FROM DUAL WHERE @lroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @lroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'My Learning', 'Courses and inductions given to me', 'mortarboard', 'lms_my', 'lms/lms-my.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_my');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Courses', 'Make courses, lessons and tests (admin)', 'journal-richtext', 'lms_courses', 'lms/lms-courses.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_courses');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Assign Training', 'Give a course or induction to employees', 'person-plus', 'lms_assign', 'lms/lms-assign.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_assign');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Training Results', 'Who finished, passed or is pending', 'bar-chart-line', 'lms_results', 'lms/lms-results.html', '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_results');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('lms_my','lms_courses','lms_assign','lms_results');

USE globex_db;
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Learning', 'Induction and training (LMS)', 'mortarboard', NULL, NULL, '_SELF', 10, 1, 1
FROM DUAL WHERE @lroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @lroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'My Learning', 'Courses and inductions given to me', 'mortarboard', 'lms_my', 'lms/lms-my.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_my');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Courses', 'Make courses, lessons and tests (admin)', 'journal-richtext', 'lms_courses', 'lms/lms-courses.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_courses');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Assign Training', 'Give a course or induction to employees', 'person-plus', 'lms_assign', 'lms/lms-assign.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_assign');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Training Results', 'Who finished, passed or is pending', 'bar-chart-line', 'lms_results', 'lms/lms-results.html', '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_results');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('lms_my','lms_courses','lms_assign','lms_results');

USE initech_db;
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Learning', 'Induction and training (LMS)', 'mortarboard', NULL, NULL, '_SELF', 10, 1, 1
FROM DUAL WHERE @lroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @lroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'My Learning', 'Courses and inductions given to me', 'mortarboard', 'lms_my', 'lms/lms-my.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_my');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Courses', 'Make courses, lessons and tests (admin)', 'journal-richtext', 'lms_courses', 'lms/lms-courses.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_courses');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Assign Training', 'Give a course or induction to employees', 'person-plus', 'lms_assign', 'lms/lms-assign.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_assign');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Training Results', 'Who finished, passed or is pending', 'bar-chart-line', 'lms_results', 'lms/lms-results.html', '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_results');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('lms_my','lms_courses','lms_assign','lms_results');

USE sfa_demo;
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, (SELECT emp_id FROM company_menu_self WHERE parent_id IS NULL ORDER BY id LIMIT 1), 'WEB', 'Learning', 'Induction and training (LMS)', 'mortarboard', NULL, NULL, '_SELF', 10, 1, 1
FROM DUAL WHERE @lroot IS NULL AND EXISTS (SELECT 1 FROM company_menu_self);
SET @lroot := (SELECT id FROM company_menu_self WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0) LIMIT 1);
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE id = @lroot;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'My Learning', 'Courses and inductions given to me', 'mortarboard', 'lms_my', 'lms/lms-my.html', '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_my');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Courses', 'Make courses, lessons and tests (admin)', 'journal-richtext', 'lms_courses', 'lms/lms-courses.html', '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_courses');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Assign Training', 'Give a course or induction to employees', 'person-plus', 'lms_assign', 'lms/lms-assign.html', '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_assign');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @lroot, p.emp_id, 'WEB', 'Training Results', 'Who finished, passed or is pending', 'bar-chart-line', 'lms_results', 'lms/lms-results.html', '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @lroot LIMIT 1) p WHERE @lroot IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'lms_results');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('lms_my','lms_courses','lms_assign','lms_results');
