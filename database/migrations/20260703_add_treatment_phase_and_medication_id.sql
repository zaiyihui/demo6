-- 迁移脚本: 添加治疗阶段和用药关联字段
-- 创建日期: 2026-07-03
-- 版本: v1.0.1

USE rehabilitation;

-- 备份数据（可选，建议在执行迁移前手动备份）
-- CREATE TABLE medications_backup AS SELECT * FROM medications;
-- CREATE TABLE daily_tasks_backup AS SELECT * FROM daily_tasks;

-- 1. 为 medications 表添加治疗阶段字段
ALTER TABLE medications
ADD COLUMN IF NOT EXISTS treatment_phase TINYINT DEFAULT 2 COMMENT '治疗阶段：1=术前准备, 2=术后恢复, 3=康复训练, 4=维持治疗';

-- 添加索引
ALTER TABLE medications
ADD INDEX IF NOT EXISTS idx_treatment_phase (treatment_phase);

-- 2. 为 daily_tasks 表添加用药关联字段
ALTER TABLE daily_tasks
ADD COLUMN IF NOT EXISTS medication_id BIGINT COMMENT '关联用药ID';

-- 添加索引
ALTER TABLE daily_tasks
ADD INDEX IF NOT EXISTS idx_medication_id (medication_id);

-- 验证迁移结果
SELECT 
    'medications表结构验证' AS verification,
    COUNT(*) AS column_count
FROM information_schema.columns 
WHERE table_schema = 'rehabilitation' AND table_name = 'medications';

SELECT 
    'daily_tasks表结构验证' AS verification,
    COUNT(*) AS column_count
FROM information_schema.columns 
WHERE table_schema = 'rehabilitation' AND table_name = 'daily_tasks';

SELECT '迁移完成!' AS message;