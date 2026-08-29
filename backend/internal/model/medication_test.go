package model

import (
	"encoding/json"
	"testing"
	"time"
)

// ---------- 用药类型名称 ----------

func TestGetUsageTypeName(t *testing.T) {
	cases := map[MedicationUsageType]string{
		UsageTypeOral:     "口服",
		UsageTypeEarDrops: "滴耳",
		UsageTypeTopical:  "外用",
		UsageTypeEyeDrops: "滴眼",
		0:                 "口服", // 默认
		99:                "口服", // 未知
	}
	for ut, want := range cases {
		m := &Medication{UsageType: ut}
		if got := m.GetUsageTypeName(); got != want {
			t.Errorf("GetUsageTypeName(%d) = %q, want %q", ut, got, want)
		}
	}
}

// ---------- 特殊说明 JSON 序列化 ----------

func TestSpecialInstructionsRoundTrip(t *testing.T) {
	m := &Medication{}
	if got := m.GetSpecialInstructions(); len(got) != 0 {
		t.Errorf("空字段应返回空切片, got %v", got)
	}

	want := []string{"每次新开一支，滴完双眼即丢弃", "瓶口不可接触眼睛"}
	m.SetSpecialInstructions(want)
	got := m.GetSpecialInstructions()
	if len(got) != len(want) {
		t.Fatalf("序列化后长度不符: got %d, want %d", len(got), len(want))
	}
	for i := range want {
		if got[i] != want[i] {
			t.Errorf("第%d项不符: got %q, want %q", i, got[i], want[i])
		}
	}
}

func TestSetSpecialInstructionsEmpty(t *testing.T) {
	m := &Medication{}
	m.SetSpecialInstructions(nil)
	if m.SpecialInstructions != "" {
		t.Errorf("传 nil 后字段应为空串, got %q", m.SpecialInstructions)
	}
}

// ---------- 阶梯减量规则 ----------

func buildTaperRule() *TaperRule {
	return &TaperRule{
		Enabled: true,
		Type:    "step_down",
		Steps: []TaperStep{
			{Step: 1, DayStart: 1, DayEnd: 7, TimesPerDay: 4, Times: []string{"08:05", "12:35", "17:05", "21:35"}, Label: "第1-7天"},
			{Step: 2, DayStart: 8, DayEnd: 12, TimesPerDay: 3, Times: []string{"08:05", "14:05", "21:35"}, Label: "第8-12天"},
			{Step: 3, DayStart: 13, DayEnd: 17, TimesPerDay: 2, Times: []string{"08:05", "21:35"}, Label: "第13-17天"},
			{Step: 4, DayStart: 18, DayEnd: 22, TimesPerDay: 1, Times: []string{"08:05"}, Label: "第18-22天"},
			{Step: 5, DayStart: 23, DayEnd: 999, TimesPerDay: 0, Times: []string{}, Label: "停药"},
		},
		CriticalReminders: []string{"每次用前必须充分摇匀成乳白色", "严禁擅自停药"},
	}
}

func TestTaperRuleGetStepForDay(t *testing.T) {
	rule := buildTaperRule()
	cases := map[int]int{ // 术后天数 -> 期望每日次数
		1:   4,
		7:   4,
		8:   3,
		12:  3,
		13:  2,
		17:  2,
		18:  1,
		22:  1,
		23:  0,
		100: 0,
	}
	for day, want := range cases {
		step := rule.GetStepForDay(day)
		got := 0
		if step != nil {
			got = step.TimesPerDay
		}
		if got != want {
			t.Errorf("第%d天期望 %d 次/日, got %d", day, want, got)
		}
	}
}

func TestTaperRuleGetStepForDayBoundary(t *testing.T) {
	rule := buildTaperRule()
	// 边界检查：第7天属于第1阶梯（day_end=7），第8天属于第2阶梯（day_start=8）
	if s := rule.GetStepForDay(7); s == nil || s.Step != 1 {
		t.Errorf("第7天应属于阶梯1, got %+v", s)
	}
	if s := rule.GetStepForDay(8); s == nil || s.Step != 2 {
		t.Errorf("第8天应属于阶梯2, got %+v", s)
	}
}

func TestTaperRuleRoundTrip(t *testing.T) {
	m := &Medication{}
	if m.GetTaperRule() != nil {
		t.Error("空字段应返回 nil")
	}

	want := buildTaperRule()
	m.SetTaperRule(want)
	got := m.GetTaperRule()
	if got == nil {
		t.Fatal("GetTaperRule 不应返回 nil")
	}
	if !got.Enabled || got.Type != want.Type || len(got.Steps) != len(want.Steps) {
		t.Errorf("往返序列化不一致: %+v", got)
	}
	if got.Steps[1].TimesPerDay != 3 || got.Steps[1].Label != "第8-12天" {
		t.Errorf("阶梯2数据不符: %+v", got.Steps[1])
	}
}

func TestSetTaperRuleNil(t *testing.T) {
	m := &Medication{}
	m.SetTaperRule(nil)
	if m.TaperRule != "" {
		t.Errorf("传 nil 后字段应为空串, got %q", m.TaperRule)
	}
}

// ---------- ToResponse 映射 ----------

func TestToResponse(t *testing.T) {
	start := time.Date(2026, 8, 28, 0, 0, 0, 0, time.UTC)
	end := time.Date(2026, 9, 18, 0, 0, 0, 0, time.UTC)
	m := &Medication{
		ID:                   1,
		UserID:               1,
		Name:                 "氟米龙滴眼液",
		Brand:                "氟美童 0.1%",
		Dosage:               "1滴/眼",
		UsageType:            UsageTypeEyeDrops,
		Frequency:            "阶梯减量",
		Eyes:                 "both",
		SingleUse:            false,
		PreservativeFree:     false,
		PackageType:          "bottle_suspension",
		Category:             "steroid",
		IntervalBetweenDrugs: 5,
		DropOrderPriority:    2,
		StartDate:            start,
		EndDate:              end,
	}
	m.SetReminderTimes([]string{"08:05", "21:35"})
	m.SetSpecialInstructions([]string{"用前摇匀"})
	m.SetTaperRule(buildTaperRule())

	resp := m.ToResponse()
	if resp.Name != m.Name || resp.Brand != m.Brand {
		t.Errorf("基础字段映射失败: %+v", resp)
	}
	if resp.HasVideo {
		t.Error("VideoURL 为空时 HasVideo 应为 false")
	}
	if len(resp.ReminderTimes) != 2 {
		t.Errorf("ReminderTimes 映射失败: %v", resp.ReminderTimes)
	}
	if len(resp.SpecialInstructions) != 1 || resp.SpecialInstructions[0] != "用前摇匀" {
		t.Errorf("SpecialInstructions 映射失败: %v", resp.SpecialInstructions)
	}
	if resp.TaperRule == nil || len(resp.TaperRule.Steps) != 5 {
		t.Errorf("TaperRule 映射失败: %+v", resp.TaperRule)
	}
}

func TestToResponseJSONSerialization(t *testing.T) {
	m := &Medication{
		ID:        2,
		UserID:    1,
		Name:      "左氧氟沙星滴眼液",
		UsageType: UsageTypeEyeDrops,
		SingleUse: true,
	}
	resp := m.ToResponse()
	data, err := json.Marshal(resp)
	if err != nil {
		t.Fatalf("响应序列化失败: %v", err)
	}
	var back map[string]interface{}
	if err := json.Unmarshal(data, &back); err != nil {
		t.Fatalf("响应反序列化失败: %v", err)
	}
	// 前端依赖的关键 JSON 键必须存在
	requiredKeys := []string{
		"name", "brand", "usage_type", "reminder_times", "eyes",
		"single_use", "preservative_free", "package_type", "category",
		"interval_minutes_between_drugs", "drop_order_priority",
		"can_extra_dose", "special_instructions", "taper_rule",
	}
	for _, k := range requiredKeys {
		if _, ok := back[k]; !ok {
			t.Errorf("响应缺少前端依赖的键: %s", k)
		}
	}
}
