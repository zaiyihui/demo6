-- 康复陪伴助手数据库初始化脚本
-- 创建数据库
CREATE DATABASE IF NOT EXISTS rehabilitation
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE rehabilitation;

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    phone VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255),
    nickname VARCHAR(50),
    avatar_url VARCHAR(255),
    mode TINYINT DEFAULT 0 COMMENT '0=标准版, 1=长辈模式',
    type TINYINT DEFAULT 0 COMMENT '0=普通用户, 1=内测账号, 2=公开内测账号',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 短信验证码表
CREATE TABLE IF NOT EXISTS sms_codes (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    phone VARCHAR(20) NOT NULL,
    code VARCHAR(10) NOT NULL,
    expired_at DATETIME NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='短信验证码表';

-- 医嘱记录表
CREATE TABLE IF NOT EXISTS medical_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    record_type TINYINT NOT NULL COMMENT '1=图片, 2=PDF, 3=语音',
    file_url VARCHAR(500),
    original_text TEXT,
    parsed_result JSON,
    rehab_cycle INT DEFAULT 0 COMMENT '康复周期(天)',
    parsed_at DATETIME,
    status VARCHAR(20) DEFAULT 'pending' COMMENT 'pending/processing/completed',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='医嘱记录表';

-- 解析后的医嘱详情表
CREATE TABLE IF NOT EXISTS parsed_advice (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    record_id BIGINT NOT NULL,
    advice_type VARCHAR(20) NOT NULL COMMENT 'diet/exercise/medication/recheck',
    content TEXT NOT NULL,
    priority INT DEFAULT 2 COMMENT '1=高, 2=中, 3=低',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_record_id (record_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='解析后的医嘱详情表';

-- 药品表
CREATE TABLE IF NOT EXISTS medications (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL COMMENT '药品名称',
    dosage VARCHAR(50) COMMENT '剂量',
    usage_type TINYINT NOT NULL COMMENT '1=口服, 2=滴耳, 3=外用',
    frequency VARCHAR(100) COMMENT '服用频率',
    reminder_times TEXT COMMENT 'JSON数组提醒时间',
    video_url VARCHAR(500) COMMENT '教学视频URL',
    treatment_phase TINYINT DEFAULT 2 COMMENT '治疗阶段：1=术前准备, 2=术后恢复, 3=康复训练, 4=维持治疗',
    start_date DATE,
    end_date DATE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_treatment_phase (treatment_phase)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品表';

-- 用药记录表
CREATE TABLE IF NOT EXISTS medication_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    medication_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    taken_at DATETIME NOT NULL,
    status TINYINT DEFAULT 0 COMMENT '0=未服用, 1=已服用, 2=跳过',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_medication_id (medication_id),
    INDEX idx_user_id (user_id),
    INDEX idx_taken_at (taken_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用药记录表';

-- 每日任务表
CREATE TABLE IF NOT EXISTS daily_tasks (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    deadline DATETIME,
    status TINYINT DEFAULT 0 COMMENT '0=待完成, 1=已完成',
    completed_at DATETIME,
    medication_id BIGINT COMMENT '关联用药ID',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_deadline (deadline),
    INDEX idx_status (status),
    INDEX idx_medication_id (medication_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='每日任务表';

-- 康复进度表
CREATE TABLE IF NOT EXISTS rehabilitation_progress (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL UNIQUE,
    total_days INT DEFAULT 0,
    completed_days INT DEFAULT 0,
    progress_percentage DECIMAL(5,2) DEFAULT 0,
    current_phase VARCHAR(50),
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='康复进度表';

-- 亲友绑定表
CREATE TABLE IF NOT EXISTS family_bindings (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    family_id BIGINT NOT NULL COMMENT '家人用户ID',
    relation VARCHAR(20) NOT NULL COMMENT '关系',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_family_id (family_id),
    UNIQUE KEY uk_user_family (user_id, family_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='亲友绑定表';

-- 插入测试数据
-- 测试用户 (密码为空，使用验证码登录)
INSERT INTO users (phone, nickname, mode) VALUES
('13800138000', '测试用户', 0),
('13800138001', '测试家人', 0);

-- 内测账号 (test1-test10, 密码: Test1234 的 bcrypt 哈希值)
INSERT INTO users (nickname, password_hash, type, mode) VALUES
('test1', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test2', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test3', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test4', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test5', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test6', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test7', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test8', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test9', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0),
('test10', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 1, 0);

-- 公开内测账号 (demo1-demo2, 密码: Demo1234 的 bcrypt 哈希值)
INSERT INTO users (nickname, password_hash, type, mode) VALUES
('demo1', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 2, 0),
('demo2', '$2a$10$N9qo8uLOickgx2ZMRZoMye.IjzqAKL9xL5jvMFVdNJHvGCgTq/VEq', 2, 0);

-- 测试康复进度
INSERT INTO rehabilitation_progress (user_id, total_days, completed_days, progress_percentage, current_phase) VALUES
(1, 30, 15, 50.00, '第二阶段');

-- 测试任务
INSERT INTO daily_tasks (user_id, title, description, deadline, status) VALUES
(1, '做康复体操', '每天上午10点进行康复体操训练', DATE_ADD(NOW(), INTERVAL 2 HOUR), 0),
(1, '按时服药', '记得服用阿司匹林', DATE_ADD(NOW(), INTERVAL 4 HOUR), 0);

-- 测试药品
INSERT INTO medications (user_id, name, dosage, usage_type, frequency, reminder_times, video_url, treatment_phase, start_date, end_date) VALUES
(1, '阿司匹林', '100mg', 1, '每日一次', '["08:00"]', '', 2, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 30 DAY)),
(1, '滴耳液', '2滴', 2, '每日两次', '["08:00", "20:00"]', '', 2, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 7 DAY));

SELECT '数据库初始化完成!' AS message;
