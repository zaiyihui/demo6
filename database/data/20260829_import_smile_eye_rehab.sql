-- ============================================================
-- 导入：全飞秒 SMILE 术后眼部康复档案（浩栋 专用）
-- 目标用户：默认 user_id = 1（测试用户），可按需替换
-- 手术日期：2026-08-28（运城眼科医院）
-- 建档日期：2026-08-29（术后第1天）
-- 运行前请先执行：20260829_add_eye_rehab_fields.sql
-- ============================================================

USE rehabilitation;

-- 可根据实际用户 ID 替换
SET @uid = 1;
SET @surgery_date = '2026-08-28';

-- ======================================================================
-- 1. 手术记录：双眼 全飞秒SMILE
-- ======================================================================
INSERT INTO surgery_records (user_id, surgery_type, surgery_method, surgery_date, hospital, doctor, emergency_phone, rehab_cycle_days, notes, status)
VALUES (
    @uid,
    '眼科·屈光手术',
    '全飞秒SMILE',
    @surgery_date,
    '运城眼科医院',
    '（以出院记录为准）',
    '0359-2222326',
    365,
    '手术目的：矫正屈光不正（近视/散光），摘掉眼镜。麻醉方式：表面麻醉（滴麻药）。',
    1
);
SET @surgery_id = LAST_INSERT_ID();

-- ======================================================================
-- 2. 康复进度初始化（1年 / 已完成1天）
-- ======================================================================
INSERT INTO rehabilitation_progress (user_id, total_days, completed_days, progress_percentage, current_phase)
VALUES (@uid, 365, 1, ROUND(100*1/365,2), '急性恢复初期（第1-7天）')
ON DUPLICATE KEY UPDATE
    total_days = 365,
    completed_days = GREATEST(completed_days, 1),
    progress_percentage = ROUND(100*completed_days/365,2),
    current_phase = '急性恢复初期（第1-7天）';

-- ======================================================================
-- 3. 四种眼药水（按 术后第1天 4次/日 基准时间）
--    不同药水之间至少间隔 5 分钟
--    滴眼顺序：左氧氟沙星 → 氟米龙 → 海露 → 小牛血
-- ======================================================================

-- 3.1 左氧氟沙星滴眼液（康小清）
INSERT INTO medications (
    user_id, name, brand, dosage, usage_type, frequency,
    reminder_times, treatment_phase, start_date, end_date,
    eyes, single_use, preservative_free, package_type, package_note,
    category, action, interval_minutes_between, drop_order_priority,
    special_instructions
) VALUES (
    @uid,
    '左氧氟沙星滴眼液', '康小清', '1-2滴/眼', 4, '双眼，每日4次，连用7天后停药',
    JSON_ARRAY('08:00','12:30','17:00','21:30'),
    2, @surgery_date, DATE_ADD(@surgery_date, INTERVAL 6 DAY),
    'both', 1, 1,
    'single_use_vial', '单支一次性包装，不含防腐剂。每次开一支新的，滴完双眼即丢弃，不隔夜',
    'antibiotic', '抗生素，预防感染',
    5, 1,
    JSON_ARRAY(
        '每次新开一支，滴完双眼即丢弃',
        '剩余药液不可保存至下次使用',
        '瓶口不可接触眼睛及任何物体'
    )
);

-- 3.2 氟米龙滴眼液（氟美童 0.1%）— 5 步阶梯减量 22 天
INSERT INTO medications (
    user_id, name, brand, dosage, usage_type, frequency,
    reminder_times, treatment_phase, start_date, end_date,
    eyes, single_use, preservative_free, package_type, package_note,
    category, action, interval_minutes_between, drop_order_priority,
    special_instructions, taper_rule
) VALUES (
    @uid,
    '氟米龙滴眼液', '氟美童 0.1%', '1滴/眼', 4, '按阶梯减量 4→3→2→1→停（共22天）',
    JSON_ARRAY('08:05','12:35','17:05','21:35'),
    2, @surgery_date, DATE_ADD(@surgery_date, INTERVAL 21 DAY),
    'both', 0, 0,
    'bottle_suspension', '瓶装混悬液，每次用前必须充分摇匀成乳白色',
    'steroid', '激素，抗炎，防止角膜回退',
    5, 2,
    JSON_ARRAY(
        '使用前必须充分摇匀（混悬液）',
        '不可突然停药，必须按阶梯逐步减量',
        '如减量过程中出现视力回退，立即联系医生'
    ),
    JSON_OBJECT(
        'enabled', TRUE,
        'type', 'step_down',
        'steps', JSON_ARRAY(
            JSON_OBJECT('step',1,'day_start',1,'day_end',7, 'date_start',@surgery_date,                                             'date_end',DATE_ADD(@surgery_date,INTERVAL 6 DAY),  'times_per_day',4,'times',JSON_ARRAY('08:05','12:35','17:05','21:35'),'label','第1-7天'),
            JSON_OBJECT('step',2,'day_start',8,'day_end',12,'date_start',DATE_ADD(@surgery_date,INTERVAL 7 DAY),                         'date_end',DATE_ADD(@surgery_date,INTERVAL 11 DAY), 'times_per_day',3,'times',JSON_ARRAY('08:05','14:05','21:35'),                  'label','第8-12天'),
            JSON_OBJECT('step',3,'day_start',13,'day_end',17,'date_start',DATE_ADD(@surgery_date,INTERVAL 12 DAY),                        'date_end',DATE_ADD(@surgery_date,INTERVAL 16 DAY), 'times_per_day',2,'times',JSON_ARRAY('08:05','21:35'),                              'label','第13-17天'),
            JSON_OBJECT('step',4,'day_start',18,'day_end',22,'date_start',DATE_ADD(@surgery_date,INTERVAL 17 DAY),                        'date_end',DATE_ADD(@surgery_date,INTERVAL 21 DAY), 'times_per_day',1,'times',JSON_ARRAY('08:05'),                                           'label','第18-22天'),
            JSON_OBJECT('step',5,'day_start',23,'day_end',999,'date_start',DATE_ADD(@surgery_date,INTERVAL 22 DAY),                       'date_end','',                                       'times_per_day',0,'times',JSON_ARRAY(),                                                'label','第23天起，停药')
        ),
        'critical_reminders', JSON_ARRAY(
            '每次用前必须充分摇匀成乳白色',
            '严禁擅自停药，必须按阶梯逐步减量',
            '减量节奏严格按照天数执行'
        )
    )
);

-- 3.3 玻璃酸钠滴眼液（海露）— 人工泪液，3个月，干涩可加滴
INSERT INTO medications (
    user_id, name, brand, dosage, usage_type, frequency,
    reminder_times, treatment_phase, start_date, end_date,
    eyes, single_use, preservative_free, package_type, package_note,
    category, action, interval_minutes_between, drop_order_priority,
    can_extra_dose, extra_dose_trigger, special_instructions
) VALUES (
    @uid,
    '玻璃酸钠滴眼液', '海露', '1滴/眼', 4, '每日4次；干涩时可额外加滴，坚持3个月',
    JSON_ARRAY('08:10','12:40','17:10','21:40'),
    2, @surgery_date, DATE_ADD(@surgery_date, INTERVAL 90 DAY),
    'both', 0, 1,
    'bottle_pump', '瓶装泵压，不含防腐剂',
    'artificial_tears', '人工泪液，缓解干眼',
    5, 3,
    1, '感到干涩、异物感时可额外加滴',
    JSON_ARRAY(
        '每日至少4次，干涩时可随时加滴',
        '不含防腐剂，开盖后按说明期限使用'
    )
);

-- 3.4 小牛血去蛋白提取物滴眼液（速高捷）
INSERT INTO medications (
    user_id, name, brand, dosage, usage_type, frequency,
    reminder_times, treatment_phase, start_date, end_date,
    eyes, single_use, preservative_free, package_type, package_note,
    category, action, interval_minutes_between, drop_order_priority,
    special_instructions
) VALUES (
    @uid,
    '小牛血去蛋白提取物滴眼液', '速高捷', '1-2滴/眼', 4, '双眼，每日4次，用完即停',
    JSON_ARRAY('08:15','12:45','17:15','21:45'),
    2, @surgery_date, DATE_ADD(@surgery_date, INTERVAL 13 DAY),
    'both', 1, 1,
    'single_use_vial', '单支一次性包装，不含防腐剂',
    'cornea_repair', '促进角膜上皮修复',
    5, 4,
    JSON_ARRAY(
        '每次新开一支，滴完双眼即丢弃',
        '剩余药液不可保存至下次使用',
        '与左氧氟沙星同为单支包装，注意区分'
    )
);

-- ======================================================================
-- 4. 复查时间表 5 个节点（独立表）
-- ======================================================================
INSERT INTO recheck_schedules (user_id, surgery_id, node_name, scheduled_date, reminder_date, remind_before, days_after_surgery, notes, priority)
VALUES
(@uid, @surgery_id, '术后1周',  DATE_ADD(@surgery_date,INTERVAL 7 DAY),  DATE_ADD(@surgery_date,INTERVAL 5 DAY),  2, 7,  '首次复查，看角膜恢复情况，复诊卡扫码预约', 'high'),
(@uid, @surgery_id, '术后1月',  DATE_ADD(@surgery_date,INTERVAL 31 DAY), DATE_ADD(@surgery_date,INTERVAL 28 DAY), 3, 31, '评估视力稳定度',                                   'high'),
(@uid, @surgery_id, '术后3月',  DATE_ADD(@surgery_date,INTERVAL 92 DAY), DATE_ADD(@surgery_date,INTERVAL 87 DAY), 5, 92, '中期评估',                                        'medium'),
(@uid, @surgery_id, '术后半年', '2027-02-28',                              '2027-02-21',                                7, 184,'长期稳定性',                                      'medium'),
(@uid, @surgery_id, '术后1年',  '2027-08-28',                              '2027-08-21',                                7, 365,'年度复查',                                        'low');

-- ======================================================================
-- 5. 每日任务：预生成 5 个复查提醒任务
-- ======================================================================
INSERT INTO daily_tasks (user_id, title, description, deadline, status, task_type, recheck_date, priority)
SELECT
    @uid,
    CONCAT('复查提醒：', node_name, '（', DATE_FORMAT(scheduled_date,'%m月%d日'),'）'),
    CONCAT(notes, '。紧急电话：0359-2222326'),
    CONCAT(reminder_date, ' 09:00:00'),
    0,
    'recheck',
    scheduled_date,
    priority
FROM recheck_schedules WHERE user_id = @uid;

-- ======================================================================
-- 6. 眼部档案 medical_record + parsed_advice（供 TabooService 动态读取）
-- ======================================================================
INSERT INTO medical_records (user_id, record_type, original_text, rehab_cycle, parsed_result, parsed_at, status)
VALUES (
    @uid, 3,
    '全飞秒SMILE术后眼部健康档案，建档日期 2026-08-29（术后第1天），手术日期 2026-08-28 运城眼科医院。',
    365,
    JSON_OBJECT(
        'rehab_cycle', 365,
        'diet_taboos', JSON_ARRAY('辣椒','花椒','生姜','大蒜','白酒','啤酒','红酒','香烟','电子烟'),
        'exercise_limit', '术后1个月内避免剧烈运动、用力憋气、提重物、揉眼',
        'recheck_time', '术后1周/1月/3月/半年/1年，共5次复查',
        'medications', JSON_ARRAY(
            JSON_OBJECT('name','左氧氟沙星滴眼液（康小清）','dosage','1-2滴/眼','time','每日4次','duration','7天停药'),
            JSON_OBJECT('name','氟米龙滴眼液（氟美童0.1%）','dosage','1滴/眼','time','阶梯减量 4-3-2-1','duration','22天停药'),
            JSON_OBJECT('name','玻璃酸钠滴眼液（海露）','dosage','1滴/眼','time','每日4次，可加滴','duration','3个月'),
            JSON_OBJECT('name','小牛血去蛋白提取物滴眼液（速高捷）','dosage','1-2滴/眼','time','每日4次','duration','用完即停')
        ),
        'advices', JSON_ARRAY(
            JSON_OBJECT('type','diet',       'content','饮食多摄入维生素A、C、叶黄素：胡萝卜、南瓜、菠菜、蓝莓等',           'priority',2),
            JSON_OBJECT('type','eye',        'content','洗脸用湿毛巾擦脸，洗头去理发店仰洗，严禁眼睛进水',                 'priority',1),
            JSON_OBJECT('type','eye',        'content','严禁揉眼睛（可能导致角膜瓣移位）',                                  'priority',1),
            JSON_OBJECT('type','medication', 'content','不同药水之间至少间隔5分钟，滴药前洗手，瓶口不碰眼睛，滴后闭眼1分钟',  'priority',1),
            JSON_OBJECT('type','rest',       'content','看手机30分钟休息5分钟，多闭眼休息',                                 'priority',2),
            JSON_OBJECT('type','recheck',    'content','9月4日首次复查，提前扫码复诊卡预约，紧急电话0359-2222326',           'priority',1)
        )
    ),
    NOW(),
    'completed'
);
SET @mr_id = LAST_INSERT_ID();

-- parsed_advice 明细
INSERT INTO parsed_advice (record_id, advice_type, content, priority) VALUES
(@mr_id, 'diet',     '辛辣刺激食物禁食：辣椒、花椒、生姜、大蒜、胡椒、芥末、咖喱',          1),
(@mr_id, 'diet',     '烟酒全程禁止：香烟/电子烟、白酒/啤酒/红酒/黄酒',                    1),
(@mr_id, 'eye',      '严禁揉眼睛（可能导致角膜瓣移位）',                                    1),
(@mr_id, 'eye',      '眼睛严禁进水：洗脸用湿毛巾擦，洗头去理发店仰洗',                      1),
(@mr_id, 'eye',      '术后1个月内不戴普通框架平光镜（防压迫），防蓝光镜等1月复查后再考虑',  2),
(@mr_id, 'activity', '禁止用力憋气、提重物、剧烈运动',                                      1),
(@mr_id, 'activity', '出门戴太阳镜防紫外线防风沙',                                          2),
(@mr_id, 'hygiene',  '枕巾勤换保持清洁，睡觉枕头稍垫高减轻眼部充血',                        2),
(@mr_id, 'recheck',  '紧急情况立即联系医院 0359-2222326',                                   1);

SELECT '眼部康复档案导入完成！' AS message,
       @uid          AS user_id,
       @surgery_id   AS surgery_id,
       @surgery_date AS surgery_date,
       @mr_id        AS medical_record_id;
