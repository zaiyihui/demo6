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
	Dosage        string              `gorm:"size:50" json:"dosage"`                   // 剂量，如"100mg"
	UsageType     MedicationUsageType `gorm:"type:tinyint;not null" json:"usage_type"` // 1=口服, 2=滴耳, 3=外用
	Frequency     string              `gorm:"size:100" json:"frequency"`               // 服用频率，如"每日一次"
	ReminderTimes string              `gorm:"type:text" json:"reminder_times"`         // JSON数组，如["08:00", "20:00"]
	VideoURL      string              `gorm:"size:500" json:"video_url"`               // 外用药教学视频URL
	TreatmentPhase TreatmentPhase     `gorm:"type:tinyint;default:2" json:"treatment_phase"` // 治疗阶段
	StartDate     time.Time           `gorm:"type:date" json:"start_date"`
	EndDate       time.Time           `gorm:"type:date" json:"end_date"`
	CreatedAt     time.Time           `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt     time.Time           `gorm:"autoUpdateTime" json:"updated_at"`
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
	Dosage         string              `json:"dosage"`
	UsageType      MedicationUsageType `json:"usage_type"`
	Frequency      string              `json:"frequency"`
	ReminderTimes  []string            `json:"reminder_times"`
	VideoURL       string              `json:"video_url"`
	HasVideo       bool                `json:"has_video"` // 是否有教学视频
	TreatmentPhase TreatmentPhase      `json:"treatment_phase"` // 治疗阶段
	TreatmentPhaseName string          `json:"treatment_phase_name"` // 治疗阶段名称
	StartDate      time.Time           `json:"start_date"`
	EndDate        time.Time           `json:"end_date"`
	Taken          bool                `json:"taken"` // 今日是否已服用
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
		ID:                m.ID,
		UserID:            m.UserID,
		Name:              m.Name,
		Dosage:            m.Dosage,
		UsageType:         m.UsageType,
		Frequency:         m.Frequency,
		ReminderTimes:     m.GetReminderTimes(),
		VideoURL:          m.VideoURL,
		HasVideo:          m.VideoURL != "" && m.UsageType != UsageTypeOral,
		TreatmentPhase:    m.TreatmentPhase,
		TreatmentPhaseName: m.GetTreatmentPhaseName(),
		StartDate:         m.StartDate,
		EndDate:           m.EndDate,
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
