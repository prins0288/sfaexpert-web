-- 149: menu sorted into the categories of the old application (Master > Master Type Create / Leave Master / HR Master / Master Entry / Feed Clients / Mapping / Data Transfer / Universal Data / Expense,
--      Reports > DCR / Tour / Expense / Additional Reports, Updations, Requests, Utilities > HR Module / Broadcast ...).
--      ONLY the place of the existing menu rows changes (parent_id, sort_order). No label, page, href or logic is changed, no row is deleted.
--      Groups that become empty are switched off (is_active = 0). Run after 146, 147 and 148 (so the loan / adjustment / unlisted approval pages are moved too). Safe to re-run.
--      Before the first change a copy of the menu is kept in company_menu_self_bak149 (how to go back: see the end of this file).
--      Employees that saved their own menu layout (menu_visibility) keep their own layout for the rows they changed.

USE acme_db;
-- safety copy of the menu as it was before (made once; a re-run keeps the first copy)
CREATE TABLE IF NOT EXISTS company_menu_self_bak149 AS SELECT * FROM company_menu_self;
-- 1) the top level groups
SET @r_masters := (SELECT id FROM company_menu_self WHERE label = 'Masters' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Reports', NULL, 'file-earmark-bar-graph', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_reports IS NULL;
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Utilities', NULL, 'tools', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_utilities IS NULL;
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Requests', NULL, 'check2-square', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_requests IS NULL;
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Updations', NULL, 'arrow-repeat', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_updations IS NULL;
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
-- 2) the groups inside (existing ones are found by name, missing ones are created)
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Type Create', NULL, 'collection', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_mtc IS NULL;
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Leave Master', NULL, 'calendar-check', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_leave IS NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'HR Master', NULL, 'people', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_hrm IS NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Entry', NULL, 'pencil-square', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_entry IS NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 5 WHERE id = @g_entry AND @g_entry IS NOT NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Copy Data', NULL, 'files', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_copy IS NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 6 WHERE id = @g_copy AND @g_copy IS NOT NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Feed Clients', NULL, 'person-plus', NULL, NULL, '_SELF', 7, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_feed IS NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 7 WHERE id = @g_feed AND @g_feed IS NOT NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Mapping', NULL, 'diagram-3', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_map IS NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 8 WHERE id = @g_map AND @g_map IS NOT NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Data Transfer', NULL, 'arrow-left-right', NULL, NULL, '_SELF', 9, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_xfer IS NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 9 WHERE id = @g_xfer AND @g_xfer IS NOT NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Sponsor Data', NULL, 'briefcase', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_spons IS NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_spons AND @g_spons IS NOT NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Universal Data', NULL, 'globe2', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_univ IS NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Expense', NULL, 'cash-stack', NULL, NULL, '_SELF', 12, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_exp IS NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 12 WHERE id = @g_exp AND @g_exp IS NOT NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'HR Module', NULL, 'person-badge', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_hrmod IS NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'Broadcast', NULL, 'megaphone', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_bcast IS NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'DCR Reports', NULL, 'journal-text', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rdcr IS NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Tour Reports', NULL, 'map', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rtour IS NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Expense Reports', NULL, 'cash-coin', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rexp IS NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Additional Reports', NULL, 'bar-chart-line', NULL, NULL, '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_radd IS NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 4 WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 3) every page goes to its group (only parent and order change - names, links, pages stay as they are)
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 1 WHERE label = 'Speciality' AND page = 'specialitymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 2 WHERE label = 'Degree' AND page = 'degreemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 3 WHERE label = 'Category' AND page = 'categorymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 4 WHERE label = 'Item Type' AND page = 'itemtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 5 WHERE label = 'Bank' AND page = 'bankmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 6 WHERE label = 'Division' AND page = 'division' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 7 WHERE label = 'Image Type' AND page = 'imagetypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 8 WHERE label = 'Meeting Type' AND page = 'meetingtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 9 WHERE label = 'Travel Type' AND page = 'traveltypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 10 WHERE label = 'Sponsorship Type' AND page = 'sponsorshiptypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 11 WHERE label = 'Document' AND page = 'documentmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 12 WHERE label = 'Salutation' AND page = 'salutationmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 13 WHERE label = 'Client Type' AND page = 'clienttype' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 1 WHERE label = 'Leave Master' AND page = 'hrleavemaster' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 2 WHERE label = 'Mark Attendance / Leave' AND page = 'markattendance' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrm, sort_order = 1 WHERE label = 'Loans & Advances' AND page = 'hrloans' AND @g_hrm IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_masters, sort_order = 4 WHERE label = 'Daily Expense' AND page = 'dailyexpense' AND @r_masters IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 1 WHERE label = 'Create Employee' AND page = 'createemployee' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 2 WHERE label = 'Create Designation' AND page = 'designationmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 3 WHERE label = 'Create District' AND page = 'hq' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 4 WHERE label = 'Create State' AND page = 'state' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 10 WHERE label = 'Area' AND page = 'area' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 11 WHERE label = 'Route' AND page = 'route' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 12 WHERE label = 'HQ Group' AND page = 'hqgroupmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 13 WHERE label = 'Visit Type' AND page = 'visittype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 14 WHERE label = 'Activity Type' AND page = 'activitytype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 15 WHERE label = 'Holiday Master' AND page = 'holidaymaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 16 WHERE label = 'Item' AND page = 'itemmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 17 WHERE label = 'Brand' AND page = 'brandmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 18 WHERE label = 'Products' AND page = 'products' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 19 WHERE label = 'Create Multiple Sample' AND page = 'samplemulticreate' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 20 WHERE label = 'Menu Master' AND page = 'menumaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 21 WHERE label = 'Menu Copy' AND page = 'menucopy' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 22 WHERE label = 'Permission Master' AND page = 'permissionmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 30 WHERE label = 'DCR Tabs' AND page = 'dcrworktype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 31 WHERE label = 'DCR Rules' AND page = 'dcrrules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 32 WHERE label = 'Attendance Rules' AND page = 'attendancerules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 33 WHERE label = 'Senior Client Access' AND page = 'seniorclient' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 10 WHERE label = 'Client Master' AND page = 'clientmaster' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 11 WHERE label = 'Client' AND page = 'client' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_map, sort_order = 20 WHERE label = 'Route-Area Map' AND page = 'routearea' AND @g_map IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 10 WHERE label = 'Data Transfer / Copy' AND page = 'datatransfer' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 11 WHERE label = 'Transfer History' AND page = 'transferhistory' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 20 WHERE label = 'Expense Setup' AND page = 'expensesetup' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 21 WHERE label = 'Fixed Expense' AND page = 'fixedexpense' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 22 WHERE label = 'Expense Master' AND page = 'expensemaster' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 23 WHERE label = 'Area Type Master' AND page = 'areatype' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 1 WHERE label = 'State' AND page = 'state' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 2 WHERE label = 'HQ' AND page = 'hq' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 3 WHERE label = 'Zone' AND page = 'zone' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 4 WHERE label = 'Country' AND page = 'country' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 1 WHERE label = 'Client Retag Approval' AND page = 'clientretag' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 2 WHERE label = 'Unlisted Client Approval' AND page = 'unlistedapproval' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 1 WHERE label = 'Password Reset' AND page = 'passwordreset' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 2 WHERE label = 'Team Hierarchy' AND page = 'teamhierarchy' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 3 WHERE label = 'DCR Permissions' AND page = 'dcrpermission' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 1 WHERE label = 'HR Setup' AND page = 'hrsetup' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 2 WHERE label = 'HR Settings' AND page = 'hrsettings' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 3 WHERE label = 'HR Roles & Access' AND page = 'hrroles' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 4 WHERE label = 'HR Audit Log' AND page = 'hraudit' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 5 WHERE label = 'Salary Head Master' AND page = 'salaryhead' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 6 WHERE label = 'Employee Salary' AND page = 'empsalary' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 7 WHERE label = 'Payroll' AND page = 'payroll' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 8 WHERE label = 'Salary Hold' AND page = 'salaryhold' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 9 WHERE label = 'Salary Slip Design' AND page = 'slipdesign' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 10 WHERE label = 'Bonus & Pay Adjustments' AND page = 'hradjust' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 11 WHERE label = 'My Leave' AND page = 'myleave' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 12 WHERE label = 'My Salary Slip' AND page = 'mypayslip' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 13 WHERE label = 'My Loans & Advances' AND page = 'myloans' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_bcast, sort_order = 1 WHERE label = 'Marquee Message' AND page = 'marqueemessage' AND @g_bcast IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 1 WHERE label = 'DCR Report' AND page = 'dcrreport' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 2 WHERE label = 'DCR' AND page = 'dcrsubmit' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rtour, sort_order = 1 WHERE label = 'Tour Plan' AND page = 'tourplan' AND @g_rtour IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 1 WHERE label = 'Expense Statement' AND page = 'expensestatement' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 2 WHERE label = 'Expense Dashboard' AND page = 'expensedashboard' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 1 WHERE label = 'Attendance Report' AND page = 'attendancereport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 2 WHERE label = 'Calendar Report' AND page = 'calendarreport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 3 WHERE label = 'Menu Audit Report' AND page = 'menuauditreport' AND @g_radd IS NOT NULL;
-- 4) groups that are empty now are switched off (nothing is deleted); the new groups are on only while they hold a page
SET @x0 := (SELECT id FROM company_menu_self WHERE label = 'Geography' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x0 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x0 AND @x0 IS NOT NULL AND @n = 0;
SET @x1 := (SELECT id FROM company_menu_self WHERE label = 'Parties' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x1 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x1 AND @x1 IS NOT NULL AND @n = 0;
SET @x2 := (SELECT id FROM company_menu_self WHERE label = 'Catalog' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x2 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x2 AND @x2 IS NOT NULL AND @n = 0;
SET @x3 := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x3 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x3 AND @x3 IS NOT NULL AND @n = 0;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_mtc AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_leave AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrm AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_univ AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrmod AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_bcast AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rdcr AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rtour AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rexp AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_radd AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 5) order of the top level (Home, Master, View, Inventory, Updations, Requests, Location, Utilities, Sales, Mail, then our own)
UPDATE company_menu_self SET sort_order = 1 WHERE label = 'Dashboard' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 2 WHERE label = 'Masters' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 3 WHERE label = 'Reports' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 4 WHERE label = 'Inventory' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 5 WHERE label = 'Updations' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 6 WHERE label = 'Requests' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 7 WHERE label = 'Location' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 8 WHERE label = 'Utilities' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 9 WHERE label = 'Sales' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 10 WHERE label = 'Mail' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 11 WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 12 WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 13 WHERE label = 'AI' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 14 WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0);

USE globex_db;
-- safety copy of the menu as it was before (made once; a re-run keeps the first copy)
CREATE TABLE IF NOT EXISTS company_menu_self_bak149 AS SELECT * FROM company_menu_self;
-- 1) the top level groups
SET @r_masters := (SELECT id FROM company_menu_self WHERE label = 'Masters' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Reports', NULL, 'file-earmark-bar-graph', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_reports IS NULL;
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Utilities', NULL, 'tools', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_utilities IS NULL;
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Requests', NULL, 'check2-square', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_requests IS NULL;
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Updations', NULL, 'arrow-repeat', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_updations IS NULL;
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
-- 2) the groups inside (existing ones are found by name, missing ones are created)
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Type Create', NULL, 'collection', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_mtc IS NULL;
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Leave Master', NULL, 'calendar-check', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_leave IS NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'HR Master', NULL, 'people', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_hrm IS NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Entry', NULL, 'pencil-square', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_entry IS NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 5 WHERE id = @g_entry AND @g_entry IS NOT NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Copy Data', NULL, 'files', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_copy IS NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 6 WHERE id = @g_copy AND @g_copy IS NOT NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Feed Clients', NULL, 'person-plus', NULL, NULL, '_SELF', 7, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_feed IS NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 7 WHERE id = @g_feed AND @g_feed IS NOT NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Mapping', NULL, 'diagram-3', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_map IS NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 8 WHERE id = @g_map AND @g_map IS NOT NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Data Transfer', NULL, 'arrow-left-right', NULL, NULL, '_SELF', 9, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_xfer IS NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 9 WHERE id = @g_xfer AND @g_xfer IS NOT NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Sponsor Data', NULL, 'briefcase', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_spons IS NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_spons AND @g_spons IS NOT NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Universal Data', NULL, 'globe2', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_univ IS NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Expense', NULL, 'cash-stack', NULL, NULL, '_SELF', 12, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_exp IS NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 12 WHERE id = @g_exp AND @g_exp IS NOT NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'HR Module', NULL, 'person-badge', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_hrmod IS NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'Broadcast', NULL, 'megaphone', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_bcast IS NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'DCR Reports', NULL, 'journal-text', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rdcr IS NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Tour Reports', NULL, 'map', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rtour IS NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Expense Reports', NULL, 'cash-coin', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rexp IS NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Additional Reports', NULL, 'bar-chart-line', NULL, NULL, '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_radd IS NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 4 WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 3) every page goes to its group (only parent and order change - names, links, pages stay as they are)
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 1 WHERE label = 'Speciality' AND page = 'specialitymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 2 WHERE label = 'Degree' AND page = 'degreemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 3 WHERE label = 'Category' AND page = 'categorymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 4 WHERE label = 'Item Type' AND page = 'itemtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 5 WHERE label = 'Bank' AND page = 'bankmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 6 WHERE label = 'Division' AND page = 'division' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 7 WHERE label = 'Image Type' AND page = 'imagetypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 8 WHERE label = 'Meeting Type' AND page = 'meetingtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 9 WHERE label = 'Travel Type' AND page = 'traveltypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 10 WHERE label = 'Sponsorship Type' AND page = 'sponsorshiptypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 11 WHERE label = 'Document' AND page = 'documentmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 12 WHERE label = 'Salutation' AND page = 'salutationmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 13 WHERE label = 'Client Type' AND page = 'clienttype' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 1 WHERE label = 'Leave Master' AND page = 'hrleavemaster' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 2 WHERE label = 'Mark Attendance / Leave' AND page = 'markattendance' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrm, sort_order = 1 WHERE label = 'Loans & Advances' AND page = 'hrloans' AND @g_hrm IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_masters, sort_order = 4 WHERE label = 'Daily Expense' AND page = 'dailyexpense' AND @r_masters IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 1 WHERE label = 'Create Employee' AND page = 'createemployee' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 2 WHERE label = 'Create Designation' AND page = 'designationmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 3 WHERE label = 'Create District' AND page = 'hq' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 4 WHERE label = 'Create State' AND page = 'state' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 10 WHERE label = 'Area' AND page = 'area' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 11 WHERE label = 'Route' AND page = 'route' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 12 WHERE label = 'HQ Group' AND page = 'hqgroupmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 13 WHERE label = 'Visit Type' AND page = 'visittype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 14 WHERE label = 'Activity Type' AND page = 'activitytype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 15 WHERE label = 'Holiday Master' AND page = 'holidaymaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 16 WHERE label = 'Item' AND page = 'itemmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 17 WHERE label = 'Brand' AND page = 'brandmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 18 WHERE label = 'Products' AND page = 'products' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 19 WHERE label = 'Create Multiple Sample' AND page = 'samplemulticreate' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 20 WHERE label = 'Menu Master' AND page = 'menumaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 21 WHERE label = 'Menu Copy' AND page = 'menucopy' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 22 WHERE label = 'Permission Master' AND page = 'permissionmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 30 WHERE label = 'DCR Tabs' AND page = 'dcrworktype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 31 WHERE label = 'DCR Rules' AND page = 'dcrrules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 32 WHERE label = 'Attendance Rules' AND page = 'attendancerules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 33 WHERE label = 'Senior Client Access' AND page = 'seniorclient' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 10 WHERE label = 'Client Master' AND page = 'clientmaster' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 11 WHERE label = 'Client' AND page = 'client' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_map, sort_order = 20 WHERE label = 'Route-Area Map' AND page = 'routearea' AND @g_map IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 10 WHERE label = 'Data Transfer / Copy' AND page = 'datatransfer' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 11 WHERE label = 'Transfer History' AND page = 'transferhistory' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 20 WHERE label = 'Expense Setup' AND page = 'expensesetup' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 21 WHERE label = 'Fixed Expense' AND page = 'fixedexpense' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 22 WHERE label = 'Expense Master' AND page = 'expensemaster' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 23 WHERE label = 'Area Type Master' AND page = 'areatype' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 1 WHERE label = 'State' AND page = 'state' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 2 WHERE label = 'HQ' AND page = 'hq' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 3 WHERE label = 'Zone' AND page = 'zone' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 4 WHERE label = 'Country' AND page = 'country' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 1 WHERE label = 'Client Retag Approval' AND page = 'clientretag' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 2 WHERE label = 'Unlisted Client Approval' AND page = 'unlistedapproval' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 1 WHERE label = 'Password Reset' AND page = 'passwordreset' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 2 WHERE label = 'Team Hierarchy' AND page = 'teamhierarchy' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 3 WHERE label = 'DCR Permissions' AND page = 'dcrpermission' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 1 WHERE label = 'HR Setup' AND page = 'hrsetup' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 2 WHERE label = 'HR Settings' AND page = 'hrsettings' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 3 WHERE label = 'HR Roles & Access' AND page = 'hrroles' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 4 WHERE label = 'HR Audit Log' AND page = 'hraudit' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 5 WHERE label = 'Salary Head Master' AND page = 'salaryhead' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 6 WHERE label = 'Employee Salary' AND page = 'empsalary' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 7 WHERE label = 'Payroll' AND page = 'payroll' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 8 WHERE label = 'Salary Hold' AND page = 'salaryhold' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 9 WHERE label = 'Salary Slip Design' AND page = 'slipdesign' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 10 WHERE label = 'Bonus & Pay Adjustments' AND page = 'hradjust' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 11 WHERE label = 'My Leave' AND page = 'myleave' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 12 WHERE label = 'My Salary Slip' AND page = 'mypayslip' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 13 WHERE label = 'My Loans & Advances' AND page = 'myloans' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_bcast, sort_order = 1 WHERE label = 'Marquee Message' AND page = 'marqueemessage' AND @g_bcast IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 1 WHERE label = 'DCR Report' AND page = 'dcrreport' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 2 WHERE label = 'DCR' AND page = 'dcrsubmit' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rtour, sort_order = 1 WHERE label = 'Tour Plan' AND page = 'tourplan' AND @g_rtour IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 1 WHERE label = 'Expense Statement' AND page = 'expensestatement' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 2 WHERE label = 'Expense Dashboard' AND page = 'expensedashboard' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 1 WHERE label = 'Attendance Report' AND page = 'attendancereport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 2 WHERE label = 'Calendar Report' AND page = 'calendarreport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 3 WHERE label = 'Menu Audit Report' AND page = 'menuauditreport' AND @g_radd IS NOT NULL;
-- 4) groups that are empty now are switched off (nothing is deleted); the new groups are on only while they hold a page
SET @x0 := (SELECT id FROM company_menu_self WHERE label = 'Geography' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x0 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x0 AND @x0 IS NOT NULL AND @n = 0;
SET @x1 := (SELECT id FROM company_menu_self WHERE label = 'Parties' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x1 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x1 AND @x1 IS NOT NULL AND @n = 0;
SET @x2 := (SELECT id FROM company_menu_self WHERE label = 'Catalog' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x2 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x2 AND @x2 IS NOT NULL AND @n = 0;
SET @x3 := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x3 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x3 AND @x3 IS NOT NULL AND @n = 0;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_mtc AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_leave AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrm AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_univ AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrmod AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_bcast AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rdcr AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rtour AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rexp AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_radd AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 5) order of the top level (Home, Master, View, Inventory, Updations, Requests, Location, Utilities, Sales, Mail, then our own)
UPDATE company_menu_self SET sort_order = 1 WHERE label = 'Dashboard' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 2 WHERE label = 'Masters' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 3 WHERE label = 'Reports' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 4 WHERE label = 'Inventory' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 5 WHERE label = 'Updations' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 6 WHERE label = 'Requests' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 7 WHERE label = 'Location' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 8 WHERE label = 'Utilities' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 9 WHERE label = 'Sales' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 10 WHERE label = 'Mail' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 11 WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 12 WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 13 WHERE label = 'AI' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 14 WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0);

USE initech_db;
-- safety copy of the menu as it was before (made once; a re-run keeps the first copy)
CREATE TABLE IF NOT EXISTS company_menu_self_bak149 AS SELECT * FROM company_menu_self;
-- 1) the top level groups
SET @r_masters := (SELECT id FROM company_menu_self WHERE label = 'Masters' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Reports', NULL, 'file-earmark-bar-graph', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_reports IS NULL;
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Utilities', NULL, 'tools', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_utilities IS NULL;
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Requests', NULL, 'check2-square', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_requests IS NULL;
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Updations', NULL, 'arrow-repeat', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_updations IS NULL;
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
-- 2) the groups inside (existing ones are found by name, missing ones are created)
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Type Create', NULL, 'collection', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_mtc IS NULL;
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Leave Master', NULL, 'calendar-check', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_leave IS NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'HR Master', NULL, 'people', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_hrm IS NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Entry', NULL, 'pencil-square', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_entry IS NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 5 WHERE id = @g_entry AND @g_entry IS NOT NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Copy Data', NULL, 'files', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_copy IS NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 6 WHERE id = @g_copy AND @g_copy IS NOT NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Feed Clients', NULL, 'person-plus', NULL, NULL, '_SELF', 7, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_feed IS NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 7 WHERE id = @g_feed AND @g_feed IS NOT NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Mapping', NULL, 'diagram-3', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_map IS NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 8 WHERE id = @g_map AND @g_map IS NOT NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Data Transfer', NULL, 'arrow-left-right', NULL, NULL, '_SELF', 9, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_xfer IS NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 9 WHERE id = @g_xfer AND @g_xfer IS NOT NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Sponsor Data', NULL, 'briefcase', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_spons IS NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_spons AND @g_spons IS NOT NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Universal Data', NULL, 'globe2', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_univ IS NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Expense', NULL, 'cash-stack', NULL, NULL, '_SELF', 12, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_exp IS NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 12 WHERE id = @g_exp AND @g_exp IS NOT NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'HR Module', NULL, 'person-badge', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_hrmod IS NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'Broadcast', NULL, 'megaphone', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_bcast IS NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'DCR Reports', NULL, 'journal-text', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rdcr IS NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Tour Reports', NULL, 'map', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rtour IS NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Expense Reports', NULL, 'cash-coin', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rexp IS NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Additional Reports', NULL, 'bar-chart-line', NULL, NULL, '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_radd IS NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 4 WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 3) every page goes to its group (only parent and order change - names, links, pages stay as they are)
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 1 WHERE label = 'Speciality' AND page = 'specialitymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 2 WHERE label = 'Degree' AND page = 'degreemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 3 WHERE label = 'Category' AND page = 'categorymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 4 WHERE label = 'Item Type' AND page = 'itemtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 5 WHERE label = 'Bank' AND page = 'bankmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 6 WHERE label = 'Division' AND page = 'division' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 7 WHERE label = 'Image Type' AND page = 'imagetypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 8 WHERE label = 'Meeting Type' AND page = 'meetingtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 9 WHERE label = 'Travel Type' AND page = 'traveltypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 10 WHERE label = 'Sponsorship Type' AND page = 'sponsorshiptypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 11 WHERE label = 'Document' AND page = 'documentmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 12 WHERE label = 'Salutation' AND page = 'salutationmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 13 WHERE label = 'Client Type' AND page = 'clienttype' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 1 WHERE label = 'Leave Master' AND page = 'hrleavemaster' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 2 WHERE label = 'Mark Attendance / Leave' AND page = 'markattendance' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrm, sort_order = 1 WHERE label = 'Loans & Advances' AND page = 'hrloans' AND @g_hrm IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_masters, sort_order = 4 WHERE label = 'Daily Expense' AND page = 'dailyexpense' AND @r_masters IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 1 WHERE label = 'Create Employee' AND page = 'createemployee' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 2 WHERE label = 'Create Designation' AND page = 'designationmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 3 WHERE label = 'Create District' AND page = 'hq' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 4 WHERE label = 'Create State' AND page = 'state' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 10 WHERE label = 'Area' AND page = 'area' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 11 WHERE label = 'Route' AND page = 'route' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 12 WHERE label = 'HQ Group' AND page = 'hqgroupmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 13 WHERE label = 'Visit Type' AND page = 'visittype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 14 WHERE label = 'Activity Type' AND page = 'activitytype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 15 WHERE label = 'Holiday Master' AND page = 'holidaymaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 16 WHERE label = 'Item' AND page = 'itemmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 17 WHERE label = 'Brand' AND page = 'brandmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 18 WHERE label = 'Products' AND page = 'products' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 19 WHERE label = 'Create Multiple Sample' AND page = 'samplemulticreate' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 20 WHERE label = 'Menu Master' AND page = 'menumaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 21 WHERE label = 'Menu Copy' AND page = 'menucopy' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 22 WHERE label = 'Permission Master' AND page = 'permissionmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 30 WHERE label = 'DCR Tabs' AND page = 'dcrworktype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 31 WHERE label = 'DCR Rules' AND page = 'dcrrules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 32 WHERE label = 'Attendance Rules' AND page = 'attendancerules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 33 WHERE label = 'Senior Client Access' AND page = 'seniorclient' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 10 WHERE label = 'Client Master' AND page = 'clientmaster' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 11 WHERE label = 'Client' AND page = 'client' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_map, sort_order = 20 WHERE label = 'Route-Area Map' AND page = 'routearea' AND @g_map IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 10 WHERE label = 'Data Transfer / Copy' AND page = 'datatransfer' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 11 WHERE label = 'Transfer History' AND page = 'transferhistory' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 20 WHERE label = 'Expense Setup' AND page = 'expensesetup' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 21 WHERE label = 'Fixed Expense' AND page = 'fixedexpense' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 22 WHERE label = 'Expense Master' AND page = 'expensemaster' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 23 WHERE label = 'Area Type Master' AND page = 'areatype' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 1 WHERE label = 'State' AND page = 'state' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 2 WHERE label = 'HQ' AND page = 'hq' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 3 WHERE label = 'Zone' AND page = 'zone' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 4 WHERE label = 'Country' AND page = 'country' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 1 WHERE label = 'Client Retag Approval' AND page = 'clientretag' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 2 WHERE label = 'Unlisted Client Approval' AND page = 'unlistedapproval' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 1 WHERE label = 'Password Reset' AND page = 'passwordreset' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 2 WHERE label = 'Team Hierarchy' AND page = 'teamhierarchy' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 3 WHERE label = 'DCR Permissions' AND page = 'dcrpermission' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 1 WHERE label = 'HR Setup' AND page = 'hrsetup' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 2 WHERE label = 'HR Settings' AND page = 'hrsettings' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 3 WHERE label = 'HR Roles & Access' AND page = 'hrroles' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 4 WHERE label = 'HR Audit Log' AND page = 'hraudit' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 5 WHERE label = 'Salary Head Master' AND page = 'salaryhead' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 6 WHERE label = 'Employee Salary' AND page = 'empsalary' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 7 WHERE label = 'Payroll' AND page = 'payroll' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 8 WHERE label = 'Salary Hold' AND page = 'salaryhold' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 9 WHERE label = 'Salary Slip Design' AND page = 'slipdesign' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 10 WHERE label = 'Bonus & Pay Adjustments' AND page = 'hradjust' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 11 WHERE label = 'My Leave' AND page = 'myleave' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 12 WHERE label = 'My Salary Slip' AND page = 'mypayslip' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 13 WHERE label = 'My Loans & Advances' AND page = 'myloans' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_bcast, sort_order = 1 WHERE label = 'Marquee Message' AND page = 'marqueemessage' AND @g_bcast IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 1 WHERE label = 'DCR Report' AND page = 'dcrreport' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 2 WHERE label = 'DCR' AND page = 'dcrsubmit' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rtour, sort_order = 1 WHERE label = 'Tour Plan' AND page = 'tourplan' AND @g_rtour IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 1 WHERE label = 'Expense Statement' AND page = 'expensestatement' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 2 WHERE label = 'Expense Dashboard' AND page = 'expensedashboard' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 1 WHERE label = 'Attendance Report' AND page = 'attendancereport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 2 WHERE label = 'Calendar Report' AND page = 'calendarreport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 3 WHERE label = 'Menu Audit Report' AND page = 'menuauditreport' AND @g_radd IS NOT NULL;
-- 4) groups that are empty now are switched off (nothing is deleted); the new groups are on only while they hold a page
SET @x0 := (SELECT id FROM company_menu_self WHERE label = 'Geography' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x0 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x0 AND @x0 IS NOT NULL AND @n = 0;
SET @x1 := (SELECT id FROM company_menu_self WHERE label = 'Parties' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x1 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x1 AND @x1 IS NOT NULL AND @n = 0;
SET @x2 := (SELECT id FROM company_menu_self WHERE label = 'Catalog' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x2 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x2 AND @x2 IS NOT NULL AND @n = 0;
SET @x3 := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x3 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x3 AND @x3 IS NOT NULL AND @n = 0;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_mtc AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_leave AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrm AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_univ AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrmod AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_bcast AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rdcr AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rtour AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rexp AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_radd AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 5) order of the top level (Home, Master, View, Inventory, Updations, Requests, Location, Utilities, Sales, Mail, then our own)
UPDATE company_menu_self SET sort_order = 1 WHERE label = 'Dashboard' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 2 WHERE label = 'Masters' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 3 WHERE label = 'Reports' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 4 WHERE label = 'Inventory' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 5 WHERE label = 'Updations' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 6 WHERE label = 'Requests' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 7 WHERE label = 'Location' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 8 WHERE label = 'Utilities' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 9 WHERE label = 'Sales' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 10 WHERE label = 'Mail' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 11 WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 12 WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 13 WHERE label = 'AI' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 14 WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0);

USE sfa_demo;
-- safety copy of the menu as it was before (made once; a re-run keeps the first copy)
CREATE TABLE IF NOT EXISTS company_menu_self_bak149 AS SELECT * FROM company_menu_self;
-- 1) the top level groups
SET @r_masters := (SELECT id FROM company_menu_self WHERE label = 'Masters' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Reports', NULL, 'file-earmark-bar-graph', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_reports IS NULL;
SET @r_reports := (SELECT id FROM company_menu_self WHERE label = 'Reports' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Utilities', NULL, 'tools', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_utilities IS NULL;
SET @r_utilities := (SELECT id FROM company_menu_self WHERE label = 'Utilities' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Requests', NULL, 'check2-square', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_requests IS NULL;
SET @r_requests := (SELECT id FROM company_menu_self WHERE label = 'Requests' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, NULL, p.emp_id, 'WEB', 'Updations', NULL, 'arrow-repeat', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_updations IS NULL;
SET @r_updations := (SELECT id FROM company_menu_self WHERE label = 'Updations' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
-- 2) the groups inside (existing ones are found by name, missing ones are created)
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Type Create', NULL, 'collection', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_mtc IS NULL;
SET @g_mtc := (SELECT id FROM company_menu_self WHERE label = 'Master Type Create' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Leave Master', NULL, 'calendar-check', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_leave IS NULL;
SET @g_leave := (SELECT id FROM company_menu_self WHERE label = 'Leave Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'HR Master', NULL, 'people', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_hrm IS NULL;
SET @g_hrm := (SELECT id FROM company_menu_self WHERE label = 'HR Master' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Master Entry', NULL, 'pencil-square', NULL, NULL, '_SELF', 5, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_entry IS NULL;
SET @g_entry := (SELECT id FROM company_menu_self WHERE label = 'Master Entry' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 5 WHERE id = @g_entry AND @g_entry IS NOT NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Copy Data', NULL, 'files', NULL, NULL, '_SELF', 6, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_copy IS NULL;
SET @g_copy := (SELECT id FROM company_menu_self WHERE label = 'Copy Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 6 WHERE id = @g_copy AND @g_copy IS NOT NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Feed Clients', NULL, 'person-plus', NULL, NULL, '_SELF', 7, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_feed IS NULL;
SET @g_feed := (SELECT id FROM company_menu_self WHERE label = 'Feed Clients' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 7 WHERE id = @g_feed AND @g_feed IS NOT NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Mapping', NULL, 'diagram-3', NULL, NULL, '_SELF', 8, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_map IS NULL;
SET @g_map := (SELECT id FROM company_menu_self WHERE label = 'Mapping' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 8 WHERE id = @g_map AND @g_map IS NOT NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Data Transfer', NULL, 'arrow-left-right', NULL, NULL, '_SELF', 9, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_xfer IS NULL;
SET @g_xfer := (SELECT id FROM company_menu_self WHERE label = 'Data Transfer' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 9 WHERE id = @g_xfer AND @g_xfer IS NOT NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Sponsor Data', NULL, 'briefcase', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_spons IS NULL;
SET @g_spons := (SELECT id FROM company_menu_self WHERE label = 'Sponsor Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_spons AND @g_spons IS NOT NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Universal Data', NULL, 'globe2', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_univ IS NULL;
SET @g_univ := (SELECT id FROM company_menu_self WHERE label = 'Universal Data' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_masters, p.emp_id, 'WEB', 'Expense', NULL, 'cash-stack', NULL, NULL, '_SELF', 12, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_masters) p WHERE @r_masters IS NOT NULL AND @g_exp IS NULL;
SET @g_exp := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 12 WHERE id = @g_exp AND @g_exp IS NOT NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'HR Module', NULL, 'person-badge', NULL, NULL, '_SELF', 10, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_hrmod IS NULL;
SET @g_hrmod := (SELECT id FROM company_menu_self WHERE label = 'HR Module' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 10 WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_utilities, p.emp_id, 'WEB', 'Broadcast', NULL, 'megaphone', NULL, NULL, '_SELF', 11, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_utilities) p WHERE @r_utilities IS NOT NULL AND @g_bcast IS NULL;
SET @g_bcast := (SELECT id FROM company_menu_self WHERE label = 'Broadcast' AND page IS NULL AND parent_id = @r_utilities ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 11 WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'DCR Reports', NULL, 'journal-text', NULL, NULL, '_SELF', 1, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rdcr IS NULL;
SET @g_rdcr := (SELECT id FROM company_menu_self WHERE label = 'DCR Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 1 WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Tour Reports', NULL, 'map', NULL, NULL, '_SELF', 2, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rtour IS NULL;
SET @g_rtour := (SELECT id FROM company_menu_self WHERE label = 'Tour Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 2 WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Expense Reports', NULL, 'cash-coin', NULL, NULL, '_SELF', 3, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_rexp IS NULL;
SET @g_rexp := (SELECT id FROM company_menu_self WHERE label = 'Expense Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 3 WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, @r_reports, p.emp_id, 'WEB', 'Additional Reports', NULL, 'bar-chart-line', NULL, NULL, '_SELF', 4, 1, 1
FROM (SELECT emp_id FROM company_menu_self WHERE id = @r_reports) p WHERE @r_reports IS NOT NULL AND @g_radd IS NULL;
SET @g_radd := (SELECT id FROM company_menu_self WHERE label = 'Additional Reports' AND page IS NULL AND parent_id = @r_reports ORDER BY id LIMIT 1);
UPDATE company_menu_self SET sort_order = 4 WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 3) every page goes to its group (only parent and order change - names, links, pages stay as they are)
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 1 WHERE label = 'Speciality' AND page = 'specialitymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 2 WHERE label = 'Degree' AND page = 'degreemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 3 WHERE label = 'Category' AND page = 'categorymaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 4 WHERE label = 'Item Type' AND page = 'itemtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 5 WHERE label = 'Bank' AND page = 'bankmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 6 WHERE label = 'Division' AND page = 'division' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 7 WHERE label = 'Image Type' AND page = 'imagetypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 8 WHERE label = 'Meeting Type' AND page = 'meetingtypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 9 WHERE label = 'Travel Type' AND page = 'traveltypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 10 WHERE label = 'Sponsorship Type' AND page = 'sponsorshiptypemaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 11 WHERE label = 'Document' AND page = 'documentmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 12 WHERE label = 'Salutation' AND page = 'salutationmaster' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_mtc, sort_order = 13 WHERE label = 'Client Type' AND page = 'clienttype' AND @g_mtc IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 1 WHERE label = 'Leave Master' AND page = 'hrleavemaster' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_leave, sort_order = 2 WHERE label = 'Mark Attendance / Leave' AND page = 'markattendance' AND @g_leave IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrm, sort_order = 1 WHERE label = 'Loans & Advances' AND page = 'hrloans' AND @g_hrm IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_masters, sort_order = 4 WHERE label = 'Daily Expense' AND page = 'dailyexpense' AND @r_masters IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 1 WHERE label = 'Create Employee' AND page = 'createemployee' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 2 WHERE label = 'Create Designation' AND page = 'designationmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 3 WHERE label = 'Create District' AND page = 'hq' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 4 WHERE label = 'Create State' AND page = 'state' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 10 WHERE label = 'Area' AND page = 'area' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 11 WHERE label = 'Route' AND page = 'route' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 12 WHERE label = 'HQ Group' AND page = 'hqgroupmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 13 WHERE label = 'Visit Type' AND page = 'visittype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 14 WHERE label = 'Activity Type' AND page = 'activitytype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 15 WHERE label = 'Holiday Master' AND page = 'holidaymaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 16 WHERE label = 'Item' AND page = 'itemmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 17 WHERE label = 'Brand' AND page = 'brandmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 18 WHERE label = 'Products' AND page = 'products' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 19 WHERE label = 'Create Multiple Sample' AND page = 'samplemulticreate' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 20 WHERE label = 'Menu Master' AND page = 'menumaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 21 WHERE label = 'Menu Copy' AND page = 'menucopy' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 22 WHERE label = 'Permission Master' AND page = 'permissionmaster' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 30 WHERE label = 'DCR Tabs' AND page = 'dcrworktype' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 31 WHERE label = 'DCR Rules' AND page = 'dcrrules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 32 WHERE label = 'Attendance Rules' AND page = 'attendancerules' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_entry, sort_order = 33 WHERE label = 'Senior Client Access' AND page = 'seniorclient' AND @g_entry IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 10 WHERE label = 'Client Master' AND page = 'clientmaster' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_feed, sort_order = 11 WHERE label = 'Client' AND page = 'client' AND @g_feed IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_map, sort_order = 20 WHERE label = 'Route-Area Map' AND page = 'routearea' AND @g_map IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 10 WHERE label = 'Data Transfer / Copy' AND page = 'datatransfer' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_xfer, sort_order = 11 WHERE label = 'Transfer History' AND page = 'transferhistory' AND @g_xfer IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 20 WHERE label = 'Expense Setup' AND page = 'expensesetup' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 21 WHERE label = 'Fixed Expense' AND page = 'fixedexpense' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 22 WHERE label = 'Expense Master' AND page = 'expensemaster' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_exp, sort_order = 23 WHERE label = 'Area Type Master' AND page = 'areatype' AND @g_exp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 1 WHERE label = 'State' AND page = 'state' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 2 WHERE label = 'HQ' AND page = 'hq' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 3 WHERE label = 'Zone' AND page = 'zone' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_univ, sort_order = 4 WHERE label = 'Country' AND page = 'country' AND @g_univ IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 1 WHERE label = 'Client Retag Approval' AND page = 'clientretag' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_requests, sort_order = 2 WHERE label = 'Unlisted Client Approval' AND page = 'unlistedapproval' AND @r_requests IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 1 WHERE label = 'Password Reset' AND page = 'passwordreset' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 2 WHERE label = 'Team Hierarchy' AND page = 'teamhierarchy' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @r_updations, sort_order = 3 WHERE label = 'DCR Permissions' AND page = 'dcrpermission' AND @r_updations IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 1 WHERE label = 'HR Setup' AND page = 'hrsetup' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 2 WHERE label = 'HR Settings' AND page = 'hrsettings' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 3 WHERE label = 'HR Roles & Access' AND page = 'hrroles' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 4 WHERE label = 'HR Audit Log' AND page = 'hraudit' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 5 WHERE label = 'Salary Head Master' AND page = 'salaryhead' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 6 WHERE label = 'Employee Salary' AND page = 'empsalary' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 7 WHERE label = 'Payroll' AND page = 'payroll' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 8 WHERE label = 'Salary Hold' AND page = 'salaryhold' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 9 WHERE label = 'Salary Slip Design' AND page = 'slipdesign' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 10 WHERE label = 'Bonus & Pay Adjustments' AND page = 'hradjust' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 11 WHERE label = 'My Leave' AND page = 'myleave' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 12 WHERE label = 'My Salary Slip' AND page = 'mypayslip' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_hrmod, sort_order = 13 WHERE label = 'My Loans & Advances' AND page = 'myloans' AND @g_hrmod IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_bcast, sort_order = 1 WHERE label = 'Marquee Message' AND page = 'marqueemessage' AND @g_bcast IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 1 WHERE label = 'DCR Report' AND page = 'dcrreport' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rdcr, sort_order = 2 WHERE label = 'DCR' AND page = 'dcrsubmit' AND @g_rdcr IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rtour, sort_order = 1 WHERE label = 'Tour Plan' AND page = 'tourplan' AND @g_rtour IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 1 WHERE label = 'Expense Statement' AND page = 'expensestatement' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_rexp, sort_order = 2 WHERE label = 'Expense Dashboard' AND page = 'expensedashboard' AND @g_rexp IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 1 WHERE label = 'Attendance Report' AND page = 'attendancereport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 2 WHERE label = 'Calendar Report' AND page = 'calendarreport' AND @g_radd IS NOT NULL;
UPDATE company_menu_self SET parent_id = @g_radd, sort_order = 3 WHERE label = 'Menu Audit Report' AND page = 'menuauditreport' AND @g_radd IS NOT NULL;
-- 4) groups that are empty now are switched off (nothing is deleted); the new groups are on only while they hold a page
SET @x0 := (SELECT id FROM company_menu_self WHERE label = 'Geography' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x0 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x0 AND @x0 IS NOT NULL AND @n = 0;
SET @x1 := (SELECT id FROM company_menu_self WHERE label = 'Parties' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x1 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x1 AND @x1 IS NOT NULL AND @n = 0;
SET @x2 := (SELECT id FROM company_menu_self WHERE label = 'Catalog' AND page IS NULL AND parent_id = @r_masters ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x2 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x2 AND @x2 IS NOT NULL AND @n = 0;
SET @x3 := (SELECT id FROM company_menu_self WHERE label = 'Expense' AND page IS NULL AND (parent_id IS NULL OR parent_id = 0) ORDER BY id LIMIT 1);
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @x3 AND is_active = 1);
UPDATE company_menu_self SET is_active = 0 WHERE id = @x3 AND @x3 IS NOT NULL AND @n = 0;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_mtc AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_mtc AND @g_mtc IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_leave AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_leave AND @g_leave IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrm AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrm AND @g_hrm IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_univ AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_univ AND @g_univ IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_hrmod AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_hrmod AND @g_hrmod IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_bcast AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_bcast AND @g_bcast IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rdcr AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rdcr AND @g_rdcr IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rtour AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rtour AND @g_rtour IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_rexp AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_rexp AND @g_rexp IS NOT NULL;
SET @n := (SELECT COUNT(*) FROM company_menu_self WHERE parent_id = @g_radd AND is_active = 1);
UPDATE company_menu_self SET is_active = IF(@n > 0, 1, 0) WHERE id = @g_radd AND @g_radd IS NOT NULL;
-- 5) order of the top level (Home, Master, View, Inventory, Updations, Requests, Location, Utilities, Sales, Mail, then our own)
UPDATE company_menu_self SET sort_order = 1 WHERE label = 'Dashboard' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 2 WHERE label = 'Masters' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 3 WHERE label = 'Reports' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 4 WHERE label = 'Inventory' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 5 WHERE label = 'Updations' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 6 WHERE label = 'Requests' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 7 WHERE label = 'Location' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 8 WHERE label = 'Utilities' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 9 WHERE label = 'Sales' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 10 WHERE label = 'Mail' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 11 WHERE label = 'Learning' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 12 WHERE label = 'E-Detailing' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 13 WHERE label = 'AI' AND (parent_id IS NULL OR parent_id = 0);
UPDATE company_menu_self SET sort_order = 14 WHERE label = 'Administration' AND (parent_id IS NULL OR parent_id = 0);

-- ---------------------------------------------------------------------------------------------------
-- GO BACK (per database, only if wanted; run by hand):
--   UPDATE company_menu_self m JOIN company_menu_self_bak149 b ON b.id = m.id SET m.parent_id = b.parent_id, m.sort_order = b.sort_order, m.is_active = b.is_active, m.is_visible = b.is_visible;
--   DELETE FROM company_menu_self WHERE id NOT IN (SELECT id FROM company_menu_self_bak149);   -- removes the groups made by this file
-- ---------------------------------------------------------------------------------------------------
