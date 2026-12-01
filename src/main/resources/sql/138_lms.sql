-- 138: LMS / induction - lms_course, lms_lesson, lms_question, lms_option, lms_rule, lms_assignment, lms_lesson_progress, lms_attempt. Safe to re-run.

USE acme_db;
CREATE TABLE IF NOT EXISTS lms_course (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description TEXT NULL,
  category VARCHAR(12) NOT NULL DEFAULT 'TRAINING' COMMENT 'INDUCTION / TRAINING / PRODUCT / COMPLIANCE / OTHER',
  pass_percent TINYINT UNSIGNED NOT NULL DEFAULT 70, max_attempts TINYINT UNSIGNED NOT NULL DEFAULT 3 COMMENT '0 = unlimited', time_limit_min INT NOT NULL DEFAULT 0 COMMENT 'time of one test attempt, 0 = no limit',
  due_days INT NULL COMMENT 'days from the assignment to finish (default for new assignments)', shuffle TINYINT(1) NOT NULL DEFAULT 1, certificate TINYINT(1) NOT NULL DEFAULT 1,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_lms_course_cat (category, is_active)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='LMS: a course / induction programme';
CREATE TABLE IF NOT EXISTS lms_lesson (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, title VARCHAR(200) NOT NULL,
  kind VARCHAR(5) NOT NULL DEFAULT 'TEXT' COMMENT 'TEXT / VIDEO (a web link played on the page) / FILE (pdf, ppt, doc, xls, image) / LINK (opens in a new tab)',
  content_html MEDIUMTEXT NULL, url VARCHAR(500) NULL, file_path VARCHAR(400) NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  min_seconds INT NOT NULL DEFAULT 0 COMMENT 'the lesson can be marked done only after it was open for this long',
  PRIMARY KEY (id), KEY ix_lms_lesson_course (course_id, sort_order), CONSTRAINT fk_lms_lesson_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_question (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, q_text TEXT NOT NULL,
  q_type VARCHAR(6) NOT NULL DEFAULT 'SINGLE' COMMENT 'SINGLE (one right answer, also true / false) or MULTI (all right answers must be chosen)', marks INT NOT NULL DEFAULT 1, explanation VARCHAR(500) NULL,
  PRIMARY KEY (id), KEY ix_lms_q_course (course_id, sort_order), CONSTRAINT fk_lms_q_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_option (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, question_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, opt_text VARCHAR(500) NOT NULL, is_correct TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY ix_lms_opt_q (question_id), CONSTRAINT fk_lms_opt_q FOREIGN KEY (question_id) REFERENCES lms_question (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_rule (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, division_ids VARCHAR(500) NULL, state_ids VARCHAR(500) NULL, hq_ids VARCHAR(500) NULL, designation_ids VARCHAR(500) NULL, emp_ids TEXT NULL,
  auto_new TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = also for employees who join later and match (induction for every new joiner)', effective_from DATE NULL COMMENT 'auto rule: only employees who joined on or after this date', due_days INT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, label VARCHAR(500) NULL COMMENT 'the choice in words, for the history', assigned_count INT NOT NULL DEFAULT 0, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_lms_rule_course (course_id), KEY ix_lms_rule_auto (auto_new, is_active), CONSTRAINT fk_lms_rule_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who a course was given to: a combination of division / state / HQ / designation / users (empty = any)';
CREATE TABLE IF NOT EXISTS lms_assignment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, rule_id BIGINT UNSIGNED NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, due_date DATE NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'NOT_STARTED' COMMENT 'NOT_STARTED / IN_PROGRESS / PASSED / FAILED (attempts used up)', started_at DATETIME NULL, completed_at DATETIME NULL,
  attempts_used INT NOT NULL DEFAULT 0, best_percent DECIMAL(5,2) NULL, last_percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, reminded_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_lms_assign (course_id, emp_id), KEY ix_lms_assign_emp (emp_id, status), KEY ix_lms_assign_status (status, due_date),
  CONSTRAINT fk_lms_assign_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a course given to one employee, with his result';
CREATE TABLE IF NOT EXISTS lms_lesson_progress (
  assignment_id BIGINT UNSIGNED NOT NULL, lesson_id BIGINT UNSIGNED NOT NULL, opened_at DATETIME NULL, done_at DATETIME NULL,
  PRIMARY KEY (assignment_id, lesson_id), CONSTRAINT fk_lms_prog_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_attempt (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, assignment_id BIGINT UNSIGNED NOT NULL, started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, submitted_at DATETIME NULL,
  score INT NULL, total INT NULL, percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, time_taken_sec INT NULL,
  question_ids TEXT NULL COMMENT 'the questions of this attempt, in the order shown', answers_json MEDIUMTEXT NULL, review_json MEDIUMTEXT NULL COMMENT 'per question: right / wrong and the marks',
  PRIMARY KEY (id), KEY ix_lms_attempt_assign (assignment_id), CONSTRAINT fk_lms_attempt_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

USE globex_db;
CREATE TABLE IF NOT EXISTS lms_course (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description TEXT NULL,
  category VARCHAR(12) NOT NULL DEFAULT 'TRAINING' COMMENT 'INDUCTION / TRAINING / PRODUCT / COMPLIANCE / OTHER',
  pass_percent TINYINT UNSIGNED NOT NULL DEFAULT 70, max_attempts TINYINT UNSIGNED NOT NULL DEFAULT 3 COMMENT '0 = unlimited', time_limit_min INT NOT NULL DEFAULT 0 COMMENT 'time of one test attempt, 0 = no limit',
  due_days INT NULL COMMENT 'days from the assignment to finish (default for new assignments)', shuffle TINYINT(1) NOT NULL DEFAULT 1, certificate TINYINT(1) NOT NULL DEFAULT 1,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_lms_course_cat (category, is_active)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='LMS: a course / induction programme';
CREATE TABLE IF NOT EXISTS lms_lesson (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, title VARCHAR(200) NOT NULL,
  kind VARCHAR(5) NOT NULL DEFAULT 'TEXT' COMMENT 'TEXT / VIDEO (a web link played on the page) / FILE (pdf, ppt, doc, xls, image) / LINK (opens in a new tab)',
  content_html MEDIUMTEXT NULL, url VARCHAR(500) NULL, file_path VARCHAR(400) NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  min_seconds INT NOT NULL DEFAULT 0 COMMENT 'the lesson can be marked done only after it was open for this long',
  PRIMARY KEY (id), KEY ix_lms_lesson_course (course_id, sort_order), CONSTRAINT fk_lms_lesson_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_question (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, q_text TEXT NOT NULL,
  q_type VARCHAR(6) NOT NULL DEFAULT 'SINGLE' COMMENT 'SINGLE (one right answer, also true / false) or MULTI (all right answers must be chosen)', marks INT NOT NULL DEFAULT 1, explanation VARCHAR(500) NULL,
  PRIMARY KEY (id), KEY ix_lms_q_course (course_id, sort_order), CONSTRAINT fk_lms_q_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_option (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, question_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, opt_text VARCHAR(500) NOT NULL, is_correct TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY ix_lms_opt_q (question_id), CONSTRAINT fk_lms_opt_q FOREIGN KEY (question_id) REFERENCES lms_question (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_rule (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, division_ids VARCHAR(500) NULL, state_ids VARCHAR(500) NULL, hq_ids VARCHAR(500) NULL, designation_ids VARCHAR(500) NULL, emp_ids TEXT NULL,
  auto_new TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = also for employees who join later and match (induction for every new joiner)', effective_from DATE NULL COMMENT 'auto rule: only employees who joined on or after this date', due_days INT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, label VARCHAR(500) NULL COMMENT 'the choice in words, for the history', assigned_count INT NOT NULL DEFAULT 0, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_lms_rule_course (course_id), KEY ix_lms_rule_auto (auto_new, is_active), CONSTRAINT fk_lms_rule_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who a course was given to: a combination of division / state / HQ / designation / users (empty = any)';
CREATE TABLE IF NOT EXISTS lms_assignment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, rule_id BIGINT UNSIGNED NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, due_date DATE NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'NOT_STARTED' COMMENT 'NOT_STARTED / IN_PROGRESS / PASSED / FAILED (attempts used up)', started_at DATETIME NULL, completed_at DATETIME NULL,
  attempts_used INT NOT NULL DEFAULT 0, best_percent DECIMAL(5,2) NULL, last_percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, reminded_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_lms_assign (course_id, emp_id), KEY ix_lms_assign_emp (emp_id, status), KEY ix_lms_assign_status (status, due_date),
  CONSTRAINT fk_lms_assign_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a course given to one employee, with his result';
CREATE TABLE IF NOT EXISTS lms_lesson_progress (
  assignment_id BIGINT UNSIGNED NOT NULL, lesson_id BIGINT UNSIGNED NOT NULL, opened_at DATETIME NULL, done_at DATETIME NULL,
  PRIMARY KEY (assignment_id, lesson_id), CONSTRAINT fk_lms_prog_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_attempt (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, assignment_id BIGINT UNSIGNED NOT NULL, started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, submitted_at DATETIME NULL,
  score INT NULL, total INT NULL, percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, time_taken_sec INT NULL,
  question_ids TEXT NULL COMMENT 'the questions of this attempt, in the order shown', answers_json MEDIUMTEXT NULL, review_json MEDIUMTEXT NULL COMMENT 'per question: right / wrong and the marks',
  PRIMARY KEY (id), KEY ix_lms_attempt_assign (assignment_id), CONSTRAINT fk_lms_attempt_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

USE initech_db;
CREATE TABLE IF NOT EXISTS lms_course (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description TEXT NULL,
  category VARCHAR(12) NOT NULL DEFAULT 'TRAINING' COMMENT 'INDUCTION / TRAINING / PRODUCT / COMPLIANCE / OTHER',
  pass_percent TINYINT UNSIGNED NOT NULL DEFAULT 70, max_attempts TINYINT UNSIGNED NOT NULL DEFAULT 3 COMMENT '0 = unlimited', time_limit_min INT NOT NULL DEFAULT 0 COMMENT 'time of one test attempt, 0 = no limit',
  due_days INT NULL COMMENT 'days from the assignment to finish (default for new assignments)', shuffle TINYINT(1) NOT NULL DEFAULT 1, certificate TINYINT(1) NOT NULL DEFAULT 1,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_lms_course_cat (category, is_active)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='LMS: a course / induction programme';
CREATE TABLE IF NOT EXISTS lms_lesson (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, title VARCHAR(200) NOT NULL,
  kind VARCHAR(5) NOT NULL DEFAULT 'TEXT' COMMENT 'TEXT / VIDEO (a web link played on the page) / FILE (pdf, ppt, doc, xls, image) / LINK (opens in a new tab)',
  content_html MEDIUMTEXT NULL, url VARCHAR(500) NULL, file_path VARCHAR(400) NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  min_seconds INT NOT NULL DEFAULT 0 COMMENT 'the lesson can be marked done only after it was open for this long',
  PRIMARY KEY (id), KEY ix_lms_lesson_course (course_id, sort_order), CONSTRAINT fk_lms_lesson_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_question (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, q_text TEXT NOT NULL,
  q_type VARCHAR(6) NOT NULL DEFAULT 'SINGLE' COMMENT 'SINGLE (one right answer, also true / false) or MULTI (all right answers must be chosen)', marks INT NOT NULL DEFAULT 1, explanation VARCHAR(500) NULL,
  PRIMARY KEY (id), KEY ix_lms_q_course (course_id, sort_order), CONSTRAINT fk_lms_q_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_option (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, question_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, opt_text VARCHAR(500) NOT NULL, is_correct TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY ix_lms_opt_q (question_id), CONSTRAINT fk_lms_opt_q FOREIGN KEY (question_id) REFERENCES lms_question (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_rule (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, division_ids VARCHAR(500) NULL, state_ids VARCHAR(500) NULL, hq_ids VARCHAR(500) NULL, designation_ids VARCHAR(500) NULL, emp_ids TEXT NULL,
  auto_new TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = also for employees who join later and match (induction for every new joiner)', effective_from DATE NULL COMMENT 'auto rule: only employees who joined on or after this date', due_days INT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, label VARCHAR(500) NULL COMMENT 'the choice in words, for the history', assigned_count INT NOT NULL DEFAULT 0, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_lms_rule_course (course_id), KEY ix_lms_rule_auto (auto_new, is_active), CONSTRAINT fk_lms_rule_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who a course was given to: a combination of division / state / HQ / designation / users (empty = any)';
CREATE TABLE IF NOT EXISTS lms_assignment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, rule_id BIGINT UNSIGNED NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, due_date DATE NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'NOT_STARTED' COMMENT 'NOT_STARTED / IN_PROGRESS / PASSED / FAILED (attempts used up)', started_at DATETIME NULL, completed_at DATETIME NULL,
  attempts_used INT NOT NULL DEFAULT 0, best_percent DECIMAL(5,2) NULL, last_percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, reminded_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_lms_assign (course_id, emp_id), KEY ix_lms_assign_emp (emp_id, status), KEY ix_lms_assign_status (status, due_date),
  CONSTRAINT fk_lms_assign_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a course given to one employee, with his result';
CREATE TABLE IF NOT EXISTS lms_lesson_progress (
  assignment_id BIGINT UNSIGNED NOT NULL, lesson_id BIGINT UNSIGNED NOT NULL, opened_at DATETIME NULL, done_at DATETIME NULL,
  PRIMARY KEY (assignment_id, lesson_id), CONSTRAINT fk_lms_prog_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_attempt (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, assignment_id BIGINT UNSIGNED NOT NULL, started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, submitted_at DATETIME NULL,
  score INT NULL, total INT NULL, percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, time_taken_sec INT NULL,
  question_ids TEXT NULL COMMENT 'the questions of this attempt, in the order shown', answers_json MEDIUMTEXT NULL, review_json MEDIUMTEXT NULL COMMENT 'per question: right / wrong and the marks',
  PRIMARY KEY (id), KEY ix_lms_attempt_assign (assignment_id), CONSTRAINT fk_lms_attempt_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

USE sfa_demo;
CREATE TABLE IF NOT EXISTS lms_course (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description TEXT NULL,
  category VARCHAR(12) NOT NULL DEFAULT 'TRAINING' COMMENT 'INDUCTION / TRAINING / PRODUCT / COMPLIANCE / OTHER',
  pass_percent TINYINT UNSIGNED NOT NULL DEFAULT 70, max_attempts TINYINT UNSIGNED NOT NULL DEFAULT 3 COMMENT '0 = unlimited', time_limit_min INT NOT NULL DEFAULT 0 COMMENT 'time of one test attempt, 0 = no limit',
  due_days INT NULL COMMENT 'days from the assignment to finish (default for new assignments)', shuffle TINYINT(1) NOT NULL DEFAULT 1, certificate TINYINT(1) NOT NULL DEFAULT 1,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_lms_course_cat (category, is_active)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='LMS: a course / induction programme';
CREATE TABLE IF NOT EXISTS lms_lesson (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, title VARCHAR(200) NOT NULL,
  kind VARCHAR(5) NOT NULL DEFAULT 'TEXT' COMMENT 'TEXT / VIDEO (a web link played on the page) / FILE (pdf, ppt, doc, xls, image) / LINK (opens in a new tab)',
  content_html MEDIUMTEXT NULL, url VARCHAR(500) NULL, file_path VARCHAR(400) NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  min_seconds INT NOT NULL DEFAULT 0 COMMENT 'the lesson can be marked done only after it was open for this long',
  PRIMARY KEY (id), KEY ix_lms_lesson_course (course_id, sort_order), CONSTRAINT fk_lms_lesson_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_question (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, q_text TEXT NOT NULL,
  q_type VARCHAR(6) NOT NULL DEFAULT 'SINGLE' COMMENT 'SINGLE (one right answer, also true / false) or MULTI (all right answers must be chosen)', marks INT NOT NULL DEFAULT 1, explanation VARCHAR(500) NULL,
  PRIMARY KEY (id), KEY ix_lms_q_course (course_id, sort_order), CONSTRAINT fk_lms_q_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_option (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, question_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, opt_text VARCHAR(500) NOT NULL, is_correct TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY ix_lms_opt_q (question_id), CONSTRAINT fk_lms_opt_q FOREIGN KEY (question_id) REFERENCES lms_question (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_rule (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, division_ids VARCHAR(500) NULL, state_ids VARCHAR(500) NULL, hq_ids VARCHAR(500) NULL, designation_ids VARCHAR(500) NULL, emp_ids TEXT NULL,
  auto_new TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = also for employees who join later and match (induction for every new joiner)', effective_from DATE NULL COMMENT 'auto rule: only employees who joined on or after this date', due_days INT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, label VARCHAR(500) NULL COMMENT 'the choice in words, for the history', assigned_count INT NOT NULL DEFAULT 0, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY ix_lms_rule_course (course_id), KEY ix_lms_rule_auto (auto_new, is_active), CONSTRAINT fk_lms_rule_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='who a course was given to: a combination of division / state / HQ / designation / users (empty = any)';
CREATE TABLE IF NOT EXISTS lms_assignment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, course_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, rule_id BIGINT UNSIGNED NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, due_date DATE NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'NOT_STARTED' COMMENT 'NOT_STARTED / IN_PROGRESS / PASSED / FAILED (attempts used up)', started_at DATETIME NULL, completed_at DATETIME NULL,
  attempts_used INT NOT NULL DEFAULT 0, best_percent DECIMAL(5,2) NULL, last_percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, reminded_at DATETIME NULL,
  PRIMARY KEY (id), UNIQUE KEY uq_lms_assign (course_id, emp_id), KEY ix_lms_assign_emp (emp_id, status), KEY ix_lms_assign_status (status, due_date),
  CONSTRAINT fk_lms_assign_course FOREIGN KEY (course_id) REFERENCES lms_course (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a course given to one employee, with his result';
CREATE TABLE IF NOT EXISTS lms_lesson_progress (
  assignment_id BIGINT UNSIGNED NOT NULL, lesson_id BIGINT UNSIGNED NOT NULL, opened_at DATETIME NULL, done_at DATETIME NULL,
  PRIMARY KEY (assignment_id, lesson_id), CONSTRAINT fk_lms_prog_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS lms_attempt (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, assignment_id BIGINT UNSIGNED NOT NULL, started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, submitted_at DATETIME NULL,
  score INT NULL, total INT NULL, percent DECIMAL(5,2) NULL, passed TINYINT(1) NOT NULL DEFAULT 0, time_taken_sec INT NULL,
  question_ids TEXT NULL COMMENT 'the questions of this attempt, in the order shown', answers_json MEDIUMTEXT NULL, review_json MEDIUMTEXT NULL COMMENT 'per question: right / wrong and the marks',
  PRIMARY KEY (id), KEY ix_lms_attempt_assign (assignment_id), CONSTRAINT fk_lms_attempt_assign FOREIGN KEY (assignment_id) REFERENCES lms_assignment (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
