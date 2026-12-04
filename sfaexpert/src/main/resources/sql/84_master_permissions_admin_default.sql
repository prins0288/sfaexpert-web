-- ===========================================================================
-- 84_master_permissions_admin_default.sql — PER TENANT database
--
-- Master data (State, Division, Category, Speciality, Image Type, Employee …) can be
-- added / edited / activated / uploaded only by Admin level and above UNLESS the code is
-- granted in Permission Master (PermissionService.adminOnlyByDefault). Client and Area are
-- the exceptions: everyone adds their own, add / delete go for manager / admin approval.
--
-- This script only makes sure the codes that were missing from the catalog show up in
-- Permission Master so they can be granted: EMP_DETAIL_ADD (create a NEW employee),
-- SALUTATION_SAVE, SALUTATION_STATUS. Access defaults come from code, not from this table.
-- Idempotent. Run: mysql -u myroot < src/main/resources/sql/84_master_permissions_admin_default.sql
-- ===========================================================================

-- ==================== acme_db ====================
USE acme_db;
INSERT IGNORE INTO permission_master (permission_code, module, description, status, created_at, created_by) VALUES
    ('EMP_DETAIL_ADD', 'Create Employee', 'Create a NEW employee (admin level by default; edit = EMP_DETAIL_SAVE)', 1, NOW(), 'seed'),
    ('SALUTATION_SAVE', 'Salutation', 'Add / edit Salutation', 1, NOW(), 'seed');

-- ==================== globex_db ====================
USE globex_db;
INSERT IGNORE INTO permission_master (permission_code, module, description, status, created_at, created_by) VALUES
    ('EMP_DETAIL_ADD', 'Create Employee', 'Create a NEW employee (admin level by default; edit = EMP_DETAIL_SAVE)', 1, NOW(), 'seed'),
    ('SALUTATION_SAVE', 'Salutation', 'Add / edit Salutation', 1, NOW(), 'seed');

-- ==================== initech_db ====================
USE initech_db;
INSERT IGNORE INTO permission_master (permission_code, module, description, status, created_at, created_by) VALUES
    ('EMP_DETAIL_ADD', 'Create Employee', 'Create a NEW employee (admin level by default; edit = EMP_DETAIL_SAVE)', 1, NOW(), 'seed'),
    ('SALUTATION_SAVE', 'Salutation', 'Add / edit Salutation', 1, NOW(), 'seed');

-- ==================== sfa_demo ====================
USE sfa_demo;
INSERT IGNORE INTO permission_master (permission_code, module, description, status, created_at, created_by) VALUES
    ('EMP_DETAIL_ADD', 'Create Employee', 'Create a NEW employee (admin level by default; edit = EMP_DETAIL_SAVE)', 1, NOW(), 'seed'),
    ('SALUTATION_SAVE', 'Salutation', 'Add / edit Salutation', 1, NOW(), 'seed');
