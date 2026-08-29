-- ============================================================
-- 迁移：扩展 medications 表，支持全飞秒 SMILE 滴眼康复方案
-- 日期：2026-08-29
-- 兼容：已有数据全部保留，所有新增字段均为可选
-- ============================================================

USE rehabilitation;

-- medications 表新增字段（滴眼专用 + 阶梯减量规则）
ALTER TABLE medications
    ADD COLUMN brand                    VARCHAR(100)   DEFAULT NULL  COMMENT '商品名（如：氟美童、海露）'  AFTER name,
    ADD COLUMN eyes                     VARCHAR(10)    DEFAULT NULL  COMMENT 'left/right/both 用药眼睛'     AFTER end_date,
    ADD COLUMN single_use               TINYINT(1)     DEFAULT 0     COMMENT '是否单支一次性包装'            AFTER eyes,
    ADD COLUMN preservative_free        TINYINT(1)     DEFAULT 0     COMMENT '是否不含防腐剂'               AFTER single_use,
    ADD COLUMN package_type             VARCHAR(30)    DEFAULT NULL  COMMENT 'single_use_vial/bottle_pump/bottle_suspension/bottle_normal' AFTER preservative_free,
    ADD COLUMN package_note             VARCHAR(255)   DEFAULT NULL  COMMENT '包装说明'                     AFTER package_type,
    ADD COLUMN category                 VARCHAR(50)    DEFAULT NULL  COMMENT 'antibiotic/steroid/artificial_tears/cornea_repair' AFTER package_note,
    ADD COLUMN action                   VARCHAR(255)   DEFAULT NULL  COMMENT '药理作用说明'                 AFTER category,
    ADD COLUMN interval_minutes_between INT            DEFAULT 5     COMMENT '不同药物间隔分钟数'           AFTER action,
    ADD COLUMN drop_order_priority      INT            DEFAULT 0     COMMENT '滴眼顺序优先级（数字小先滴）' AFTER interval_minutes_between,
    ADD COLUMN can_extra_dose           TINYINT(1)     DEFAULT 0     COMMENT '是否允许按需加滴'             AFTER drop_order_priority,
    ADD COLUMN extra_dose_trigger       VARCHAR(255)   DEFAULT NULL  COMMENT '加滴触发条件'                 AFTER can_extra_dose,
    ADD COLUMN special_instructions     TEXT           DEFAULT NULL  COMMENT 'JSON 数组：特殊说明'          AFTER extra_dose_trigger,
    ADD COLUMN taper_rule               TEXT           DEFAULT NULL  COMMENT 'JSON：阶梯减量规则配置'       AFTER special_instructions;

-- surgery_records 表扩展：补充手术方式字段，方便区分眼科/耳鼻喉科等
ALTER TABLE surgery_records
    ADD COLUMN surgery_method           VARCHAR(100)   DEFAULT NULL  COMMENT '具体手术方式（如：全飞秒SMILE）'  AFTER surgery_type,
    ADD COLUMN emergency_phone          VARCHAR(30)    DEFAULT NULL  COMMENT '紧急联系电话'                    AFTER doctor,
    ADD COLUMN rehab_cycle_days         INT            DEFAULT 90    COMMENT '康复周期天数（用于进度条）'       AFTER emergency_phone;

-- daily_tasks 表扩展：支持复查类型任务
ALTER TABLE daily_tasks
    ADD COLUMN task_type                VARCHAR(30)    DEFAULT 'normal'  COMMENT 'normal/medication/recheck/symptom_log'  AFTER medication_id,
    ADD COLUMN recheck_date             DATE           DEFAULT NULL  COMMENT '如为复查任务：指定日期'            AFTER task_type,
    ADD COLUMN priority                 VARCHAR(10)    DEFAULT 'medium'  COMMENT 'high/medium/low'                 AFTER recheck_date;

-- 建表（如不存在）：复查时间表，独立管理 5 个节点
CREATE TABLE IF NOT EXISTS recheck_schedules (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    surgery_id      BIGINT                DEFAULT NULL,
    node_name       VARCHAR(50)  NOT NULL COMMENT '如 术后1周 / 术后1月',
    scheduled_date  DATE         NOT NULL,
    reminder_date   DATE                  DEFAULT NULL COMMENT '提前多少天的提醒日期',
    remind_before   INT                   DEFAULT 2    COMMENT '提前提醒天数',
    days_after_surgery INT                DEFAULT 0    COMMENT '距离手术后天数',
    notes           VARCHAR(500)          DEFAULT NULL,
    completed       TINYINT(1)   DEFAULT 0,
    completed_at    DATETIME              DEFAULT NULL,
    priority        VARCHAR(10)  DEFAULT 'medium',
    created_at      DATETIME     DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_scheduled_date (scheduled_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='复查时间表';

SELECT '眼部康复字段迁移完成！' AS message;
