-- 142: e-detailing by BRAND: slides and cover / end notes belong to a brand; one GLOBAL cover / end note row for the brands that have none. Run after 140. Safe to re-run.

USE acme_db;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_presentation' AND COLUMN_NAME = 'brand_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_presentation ADD COLUMN brand_id BIGINT UNSIGNED NULL COMMENT ''brand_master.id: the visuals of this brand'' AFTER item_id, ADD COLUMN is_global TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''1 = the global cover / end note row (no slides)'' AFTER brand_id, ADD KEY ix_edetail_brand (brand_id)', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'presentation_ids');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN presentation_ids VARCHAR(300) NULL COMMENT ''the brands (presentations) shown in this showing, comma separated'' AFTER presentation_title', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
UPDATE edetail_presentation p JOIN item_master i ON i.id = p.item_id SET p.brand_id = i.brand_id WHERE p.brand_id IS NULL AND p.is_global = 0 AND i.brand_id IS NOT NULL;
INSERT INTO edetail_presentation (title, is_global, is_active) SELECT 'Global notes', 1, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM edetail_presentation WHERE is_global = 1);

USE globex_db;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_presentation' AND COLUMN_NAME = 'brand_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_presentation ADD COLUMN brand_id BIGINT UNSIGNED NULL COMMENT ''brand_master.id: the visuals of this brand'' AFTER item_id, ADD COLUMN is_global TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''1 = the global cover / end note row (no slides)'' AFTER brand_id, ADD KEY ix_edetail_brand (brand_id)', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'presentation_ids');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN presentation_ids VARCHAR(300) NULL COMMENT ''the brands (presentations) shown in this showing, comma separated'' AFTER presentation_title', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
UPDATE edetail_presentation p JOIN item_master i ON i.id = p.item_id SET p.brand_id = i.brand_id WHERE p.brand_id IS NULL AND p.is_global = 0 AND i.brand_id IS NOT NULL;
INSERT INTO edetail_presentation (title, is_global, is_active) SELECT 'Global notes', 1, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM edetail_presentation WHERE is_global = 1);

USE initech_db;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_presentation' AND COLUMN_NAME = 'brand_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_presentation ADD COLUMN brand_id BIGINT UNSIGNED NULL COMMENT ''brand_master.id: the visuals of this brand'' AFTER item_id, ADD COLUMN is_global TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''1 = the global cover / end note row (no slides)'' AFTER brand_id, ADD KEY ix_edetail_brand (brand_id)', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'presentation_ids');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN presentation_ids VARCHAR(300) NULL COMMENT ''the brands (presentations) shown in this showing, comma separated'' AFTER presentation_title', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
UPDATE edetail_presentation p JOIN item_master i ON i.id = p.item_id SET p.brand_id = i.brand_id WHERE p.brand_id IS NULL AND p.is_global = 0 AND i.brand_id IS NOT NULL;
INSERT INTO edetail_presentation (title, is_global, is_active) SELECT 'Global notes', 1, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM edetail_presentation WHERE is_global = 1);

USE sfa_demo;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_presentation' AND COLUMN_NAME = 'brand_id');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_presentation ADD COLUMN brand_id BIGINT UNSIGNED NULL COMMENT ''brand_master.id: the visuals of this brand'' AFTER item_id, ADD COLUMN is_global TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''1 = the global cover / end note row (no slides)'' AFTER brand_id, ADD KEY ix_edetail_brand (brand_id)', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'edetail_session' AND COLUMN_NAME = 'presentation_ids');
SET @s := IF(@c = 0, 'ALTER TABLE edetail_session ADD COLUMN presentation_ids VARCHAR(300) NULL COMMENT ''the brands (presentations) shown in this showing, comma separated'' AFTER presentation_title', 'SELECT 1');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
UPDATE edetail_presentation p JOIN item_master i ON i.id = p.item_id SET p.brand_id = i.brand_id WHERE p.brand_id IS NULL AND p.is_global = 0 AND i.brand_id IS NOT NULL;
INSERT INTO edetail_presentation (title, is_global, is_active) SELECT 'Global notes', 1, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM edetail_presentation WHERE is_global = 1);
