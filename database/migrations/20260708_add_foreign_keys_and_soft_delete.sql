USE rehabilitation;

-- 软删除字段和外键约束迁移

-- 用户表 - 添加软删除字段
ALTER TABLE users
ADD COLUMN deleted_at DATETIME NULL;

-- 医嘱记录表 - 添加软删除字段和外键
ALTER TABLE medical_records
ADD COLUMN deleted_at DATETIME NULL,
ADD CONSTRAINT fk_medical_records_user_id
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- 解析后的医嘱详情表 - 添加软删除字段和外键
ALTER TABLE parsed_advice
ADD COLUMN deleted_at DATETIME NULL,
ADD CONSTRAINT fk_parsed_advice_record_id
FOREIGN KEY (record_id) REFERENCES medical_records(id) ON DELETE CASCADE;

-- 药品表 - 添加软删除字段和外键
ALTER TABLE medications
ADD COLUMN deleted_at DATETIME NULL,
ADD CONSTRAINT fk_medications_user_id
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- 用药记录表 - 添加软删除字段和外键
ALTER TABLE medication_logs
ADD COLUMN deleted_at DATETIME NULL,
ADD CONSTRAINT fk_medication_logs_medication_id
FOREIGN KEY (medication_id) REFERENCES medications(id) ON DELETE CASCADE,
ADD CONSTRAINT fk_medication_logs_user_id
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- 每日任务表 - 添加软删除字段和外键
ALTER TABLE daily_tasks
ADD COLUMN deleted_at DATETIME NULL,
ADD CONSTRAINT fk_daily_tasks_user_id
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
ADD CONSTRAINT fk_daily_tasks_medication_id
FOREIGN KEY (medication_id) REFERENCES medications(id) ON DELETE SET NULL;

-- 康复进度表 - 添加外键
ALTER TABLE rehabilitation_progress
ADD CONSTRAINT fk_rehabilitation_progress_user_id
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- 亲友绑定表 - 添加软删除字段和外键
ALTER TABLE family_bindings
ADD COLUMN deleted_at DATETIME NULL,
ADD CONSTRAINT fk_family_bindings_user_id
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
ADD CONSTRAINT fk_family_bindings_family_id
FOREIGN KEY (family_id) REFERENCES users(id) ON DELETE CASCADE;

-- 添加软删除索引
ALTER TABLE users ADD INDEX idx_users_deleted_at (deleted_at);
ALTER TABLE medical_records ADD INDEX idx_medical_records_deleted_at (deleted_at);
ALTER TABLE parsed_advice ADD INDEX idx_parsed_advice_deleted_at (deleted_at);
ALTER TABLE medications ADD INDEX idx_medications_deleted_at (deleted_at);
ALTER TABLE medication_logs ADD INDEX idx_medication_logs_deleted_at (deleted_at);
ALTER TABLE daily_tasks ADD INDEX idx_daily_tasks_deleted_at (deleted_at);
ALTER TABLE family_bindings ADD INDEX idx_family_bindings_deleted_at (deleted_at);

SELECT '外键约束和软删除字段添加完成!' AS message;
