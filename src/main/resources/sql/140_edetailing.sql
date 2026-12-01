-- 140: e-detailing - edetail_setting, edetail_presentation, edetail_slide, edetail_assign, edetail_session, edetail_slide_view. Safe to re-run.

USE acme_db;
CREATE TABLE IF NOT EXISTS edetail_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(200) NOT NULL, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: SLOGAN_MODE AUTO / HOLD, SLOGAN_SECONDS, AUTO_NEXT_SECONDS, COVER_DEFAULT, END_DEFAULT, DIRECT_SHOW';
CREATE TABLE IF NOT EXISTS edetail_presentation (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description VARCHAR(1000) NULL, item_id BIGINT UNSIGNED NULL COMMENT 'the product this presentation is about (item_master)',
  cover_enabled TINYINT(1) NULL COMMENT 'NULL = the company default', cover_title VARCHAR(200) NULL, cover_text VARCHAR(1000) NULL, cover_image_path VARCHAR(400) NULL, cover_image_type VARCHAR(100) NULL,
  end_enabled TINYINT(1) NULL, end_title VARCHAR(200) NULL, end_text VARCHAR(1000) NULL, end_image_path VARCHAR(400) NULL, end_image_type VARCHAR(100) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: the visual (presentation) of a product';
CREATE TABLE IF NOT EXISTS edetail_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, kind VARCHAR(5) NOT NULL COMMENT 'IMAGE / VIDEO / PDF', title VARCHAR(200) NULL,
  file_path VARCHAR(400) NOT NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  slogan VARCHAR(300) NULL COMMENT 'shown over the top of the slide', slogan_mode VARCHAR(5) NULL COMMENT 'NULL = company default, AUTO (closes by itself), HOLD (stays), NONE', slogan_seconds INT NULL COMMENT 'NULL = company default', auto_next_seconds INT NULL COMMENT 'NULL = company default, 0 = no auto next',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id), KEY ix_edetail_slide_p (presentation_id, sort_order), CONSTRAINT fk_edetail_slide_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS edetail_assign (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_assign (presentation_id, emp_id), KEY ix_edetail_assign_emp (emp_id), CONSTRAINT fk_edetail_assign_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a user with no row here sees every presentation; with rows he sees only those';
CREATE TABLE IF NOT EXISTS edetail_session (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, presentation_id BIGINT UNSIGNED NOT NULL, presentation_title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none',
  client_id BIGINT NULL, client_name VARCHAR(200) NULL, source VARCHAR(8) NOT NULL DEFAULT 'DIRECT' COMMENT 'CHECKIN (from the client check-in of the DCR) / DIRECT', dcr_date DATE NULL,
  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, ended_at DATETIME NULL, total_seconds INT NOT NULL DEFAULT 0, slides_seen INT NOT NULL DEFAULT 0, ended TINYINT(1) NOT NULL DEFAULT 0, device VARCHAR(160) NULL,
  PRIMARY KEY (id), KEY ix_edetail_sess_emp (emp_id, started_at), KEY ix_edetail_sess_p (presentation_id, started_at), KEY ix_edetail_sess_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='one showing of a presentation to a client';
CREATE TABLE IF NOT EXISTS edetail_slide_view (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, session_id BIGINT UNSIGNED NOT NULL, label VARCHAR(5) NOT NULL DEFAULT 'SLIDE' COMMENT 'COVER / SLIDE / END', slide_id BIGINT NOT NULL DEFAULT 0, page_no INT NOT NULL DEFAULT 1 COMMENT 'page of a pdf slide', seconds INT NOT NULL DEFAULT 0, opens INT NOT NULL DEFAULT 0,
  first_at DATETIME NULL, last_at DATETIME NULL, PRIMARY KEY (id), UNIQUE KEY uq_edetail_view (session_id, label, slide_id, page_no), CONSTRAINT fk_edetail_view_s FOREIGN KEY (session_id) REFERENCES edetail_session (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='seconds the client looked at each slide / pdf page in a showing';

USE globex_db;
CREATE TABLE IF NOT EXISTS edetail_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(200) NOT NULL, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: SLOGAN_MODE AUTO / HOLD, SLOGAN_SECONDS, AUTO_NEXT_SECONDS, COVER_DEFAULT, END_DEFAULT, DIRECT_SHOW';
CREATE TABLE IF NOT EXISTS edetail_presentation (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description VARCHAR(1000) NULL, item_id BIGINT UNSIGNED NULL COMMENT 'the product this presentation is about (item_master)',
  cover_enabled TINYINT(1) NULL COMMENT 'NULL = the company default', cover_title VARCHAR(200) NULL, cover_text VARCHAR(1000) NULL, cover_image_path VARCHAR(400) NULL, cover_image_type VARCHAR(100) NULL,
  end_enabled TINYINT(1) NULL, end_title VARCHAR(200) NULL, end_text VARCHAR(1000) NULL, end_image_path VARCHAR(400) NULL, end_image_type VARCHAR(100) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: the visual (presentation) of a product';
CREATE TABLE IF NOT EXISTS edetail_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, kind VARCHAR(5) NOT NULL COMMENT 'IMAGE / VIDEO / PDF', title VARCHAR(200) NULL,
  file_path VARCHAR(400) NOT NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  slogan VARCHAR(300) NULL COMMENT 'shown over the top of the slide', slogan_mode VARCHAR(5) NULL COMMENT 'NULL = company default, AUTO (closes by itself), HOLD (stays), NONE', slogan_seconds INT NULL COMMENT 'NULL = company default', auto_next_seconds INT NULL COMMENT 'NULL = company default, 0 = no auto next',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id), KEY ix_edetail_slide_p (presentation_id, sort_order), CONSTRAINT fk_edetail_slide_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS edetail_assign (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_assign (presentation_id, emp_id), KEY ix_edetail_assign_emp (emp_id), CONSTRAINT fk_edetail_assign_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a user with no row here sees every presentation; with rows he sees only those';
CREATE TABLE IF NOT EXISTS edetail_session (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, presentation_id BIGINT UNSIGNED NOT NULL, presentation_title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none',
  client_id BIGINT NULL, client_name VARCHAR(200) NULL, source VARCHAR(8) NOT NULL DEFAULT 'DIRECT' COMMENT 'CHECKIN (from the client check-in of the DCR) / DIRECT', dcr_date DATE NULL,
  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, ended_at DATETIME NULL, total_seconds INT NOT NULL DEFAULT 0, slides_seen INT NOT NULL DEFAULT 0, ended TINYINT(1) NOT NULL DEFAULT 0, device VARCHAR(160) NULL,
  PRIMARY KEY (id), KEY ix_edetail_sess_emp (emp_id, started_at), KEY ix_edetail_sess_p (presentation_id, started_at), KEY ix_edetail_sess_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='one showing of a presentation to a client';
CREATE TABLE IF NOT EXISTS edetail_slide_view (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, session_id BIGINT UNSIGNED NOT NULL, label VARCHAR(5) NOT NULL DEFAULT 'SLIDE' COMMENT 'COVER / SLIDE / END', slide_id BIGINT NOT NULL DEFAULT 0, page_no INT NOT NULL DEFAULT 1 COMMENT 'page of a pdf slide', seconds INT NOT NULL DEFAULT 0, opens INT NOT NULL DEFAULT 0,
  first_at DATETIME NULL, last_at DATETIME NULL, PRIMARY KEY (id), UNIQUE KEY uq_edetail_view (session_id, label, slide_id, page_no), CONSTRAINT fk_edetail_view_s FOREIGN KEY (session_id) REFERENCES edetail_session (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='seconds the client looked at each slide / pdf page in a showing';

USE initech_db;
CREATE TABLE IF NOT EXISTS edetail_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(200) NOT NULL, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: SLOGAN_MODE AUTO / HOLD, SLOGAN_SECONDS, AUTO_NEXT_SECONDS, COVER_DEFAULT, END_DEFAULT, DIRECT_SHOW';
CREATE TABLE IF NOT EXISTS edetail_presentation (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description VARCHAR(1000) NULL, item_id BIGINT UNSIGNED NULL COMMENT 'the product this presentation is about (item_master)',
  cover_enabled TINYINT(1) NULL COMMENT 'NULL = the company default', cover_title VARCHAR(200) NULL, cover_text VARCHAR(1000) NULL, cover_image_path VARCHAR(400) NULL, cover_image_type VARCHAR(100) NULL,
  end_enabled TINYINT(1) NULL, end_title VARCHAR(200) NULL, end_text VARCHAR(1000) NULL, end_image_path VARCHAR(400) NULL, end_image_type VARCHAR(100) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: the visual (presentation) of a product';
CREATE TABLE IF NOT EXISTS edetail_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, kind VARCHAR(5) NOT NULL COMMENT 'IMAGE / VIDEO / PDF', title VARCHAR(200) NULL,
  file_path VARCHAR(400) NOT NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  slogan VARCHAR(300) NULL COMMENT 'shown over the top of the slide', slogan_mode VARCHAR(5) NULL COMMENT 'NULL = company default, AUTO (closes by itself), HOLD (stays), NONE', slogan_seconds INT NULL COMMENT 'NULL = company default', auto_next_seconds INT NULL COMMENT 'NULL = company default, 0 = no auto next',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id), KEY ix_edetail_slide_p (presentation_id, sort_order), CONSTRAINT fk_edetail_slide_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS edetail_assign (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_assign (presentation_id, emp_id), KEY ix_edetail_assign_emp (emp_id), CONSTRAINT fk_edetail_assign_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a user with no row here sees every presentation; with rows he sees only those';
CREATE TABLE IF NOT EXISTS edetail_session (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, presentation_id BIGINT UNSIGNED NOT NULL, presentation_title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none',
  client_id BIGINT NULL, client_name VARCHAR(200) NULL, source VARCHAR(8) NOT NULL DEFAULT 'DIRECT' COMMENT 'CHECKIN (from the client check-in of the DCR) / DIRECT', dcr_date DATE NULL,
  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, ended_at DATETIME NULL, total_seconds INT NOT NULL DEFAULT 0, slides_seen INT NOT NULL DEFAULT 0, ended TINYINT(1) NOT NULL DEFAULT 0, device VARCHAR(160) NULL,
  PRIMARY KEY (id), KEY ix_edetail_sess_emp (emp_id, started_at), KEY ix_edetail_sess_p (presentation_id, started_at), KEY ix_edetail_sess_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='one showing of a presentation to a client';
CREATE TABLE IF NOT EXISTS edetail_slide_view (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, session_id BIGINT UNSIGNED NOT NULL, label VARCHAR(5) NOT NULL DEFAULT 'SLIDE' COMMENT 'COVER / SLIDE / END', slide_id BIGINT NOT NULL DEFAULT 0, page_no INT NOT NULL DEFAULT 1 COMMENT 'page of a pdf slide', seconds INT NOT NULL DEFAULT 0, opens INT NOT NULL DEFAULT 0,
  first_at DATETIME NULL, last_at DATETIME NULL, PRIMARY KEY (id), UNIQUE KEY uq_edetail_view (session_id, label, slide_id, page_no), CONSTRAINT fk_edetail_view_s FOREIGN KEY (session_id) REFERENCES edetail_session (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='seconds the client looked at each slide / pdf page in a showing';

USE sfa_demo;
CREATE TABLE IF NOT EXISTS edetail_setting (
  setting_key VARCHAR(40) NOT NULL, setting_value VARCHAR(200) NOT NULL, updated_by VARCHAR(40) NULL, updated_at DATETIME NULL, PRIMARY KEY (setting_key)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: SLOGAN_MODE AUTO / HOLD, SLOGAN_SECONDS, AUTO_NEXT_SECONDS, COVER_DEFAULT, END_DEFAULT, DIRECT_SHOW';
CREATE TABLE IF NOT EXISTS edetail_presentation (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, title VARCHAR(200) NOT NULL, description VARCHAR(1000) NULL, item_id BIGINT UNSIGNED NULL COMMENT 'the product this presentation is about (item_master)',
  cover_enabled TINYINT(1) NULL COMMENT 'NULL = the company default', cover_title VARCHAR(200) NULL, cover_text VARCHAR(1000) NULL, cover_image_path VARCHAR(400) NULL, cover_image_type VARCHAR(100) NULL,
  end_enabled TINYINT(1) NULL, end_title VARCHAR(200) NULL, end_text VARCHAR(1000) NULL, end_image_path VARCHAR(400) NULL, end_image_type VARCHAR(100) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1, created_by VARCHAR(40) NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
  PRIMARY KEY (id), KEY ix_edetail_item (item_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='e-detailing: the visual (presentation) of a product';
CREATE TABLE IF NOT EXISTS edetail_slide (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, sort_order INT NOT NULL DEFAULT 100, kind VARCHAR(5) NOT NULL COMMENT 'IMAGE / VIDEO / PDF', title VARCHAR(200) NULL,
  file_path VARCHAR(400) NOT NULL, file_name VARCHAR(200) NULL, file_type VARCHAR(100) NULL, file_size BIGINT NULL,
  slogan VARCHAR(300) NULL COMMENT 'shown over the top of the slide', slogan_mode VARCHAR(5) NULL COMMENT 'NULL = company default, AUTO (closes by itself), HOLD (stays), NONE', slogan_seconds INT NULL COMMENT 'NULL = company default', auto_next_seconds INT NULL COMMENT 'NULL = company default, 0 = no auto next',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id), KEY ix_edetail_slide_p (presentation_id, sort_order), CONSTRAINT fk_edetail_slide_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS edetail_assign (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, presentation_id BIGINT UNSIGNED NOT NULL, emp_id VARCHAR(40) NOT NULL, assigned_by VARCHAR(40) NULL, assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), UNIQUE KEY uq_edetail_assign (presentation_id, emp_id), KEY ix_edetail_assign_emp (emp_id), CONSTRAINT fk_edetail_assign_p FOREIGN KEY (presentation_id) REFERENCES edetail_presentation (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='a user with no row here sees every presentation; with rows he sees only those';
CREATE TABLE IF NOT EXISTS edetail_session (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, emp_id VARCHAR(40) NOT NULL, presentation_id BIGINT UNSIGNED NOT NULL, presentation_title VARCHAR(200) NULL, client_kind TINYINT NOT NULL DEFAULT 0 COMMENT '1 listed client, 2 unlisted client, 0 none',
  client_id BIGINT NULL, client_name VARCHAR(200) NULL, source VARCHAR(8) NOT NULL DEFAULT 'DIRECT' COMMENT 'CHECKIN (from the client check-in of the DCR) / DIRECT', dcr_date DATE NULL,
  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, ended_at DATETIME NULL, total_seconds INT NOT NULL DEFAULT 0, slides_seen INT NOT NULL DEFAULT 0, ended TINYINT(1) NOT NULL DEFAULT 0, device VARCHAR(160) NULL,
  PRIMARY KEY (id), KEY ix_edetail_sess_emp (emp_id, started_at), KEY ix_edetail_sess_p (presentation_id, started_at), KEY ix_edetail_sess_client (client_kind, client_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='one showing of a presentation to a client';
CREATE TABLE IF NOT EXISTS edetail_slide_view (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, session_id BIGINT UNSIGNED NOT NULL, label VARCHAR(5) NOT NULL DEFAULT 'SLIDE' COMMENT 'COVER / SLIDE / END', slide_id BIGINT NOT NULL DEFAULT 0, page_no INT NOT NULL DEFAULT 1 COMMENT 'page of a pdf slide', seconds INT NOT NULL DEFAULT 0, opens INT NOT NULL DEFAULT 0,
  first_at DATETIME NULL, last_at DATETIME NULL, PRIMARY KEY (id), UNIQUE KEY uq_edetail_view (session_id, label, slide_id, page_no), CONSTRAINT fk_edetail_view_s FOREIGN KEY (session_id) REFERENCES edetail_session (id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='seconds the client looked at each slide / pdf page in a showing';
