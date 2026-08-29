package model

import (
	"encoding/json"
	"time"
)

// MedicationUsageType 药品使用类型
type MedicationUsageType int

const (
	UsageTypeOral     MedicationUsageType = iota + 1 // 口服
	UsageTypeEarDrops                                // 滴耳
	UsageTypeTopical                                 // 外用
	UsageTypeEyeDrops                                // 滴眼
)

// TreatmentPhase 治疗阶段
type TreatmentPhase int

const (
	PhasePreoperative    TreatmentPhase = iota + 1 // 术前准备
	PhasePostoperative   TreatmentPhase = iota + 1 // 术后恢复
	PhaseRehabilitation  TreatmentPhase = iota + 1 // 康复训练
	PhaseMaintenance     TreatmentPhase = iota + 1 // 维持治疗
)

// Medication 用药记录表
type Medication struct {
	ID            int64               `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID        int64               `gorm:"index;not null" json:"user_id"`
	Name          string              `gorm:"size:100;not null" json:"name"`
	Brand         string              `gorm:"size:100" json:"brand"`                       // 商品名
	Dosage        string              `gorm:"size:50" json:"dosage"`                        // 剂量，如"100mg"
	UsageType     MedicationUsageType `gorm:"type:tinyint;not null" json:"usage_type"`      // 1=口服, 2=滴耳, 3=外用, 4=滴眼
	Frequency     string              `gorm:"size:100" json:"frequency"`                    // 服用频率，如"每日一次"
	ReminderTimes string              `gorm:"type:text" json:"reminder_times"`               // JSON数组，如["08:00", "20:00"]
	VideoURL      string              `gorm:"size:500" json:"video_url"`                     // 教学视频URL
	TreatmentPhase TreatmentPhase     `gorm:"type:tinyint;default:2" json:"treatment_phase"` // 治疗阶段
	StartDate     time.Time           `gorm:"type:date" json:"start_date"`
	EndDate       time.Time           `gorm:"type:date" json:"end_date"`
	// 滴眼扩展字段
	Eyes                    string `gorm:"size:10" json:"eyes"`                       // left/right/both
	SingleUse               bool   `gorm:"default:false" json:"single_use"`           // 单支一次性包装
	PreservativeFree        bool   `gorm:"default:false" json:"preservative_free"`    // 不含防腐剂
	PackageType             string `gorm:"size:30" json:"package_type"`               // single_use_vial/bottle_pump/bottle_suspension/bottle_normal
	PackageNote             string `gorm:"size:255" json:"package_note"`              // 包装说明
	Category                string `gorm:"size:50" json:"category"`                   // antibiotic/steroid/artificial_tears/cornea_repair
	Action                  string `gorm:"size:255" json:"action"`                    // 药理作用
	IntervalBetweenDrugs    int    `gorm:"default:5" json:"interval_minutes_between_drugs"` // 不同药物间隔分钟
	DropOrderPriority       int    `gorm:"default:0" json:"drop_order_priority"`      // 滴眼顺序优先级
	CanExtraDose            bool   `gorm:"default:false" json:"can_extra_dose"`       // 允许按需加滴
	ExtraDoseTrigger        string `gorm:"size:255" json:"extra_dose_trigger"`        // 加滴触发条件
	SpecialInstructions     string `gorm:"type:text" json:"special_instructions"`     // JSON数组，特殊说明
	// 阶梯减量规则
	TaperRule               string `gorm:"type:text" json:"taper_rule"`               // JSON，阶梯减量配置
	CreatedAt     time.Time           `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt     time.Time           `gorm:"autoUpdateTime" json:"updated_at"`
}

// TaperStep 阶梯减量步骤
type TaperStep struct {
	Step        int      `json:"step"`
	DayStart    int      `json:"day_start"`
	DayEnd      int      `json:"day_end"`
	DateStart   string   `json:"date_start"`
	DateEnd     string   `json:"date_end"`
	TimesPerDay int      `json:"times_per_day"`
	Times       []string `json:"times"`
	Label       string   `json:"label"`
}

// TaperRule 阶梯减量规则
type TaperRule struct {
	Enabled           bool        `json:"enabled"`
	Type              string      `json:"type"`
	Steps             []TaperStep `json:"steps"`
	CriticalReminders []string    `json:"critical_reminders"`
}

// GetStepForDay 根据术后天数获取当前阶梯步骤（day_end=999 表示无限延续）
func (r *TaperRule) GetStepForDay(dayAfterSurgery int) *TaperStep {
	if r == nil {
		return nil
	}
	for i := range r.Steps {
		s := &r.Steps[i]
		if dayAfterSurgery >= s.DayStart && dayAfterSurgery <= s.DayEnd {
			return s
		}
	}
	return nil
}

// GetSpecialInstructions 获取特殊说明
func (m *Medication) GetSpecialInstructions() []string {
	var items []string
	if m.SpecialInstructions == "" {
		return items
	}
	json.Unmarshal([]byte(m.SpecialInstructions), &items)
	return items
}

// SetSpecialInstructions 设置特殊说明
func (m *Medication) SetSpecialInstructions(items []string) {
	if len(items) == 0 {
		m.SpecialInstructions = ""
		return
	}
	data, _ := json.Marshal(items)
	m.SpecialInstructions = string(data)
}

// GetTaperRule 获取阶梯减量规则
func (m *Medication) GetTaperRule() *TaperRule {
	if m.TaperRule == "" {
		return nil
	}
	var rule TaperRule
	if err := json.Unmarshal([]byte(m.TaperRule), &rule); err != nil {
		return nil
	}
	return &rule
}

// SetTaperRule 设置阶梯减量规则
func (m *Medication) SetTaperRule(rule *TaperRule) {
	if rule == nil {
		m.TaperRule = ""
		return
	}
	data, _ := json.Marshal(rule)
	m.TaperRule = string(data)
}

// TableName 指定表名
func (Medication) TableName() string {
	return "medications"
}

// GetReminderTimes 获取提醒时间列表
func (m *Medication) GetReminderTimes() []string {
	var times []string
	json.Unmarshal([]byte(m.ReminderTimes), &times)
	return times
}

// SetReminderTimes 设置提醒时间列表
func (m *Medication) SetReminderTimes(times []string) {
	data, _ := json.Marshal(times)
	m.ReminderTimes = string(data)
}

// MedicationResponse 用药响应结构
type MedicationResponse struct {
	ID             int64               `json:"id"`
	UserID         int64               `json:"user_id"`
	Name           string              `json:"name"`
	Brand          string              `json:"brand"`
	Dosage         string              `json:"dosage"`
	UsageType      MedicationUsageType `json:"usage_type"`
	Frequency      string              `json:"frequency"`
	ReminderTimes  []string            `json:"reminder_times"`
	VideoURL       string              `json:"video_url"`
	HasVideo       bool                `json:"has_video"`
	TreatmentPhase TreatmentPhase      `json:"treatment_phase"`
	TreatmentPhaseName string          `json:"treatment_phase_name"`
	StartDate      time.Time           `json:"start_date"`
	EndDate        time.Time           `json:"end_date"`
	Taken          bool                `json:"taken"`
	// 滴眼扩展
	Eyes                string   `json:"eyes"`
	SingleUse           bool     `json:"single_use"`
	PreservativeFree    bool     `json:"preservative_free"`
	PackageType         string   `json:"package_type"`
	PackageNote         string   `json:"package_note"`
	Category            string   `json:"category"`
	Action              string   `json:"action"`
	IntervalBetweenDrugs int    `json:"interval_minutes_between_drugs"`
	DropOrderPriority   int      `json:"drop_order_priority"`
	CanExtraDose        bool     `json:"can_extra_dose"`
	ExtraDoseTrigger    string   `json:"extra_dose_trigger"`
	SpecialInstructions []string `json:"special_instructions"`
	TaperRule           *TaperRule `json:"taper_rule"`
}

// GetUsageTypeName 获取使用类型名称
func (m *Medication) GetUsageTypeName() string {
	switch m.UsageType {
	case UsageTypeOral:
		return "口服"
	case UsageTypeEarDrops:
		return "滴耳"
	case UsageTypeTopical:
		return "外用"
	case UsageTypeEyeDrops:
		return "滴眼"
	default:
		return "口服"
	}
}

// GetTreatmentPhaseName 获取治疗阶段名称
func (m *Medication) GetTreatmentPhaseName() string {
	switch m.TreatmentPhase {
	case PhasePreoperative:
		return "术前准备"
	case PhasePostoperative:
		return "术后恢复"
	case PhaseRehabilitation:
		return "康复训练"
	case PhaseMaintenance:
		return "维持治疗"
	default:
		return "术后恢复"
	}
}

// ToResponse 转换为响应结构
func (m *Medication) ToResponse() *MedicationResponse {
	return &MedicationResponse{
		ID:                  m.ID,
		UserID:              m.UserID,
		Name:                m.Name,
		Brand:               m.Brand,
		Dosage:              m.Dosage,
		UsageType:           m.UsageType,
		Frequency:           m.Frequency,
		ReminderTimes:       m.GetReminderTimes(),
		VideoURL:            m.VideoURL,
		HasVideo:            m.VideoURL != "" && m.UsageType != UsageTypeOral,
		TreatmentPhase:      m.TreatmentPhase,
		TreatmentPhaseName:  m.GetTreatmentPhaseName(),
		StartDate:           m.StartDate,
		EndDate:             m.EndDate,
		Eyes:                m.Eyes,
		SingleUse:           m.SingleUse,
		PreservativeFree:    m.PreservativeFree,
		PackageType:         m.PackageType,
		PackageNote:         m.PackageNote,
		Category:            m.Category,
		Action:              m.Action,
		IntervalBetweenDrugs: m.IntervalBetweenDrugs,
		DropOrderPriority:   m.DropOrderPriority,
		CanExtraDose:        m.CanExtraDose,
		ExtraDoseTrigger:    m.ExtraDoseTrigger,
		SpecialInstructions: m.GetSpecialInstructions(),
		TaperRule:           m.GetTaperRule(),
	}
}

// MedicationLog 用药记录表
type MedicationLog struct {
	ID           int64     `gorm:"primaryKey;autoIncrement" json:"id"`
	MedicationID int64     `gorm:"index;not null" json:"medication_id"`
	UserID       int64     `gorm:"index;not null" json:"user_id"`
	TakenAt      time.Time `gorm:"not null" json:"taken_at"`
	Status       int       `gorm:"type:tinyint;default:0" json:"status"` // 0=未服用, 1=已服用, 2=跳过
	CreatedAt    time.Time `gorm:"autoCreateTime" json:"created_at"`
}

// TableName 指定表名
func (MedicationLog) TableName() string {
	return "medication_logs"
}
