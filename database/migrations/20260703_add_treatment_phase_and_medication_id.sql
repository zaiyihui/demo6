-- 迁移脚本: 添加治疗阶段和用药关联字段
-- 创建日期: 2026-07-03
-- 版本: v1.0.1

USE rehabilitation;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.columns 
    WHERE table_schema = 'rehabilitation' AND table_name = 'medications' AND column_name = 'treatment_phase'
);

SET @sql = IF(@col_exists = 0, 
    'ALTER TABLE medications ADD COLUMN treatment_phase TINYINT DEFAULT 2 COMMENT ''治疗阶段：1=术前准备, 2=术后恢复, 3=康复训练, 4=维持治疗''', 
    'SELECT ''treatment_phase 已存在'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM information_schema.statistics 
    WHERE table_schema = 'rehabilitation' AND table_name = 'medications' AND index_name = 'idx_treatment_phase'
);

SET @sql = IF(@idx_exists = 0, 
    'ALTER TABLE medications ADD INDEX idx_treatment_phase (treatment_phase)', 
    'SELECT ''idx_treatment_phase 已存在'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.columns 
    WHERE table_schema = 'rehabilitation' AND table_name = 'daily_tasks' AND column_name = 'medication_id'
);

SET @sql = IF(@col_exists = 0, 
    'ALTER TABLE daily_tasks ADD COLUMN medication_id BIGINT COMMENT ''关联用药ID''', 
    'SELECT ''medication_id 已存在'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM information_schema.statistics 
    WHERE table_schema = 'rehabilitation' AND table_name = 'daily_tasks' AND index_name = 'idx_medication_id'
);

SET @sql = IF(@idx_exists = 0, 
    'ALTER TABLE daily_tasks ADD INDEX idx_medication_id (medication_id)', 
    'SELECT ''idx_medication_id 已存在'' AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;