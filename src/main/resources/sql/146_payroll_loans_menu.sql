-- 146: menu for Loans & Advances, Bonus & Pay Adjustments (admin) and My Loans & Advances (employee). Run after 145. Safe to re-run.

USE acme_db;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Loans & Advances', 'Loans and salary advances of employees, EMI deducted from salary', 'cash-coin', 'hrloans', 'hr/loans.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hrloans');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Bonus & Pay Adjustments', 'Bonus, incentive, arrear and other additions / deductions of the salary', 'gift', 'hradjust', 'hr/adjustments.html', '_SELF', 58, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hradjust');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'My Loans & Advances', 'My loans, salary advance requests and EMI schedule', 'cash-coin', 'myloans', 'hr/my-loans.html', '_SELF', 11, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'mypayslip' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'myloans');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('hrloans','hradjust','myloans');

USE globex_db;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Loans & Advances', 'Loans and salary advances of employees, EMI deducted from salary', 'cash-coin', 'hrloans', 'hr/loans.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hrloans');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Bonus & Pay Adjustments', 'Bonus, incentive, arrear and other additions / deductions of the salary', 'gift', 'hradjust', 'hr/adjustments.html', '_SELF', 58, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hradjust');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'My Loans & Advances', 'My loans, salary advance requests and EMI schedule', 'cash-coin', 'myloans', 'hr/my-loans.html', '_SELF', 11, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'mypayslip' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'myloans');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('hrloans','hradjust','myloans');

USE initech_db;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Loans & Advances', 'Loans and salary advances of employees, EMI deducted from salary', 'cash-coin', 'hrloans', 'hr/loans.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hrloans');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Bonus & Pay Adjustments', 'Bonus, incentive, arrear and other additions / deductions of the salary', 'gift', 'hradjust', 'hr/adjustments.html', '_SELF', 58, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hradjust');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'My Loans & Advances', 'My loans, salary advance requests and EMI schedule', 'cash-coin', 'myloans', 'hr/my-loans.html', '_SELF', 11, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'mypayslip' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'myloans');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('hrloans','hradjust','myloans');

USE sfa_demo;
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Loans & Advances', 'Loans and salary advances of employees, EMI deducted from salary', 'cash-coin', 'hrloans', 'hr/loans.html', '_SELF', 57, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hrloans');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'Bonus & Pay Adjustments', 'Bonus, incentive, arrear and other additions / deductions of the salary', 'gift', 'hradjust', 'hr/adjustments.html', '_SELF', 58, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'salaryhold' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'hradjust');
INSERT INTO company_menu_self (id, parent_id, emp_id, menu_type, label, title, icon, page, href, target, sort_order, is_visible, is_active)
SELECT (SELECT COALESCE(MAX(id),0) FROM company_menu_self) + 1, s.parent_id, s.emp_id, 'WEB', 'My Loans & Advances', 'My loans, salary advance requests and EMI schedule', 'cash-coin', 'myloans', 'hr/my-loans.html', '_SELF', 11, 1, 1
FROM (SELECT parent_id, emp_id FROM company_menu_self WHERE page = 'mypayslip' LIMIT 1) s WHERE NOT EXISTS (SELECT 1 FROM company_menu_self x WHERE x.page = 'myloans');
UPDATE company_menu_self SET is_visible = 1, is_active = 1 WHERE page IN ('hrloans','hradjust','myloans');
