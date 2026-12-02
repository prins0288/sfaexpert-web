-- 145: advanced payroll - loans and salary advances (EMI schedule, ledger), bonus / other adjustments, expense paid with the salary, permissions and settings. Run after 101 / the payroll migrations. Safe to re-run.

USE acme_db;
CREATE TABLE IF NOT EXISTS hr_loan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, loan_type VARCHAR(8) NOT NULL DEFAULT 'LOAN' COMMENT 'LOAN / ADVANCE (salary advance)',
  principal DECIMAL(12,2) NOT NULL, interest_rate DECIMAL(6,2) NOT NULL DEFAULT 0 COMMENT '% per year', interest_method VARCHAR(8) NOT NULL DEFAULT 'NONE' COMMENT 'NONE / FLAT / REDUCING',
  tenure_months INT NOT NULL, emi DECIMAL(12,2) NOT NULL DEFAULT 0, total_interest DECIMAL(12,2) NOT NULL DEFAULT 0, total_payable DECIMAL(12,2) NOT NULL DEFAULT 0,
  first_deduct_ym INT NOT NULL COMMENT 'YYYYMM of the first EMI deducted from the salary', purpose VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'REQUESTED' COMMENT 'REQUESTED / APPROVED / REJECTED / CANCELLED / CLOSED',
  requested_by VARCHAR(40) NULL, requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  disbursed_at DATE NULL COMMENT 'EMIs are deducted only after the money is given', disburse_mode VARCHAR(20) NULL, disburse_ref VARCHAR(100) NULL, closed_at DATETIME NULL, remarks VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_hr_loan_emp (emp_id, status), KEY ix_hr_loan_status (status)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='loans and salary advances of employees; the EMI is deducted from the salary';
CREATE TABLE IF NOT EXISTS hr_loan_installment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, seq INT NOT NULL, due_ym INT NOT NULL, opening DECIMAL(12,2) NOT NULL DEFAULT 0, principal_part DECIMAL(12,2) NOT NULL DEFAULT 0, interest_part DECIMAL(12,2) NOT NULL DEFAULT 0, emi DECIMAL(12,2) NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'SCHEDULED' COMMENT 'SCHEDULED / SKIPPED / PAID (paid in cash / foreclosed)', payslip_id BIGINT UNSIGNED NULL COMMENT 'set while the EMI sits in a salary slip; cleared when the slip is deleted', note VARCHAR(200) NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_loan_inst (loan_id, seq), KEY ix_hr_loan_due (due_ym, status), KEY ix_hr_loan_slip (payslip_id),
  CONSTRAINT fk_hr_li_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE, CONSTRAINT fk_hr_li_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS hr_loan_txn (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, txn_date DATE NOT NULL, txn_type VARCHAR(12) NOT NULL COMMENT 'DISBURSE / EMI / PART_PAYMENT / FORECLOSE / SKIP / CANCEL / CLOSE', amount DECIMAL(12,2) NOT NULL DEFAULT 0, note VARCHAR(250) NULL, by_emp VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_hr_lt_loan (loan_id), CONSTRAINT fk_hr_lt_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='every movement of a loan: the ledger';
CREATE TABLE IF NOT EXISTS hr_adjustment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, ym INT NOT NULL COMMENT 'YYYYMM of the salary it goes into', kind VARCHAR(14) NOT NULL COMMENT 'BONUS / INCENTIVE / ARREAR / OTHER_EARNING / DEDUCTION', head_name VARCHAR(80) NOT NULL, amount DECIMAL(12,2) NOT NULL, reason VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / APPROVED / REJECTED / CANCELLED', created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  payslip_id BIGINT UNSIGNED NULL COMMENT 'set while it sits in a salary slip', batch_ref VARCHAR(40) NULL,
  PRIMARY KEY (id), KEY ix_hr_adj_emp (emp_id, ym), KEY ix_hr_adj_status (status, ym), KEY ix_hr_adj_slip (payslip_id),
  CONSTRAINT fk_hr_adj_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='bonus, incentive, arrear and other one-time additions / deductions of a month (admin approved)';
CREATE TABLE IF NOT EXISTS hr_payslip_expense (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, payslip_id BIGINT UNSIGNED NOT NULL, statement_id BIGINT UNSIGNED NOT NULL, amount DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_pe_stmt (statement_id), KEY ix_hr_pe_slip (payslip_id), CONSTRAINT fk_hr_pe_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='admin-approved expense statements paid together with the salary (a statement is paid once)';
INSERT IGNORE INTO hr_permission_def (code, name, module, sort_order) VALUES ('LOAN_MANAGE', 'Loans, advances, bonus and other pay adjustments - create and manage', 'PAYROLL', 60), ('LOAN_APPROVE', 'Approve loans, advances, bonus and other pay adjustments', 'PAYROLL', 61);
INSERT IGNORE INTO hr_role_permission (role_id, permission_code) SELECT r.id, p.c FROM hr_role r JOIN (SELECT 'LOAN_MANAGE' c UNION SELECT 'LOAN_APPROVE') p WHERE r.code IN ('HR_ADMIN', 'PAYROLL_APPROVER') AND NOT (r.code = 'PAYROLL_APPROVER' AND p.c = 'LOAN_MANAGE');
INSERT IGNORE INTO hr_setting_def (setting_key, grp, label, help_text, value_type, unit, min_value, max_value, enum_values, sort_order) VALUES
 ('EXPENSE_IN_SALARY', 'Payroll', 'Pay approved expense with the salary', 'ON: the expense statements approved by the admin and not paid yet are added to the salary slip as Expense Reimbursement (once). OFF: expense is not touched by payroll', 'BOOL', NULL, NULL, NULL, NULL, 70),
 ('EXPENSE_SALARY_FROM_YM', 'Payroll', 'Expense in salary - from month', 'Only expense statements of this month (YYYYMM, e.g. 202604) or later are added to the salary; older ones are never picked up. Blank = last month and later', 'INT', 'YYYYMM', '200001', '999912', NULL, 71),
 ('LOAN_MAX_DEDUCT_PCT', 'Payroll', 'Loan EMI - maximum share of the net salary', 'EMIs are deducted only while they stay within this percent of the net salary; the rest waits for the next month. 0 = no limit (the net salary never goes below zero)', 'DECIMAL', '%', '0', '100', NULL, 72);

USE globex_db;
CREATE TABLE IF NOT EXISTS hr_loan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, loan_type VARCHAR(8) NOT NULL DEFAULT 'LOAN' COMMENT 'LOAN / ADVANCE (salary advance)',
  principal DECIMAL(12,2) NOT NULL, interest_rate DECIMAL(6,2) NOT NULL DEFAULT 0 COMMENT '% per year', interest_method VARCHAR(8) NOT NULL DEFAULT 'NONE' COMMENT 'NONE / FLAT / REDUCING',
  tenure_months INT NOT NULL, emi DECIMAL(12,2) NOT NULL DEFAULT 0, total_interest DECIMAL(12,2) NOT NULL DEFAULT 0, total_payable DECIMAL(12,2) NOT NULL DEFAULT 0,
  first_deduct_ym INT NOT NULL COMMENT 'YYYYMM of the first EMI deducted from the salary', purpose VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'REQUESTED' COMMENT 'REQUESTED / APPROVED / REJECTED / CANCELLED / CLOSED',
  requested_by VARCHAR(40) NULL, requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  disbursed_at DATE NULL COMMENT 'EMIs are deducted only after the money is given', disburse_mode VARCHAR(20) NULL, disburse_ref VARCHAR(100) NULL, closed_at DATETIME NULL, remarks VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_hr_loan_emp (emp_id, status), KEY ix_hr_loan_status (status)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='loans and salary advances of employees; the EMI is deducted from the salary';
CREATE TABLE IF NOT EXISTS hr_loan_installment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, seq INT NOT NULL, due_ym INT NOT NULL, opening DECIMAL(12,2) NOT NULL DEFAULT 0, principal_part DECIMAL(12,2) NOT NULL DEFAULT 0, interest_part DECIMAL(12,2) NOT NULL DEFAULT 0, emi DECIMAL(12,2) NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'SCHEDULED' COMMENT 'SCHEDULED / SKIPPED / PAID (paid in cash / foreclosed)', payslip_id BIGINT UNSIGNED NULL COMMENT 'set while the EMI sits in a salary slip; cleared when the slip is deleted', note VARCHAR(200) NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_loan_inst (loan_id, seq), KEY ix_hr_loan_due (due_ym, status), KEY ix_hr_loan_slip (payslip_id),
  CONSTRAINT fk_hr_li_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE, CONSTRAINT fk_hr_li_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS hr_loan_txn (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, txn_date DATE NOT NULL, txn_type VARCHAR(12) NOT NULL COMMENT 'DISBURSE / EMI / PART_PAYMENT / FORECLOSE / SKIP / CANCEL / CLOSE', amount DECIMAL(12,2) NOT NULL DEFAULT 0, note VARCHAR(250) NULL, by_emp VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_hr_lt_loan (loan_id), CONSTRAINT fk_hr_lt_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='every movement of a loan: the ledger';
CREATE TABLE IF NOT EXISTS hr_adjustment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, ym INT NOT NULL COMMENT 'YYYYMM of the salary it goes into', kind VARCHAR(14) NOT NULL COMMENT 'BONUS / INCENTIVE / ARREAR / OTHER_EARNING / DEDUCTION', head_name VARCHAR(80) NOT NULL, amount DECIMAL(12,2) NOT NULL, reason VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / APPROVED / REJECTED / CANCELLED', created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  payslip_id BIGINT UNSIGNED NULL COMMENT 'set while it sits in a salary slip', batch_ref VARCHAR(40) NULL,
  PRIMARY KEY (id), KEY ix_hr_adj_emp (emp_id, ym), KEY ix_hr_adj_status (status, ym), KEY ix_hr_adj_slip (payslip_id),
  CONSTRAINT fk_hr_adj_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='bonus, incentive, arrear and other one-time additions / deductions of a month (admin approved)';
CREATE TABLE IF NOT EXISTS hr_payslip_expense (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, payslip_id BIGINT UNSIGNED NOT NULL, statement_id BIGINT UNSIGNED NOT NULL, amount DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_pe_stmt (statement_id), KEY ix_hr_pe_slip (payslip_id), CONSTRAINT fk_hr_pe_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='admin-approved expense statements paid together with the salary (a statement is paid once)';
INSERT IGNORE INTO hr_permission_def (code, name, module, sort_order) VALUES ('LOAN_MANAGE', 'Loans, advances, bonus and other pay adjustments - create and manage', 'PAYROLL', 60), ('LOAN_APPROVE', 'Approve loans, advances, bonus and other pay adjustments', 'PAYROLL', 61);
INSERT IGNORE INTO hr_role_permission (role_id, permission_code) SELECT r.id, p.c FROM hr_role r JOIN (SELECT 'LOAN_MANAGE' c UNION SELECT 'LOAN_APPROVE') p WHERE r.code IN ('HR_ADMIN', 'PAYROLL_APPROVER') AND NOT (r.code = 'PAYROLL_APPROVER' AND p.c = 'LOAN_MANAGE');
INSERT IGNORE INTO hr_setting_def (setting_key, grp, label, help_text, value_type, unit, min_value, max_value, enum_values, sort_order) VALUES
 ('EXPENSE_IN_SALARY', 'Payroll', 'Pay approved expense with the salary', 'ON: the expense statements approved by the admin and not paid yet are added to the salary slip as Expense Reimbursement (once). OFF: expense is not touched by payroll', 'BOOL', NULL, NULL, NULL, NULL, 70),
 ('EXPENSE_SALARY_FROM_YM', 'Payroll', 'Expense in salary - from month', 'Only expense statements of this month (YYYYMM, e.g. 202604) or later are added to the salary; older ones are never picked up. Blank = last month and later', 'INT', 'YYYYMM', '200001', '999912', NULL, 71),
 ('LOAN_MAX_DEDUCT_PCT', 'Payroll', 'Loan EMI - maximum share of the net salary', 'EMIs are deducted only while they stay within this percent of the net salary; the rest waits for the next month. 0 = no limit (the net salary never goes below zero)', 'DECIMAL', '%', '0', '100', NULL, 72);

USE initech_db;
CREATE TABLE IF NOT EXISTS hr_loan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, loan_type VARCHAR(8) NOT NULL DEFAULT 'LOAN' COMMENT 'LOAN / ADVANCE (salary advance)',
  principal DECIMAL(12,2) NOT NULL, interest_rate DECIMAL(6,2) NOT NULL DEFAULT 0 COMMENT '% per year', interest_method VARCHAR(8) NOT NULL DEFAULT 'NONE' COMMENT 'NONE / FLAT / REDUCING',
  tenure_months INT NOT NULL, emi DECIMAL(12,2) NOT NULL DEFAULT 0, total_interest DECIMAL(12,2) NOT NULL DEFAULT 0, total_payable DECIMAL(12,2) NOT NULL DEFAULT 0,
  first_deduct_ym INT NOT NULL COMMENT 'YYYYMM of the first EMI deducted from the salary', purpose VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'REQUESTED' COMMENT 'REQUESTED / APPROVED / REJECTED / CANCELLED / CLOSED',
  requested_by VARCHAR(40) NULL, requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  disbursed_at DATE NULL COMMENT 'EMIs are deducted only after the money is given', disburse_mode VARCHAR(20) NULL, disburse_ref VARCHAR(100) NULL, closed_at DATETIME NULL, remarks VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_hr_loan_emp (emp_id, status), KEY ix_hr_loan_status (status)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='loans and salary advances of employees; the EMI is deducted from the salary';
CREATE TABLE IF NOT EXISTS hr_loan_installment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, seq INT NOT NULL, due_ym INT NOT NULL, opening DECIMAL(12,2) NOT NULL DEFAULT 0, principal_part DECIMAL(12,2) NOT NULL DEFAULT 0, interest_part DECIMAL(12,2) NOT NULL DEFAULT 0, emi DECIMAL(12,2) NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'SCHEDULED' COMMENT 'SCHEDULED / SKIPPED / PAID (paid in cash / foreclosed)', payslip_id BIGINT UNSIGNED NULL COMMENT 'set while the EMI sits in a salary slip; cleared when the slip is deleted', note VARCHAR(200) NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_loan_inst (loan_id, seq), KEY ix_hr_loan_due (due_ym, status), KEY ix_hr_loan_slip (payslip_id),
  CONSTRAINT fk_hr_li_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE, CONSTRAINT fk_hr_li_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS hr_loan_txn (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, txn_date DATE NOT NULL, txn_type VARCHAR(12) NOT NULL COMMENT 'DISBURSE / EMI / PART_PAYMENT / FORECLOSE / SKIP / CANCEL / CLOSE', amount DECIMAL(12,2) NOT NULL DEFAULT 0, note VARCHAR(250) NULL, by_emp VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_hr_lt_loan (loan_id), CONSTRAINT fk_hr_lt_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='every movement of a loan: the ledger';
CREATE TABLE IF NOT EXISTS hr_adjustment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, ym INT NOT NULL COMMENT 'YYYYMM of the salary it goes into', kind VARCHAR(14) NOT NULL COMMENT 'BONUS / INCENTIVE / ARREAR / OTHER_EARNING / DEDUCTION', head_name VARCHAR(80) NOT NULL, amount DECIMAL(12,2) NOT NULL, reason VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / APPROVED / REJECTED / CANCELLED', created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  payslip_id BIGINT UNSIGNED NULL COMMENT 'set while it sits in a salary slip', batch_ref VARCHAR(40) NULL,
  PRIMARY KEY (id), KEY ix_hr_adj_emp (emp_id, ym), KEY ix_hr_adj_status (status, ym), KEY ix_hr_adj_slip (payslip_id),
  CONSTRAINT fk_hr_adj_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='bonus, incentive, arrear and other one-time additions / deductions of a month (admin approved)';
CREATE TABLE IF NOT EXISTS hr_payslip_expense (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, payslip_id BIGINT UNSIGNED NOT NULL, statement_id BIGINT UNSIGNED NOT NULL, amount DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_pe_stmt (statement_id), KEY ix_hr_pe_slip (payslip_id), CONSTRAINT fk_hr_pe_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='admin-approved expense statements paid together with the salary (a statement is paid once)';
INSERT IGNORE INTO hr_permission_def (code, name, module, sort_order) VALUES ('LOAN_MANAGE', 'Loans, advances, bonus and other pay adjustments - create and manage', 'PAYROLL', 60), ('LOAN_APPROVE', 'Approve loans, advances, bonus and other pay adjustments', 'PAYROLL', 61);
INSERT IGNORE INTO hr_role_permission (role_id, permission_code) SELECT r.id, p.c FROM hr_role r JOIN (SELECT 'LOAN_MANAGE' c UNION SELECT 'LOAN_APPROVE') p WHERE r.code IN ('HR_ADMIN', 'PAYROLL_APPROVER') AND NOT (r.code = 'PAYROLL_APPROVER' AND p.c = 'LOAN_MANAGE');
INSERT IGNORE INTO hr_setting_def (setting_key, grp, label, help_text, value_type, unit, min_value, max_value, enum_values, sort_order) VALUES
 ('EXPENSE_IN_SALARY', 'Payroll', 'Pay approved expense with the salary', 'ON: the expense statements approved by the admin and not paid yet are added to the salary slip as Expense Reimbursement (once). OFF: expense is not touched by payroll', 'BOOL', NULL, NULL, NULL, NULL, 70),
 ('EXPENSE_SALARY_FROM_YM', 'Payroll', 'Expense in salary - from month', 'Only expense statements of this month (YYYYMM, e.g. 202604) or later are added to the salary; older ones are never picked up. Blank = last month and later', 'INT', 'YYYYMM', '200001', '999912', NULL, 71),
 ('LOAN_MAX_DEDUCT_PCT', 'Payroll', 'Loan EMI - maximum share of the net salary', 'EMIs are deducted only while they stay within this percent of the net salary; the rest waits for the next month. 0 = no limit (the net salary never goes below zero)', 'DECIMAL', '%', '0', '100', NULL, 72);

USE sfa_demo;
CREATE TABLE IF NOT EXISTS hr_loan (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, loan_type VARCHAR(8) NOT NULL DEFAULT 'LOAN' COMMENT 'LOAN / ADVANCE (salary advance)',
  principal DECIMAL(12,2) NOT NULL, interest_rate DECIMAL(6,2) NOT NULL DEFAULT 0 COMMENT '% per year', interest_method VARCHAR(8) NOT NULL DEFAULT 'NONE' COMMENT 'NONE / FLAT / REDUCING',
  tenure_months INT NOT NULL, emi DECIMAL(12,2) NOT NULL DEFAULT 0, total_interest DECIMAL(12,2) NOT NULL DEFAULT 0, total_payable DECIMAL(12,2) NOT NULL DEFAULT 0,
  first_deduct_ym INT NOT NULL COMMENT 'YYYYMM of the first EMI deducted from the salary', purpose VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'REQUESTED' COMMENT 'REQUESTED / APPROVED / REJECTED / CANCELLED / CLOSED',
  requested_by VARCHAR(40) NULL, requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  disbursed_at DATE NULL COMMENT 'EMIs are deducted only after the money is given', disburse_mode VARCHAR(20) NULL, disburse_ref VARCHAR(100) NULL, closed_at DATETIME NULL, remarks VARCHAR(300) NULL,
  PRIMARY KEY (id), KEY ix_hr_loan_emp (emp_id, status), KEY ix_hr_loan_status (status)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='loans and salary advances of employees; the EMI is deducted from the salary';
CREATE TABLE IF NOT EXISTS hr_loan_installment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, seq INT NOT NULL, due_ym INT NOT NULL, opening DECIMAL(12,2) NOT NULL DEFAULT 0, principal_part DECIMAL(12,2) NOT NULL DEFAULT 0, interest_part DECIMAL(12,2) NOT NULL DEFAULT 0, emi DECIMAL(12,2) NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'SCHEDULED' COMMENT 'SCHEDULED / SKIPPED / PAID (paid in cash / foreclosed)', payslip_id BIGINT UNSIGNED NULL COMMENT 'set while the EMI sits in a salary slip; cleared when the slip is deleted', note VARCHAR(200) NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_loan_inst (loan_id, seq), KEY ix_hr_loan_due (due_ym, status), KEY ix_hr_loan_slip (payslip_id),
  CONSTRAINT fk_hr_li_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE, CONSTRAINT fk_hr_li_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS hr_loan_txn (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, loan_id BIGINT UNSIGNED NOT NULL, txn_date DATE NOT NULL, txn_type VARCHAR(12) NOT NULL COMMENT 'DISBURSE / EMI / PART_PAYMENT / FORECLOSE / SKIP / CANCEL / CLOSE', amount DECIMAL(12,2) NOT NULL DEFAULT 0, note VARCHAR(250) NULL, by_emp VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_hr_lt_loan (loan_id), CONSTRAINT fk_hr_lt_loan FOREIGN KEY (loan_id) REFERENCES hr_loan (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='every movement of a loan: the ledger';
CREATE TABLE IF NOT EXISTS hr_adjustment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, ym INT NOT NULL COMMENT 'YYYYMM of the salary it goes into', kind VARCHAR(14) NOT NULL COMMENT 'BONUS / INCENTIVE / ARREAR / OTHER_EARNING / DEDUCTION', head_name VARCHAR(80) NOT NULL, amount DECIMAL(12,2) NOT NULL, reason VARCHAR(300) NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING / APPROVED / REJECTED / CANCELLED', created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_by VARCHAR(40) NULL, approved_at DATETIME NULL, reject_reason VARCHAR(250) NULL,
  payslip_id BIGINT UNSIGNED NULL COMMENT 'set while it sits in a salary slip', batch_ref VARCHAR(40) NULL,
  PRIMARY KEY (id), KEY ix_hr_adj_emp (emp_id, ym), KEY ix_hr_adj_status (status, ym), KEY ix_hr_adj_slip (payslip_id),
  CONSTRAINT fk_hr_adj_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE SET NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='bonus, incentive, arrear and other one-time additions / deductions of a month (admin approved)';
CREATE TABLE IF NOT EXISTS hr_payslip_expense (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, payslip_id BIGINT UNSIGNED NOT NULL, statement_id BIGINT UNSIGNED NOT NULL, amount DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_hr_pe_stmt (statement_id), KEY ix_hr_pe_slip (payslip_id), CONSTRAINT fk_hr_pe_slip FOREIGN KEY (payslip_id) REFERENCES hr_payslip (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='admin-approved expense statements paid together with the salary (a statement is paid once)';
INSERT IGNORE INTO hr_permission_def (code, name, module, sort_order) VALUES ('LOAN_MANAGE', 'Loans, advances, bonus and other pay adjustments - create and manage', 'PAYROLL', 60), ('LOAN_APPROVE', 'Approve loans, advances, bonus and other pay adjustments', 'PAYROLL', 61);
INSERT IGNORE INTO hr_role_permission (role_id, permission_code) SELECT r.id, p.c FROM hr_role r JOIN (SELECT 'LOAN_MANAGE' c UNION SELECT 'LOAN_APPROVE') p WHERE r.code IN ('HR_ADMIN', 'PAYROLL_APPROVER') AND NOT (r.code = 'PAYROLL_APPROVER' AND p.c = 'LOAN_MANAGE');
INSERT IGNORE INTO hr_setting_def (setting_key, grp, label, help_text, value_type, unit, min_value, max_value, enum_values, sort_order) VALUES
 ('EXPENSE_IN_SALARY', 'Payroll', 'Pay approved expense with the salary', 'ON: the expense statements approved by the admin and not paid yet are added to the salary slip as Expense Reimbursement (once). OFF: expense is not touched by payroll', 'BOOL', NULL, NULL, NULL, NULL, 70),
 ('EXPENSE_SALARY_FROM_YM', 'Payroll', 'Expense in salary - from month', 'Only expense statements of this month (YYYYMM, e.g. 202604) or later are added to the salary; older ones are never picked up. Blank = last month and later', 'INT', 'YYYYMM', '200001', '999912', NULL, 71),
 ('LOAN_MAX_DEDUCT_PCT', 'Payroll', 'Loan EMI - maximum share of the net salary', 'EMIs are deducted only while they stay within this percent of the net salary; the rest waits for the next month. 0 = no limit (the net salary never goes below zero)', 'DECIMAL', '%', '0', '100', NULL, 72);
