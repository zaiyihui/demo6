package model

import (
	"encoding/json"
	"time"
)

// RecordType 医嘱记录类型
type RecordType int

const (
	RecordTypeImage RecordType = iota + 1 // 图片
	RecordTypePDF                         // PDF
	RecordTypeVoice                       // 语音
)

// MedicalRecord 医嘱记录表
type MedicalRecord struct {
	ID           int64      `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID       int64      `gorm:"index;not null" json:"user_id"`
	RecordType   RecordType `gorm:"type:tinyint;not null" json:"record_type"`
	FileURL      string     `gorm:"size:500" json:"file_url"`
	OriginalText string     `gorm:"type:text" json:"original_text"`        // 原始文本/OCR识别结果
	ParsedResult string     `gorm:"type:json" json:"parsed_result"`        // AI解析结果JSON
	RehabCycle   int        `gorm:"default:0" json:"rehab_cycle"`          // 康复周期(天)
	ParsedAt     *time.Time `json:"parsed_at"`                             // 解析时间
	Status       string     `gorm:"size:20;default:pending" json:"status"` // pending/processing/completed
	CreatedAt    time.Time  `gorm:"autoCreateTime" json:"created_at"`
}

// TableName 指定表名
func (MedicalRecord) TableName() string {
	return "medical_records"
}

// ParsedAdvice 解析后的医嘱详情表
type ParsedAdvice struct {
	ID         int64     `gorm:"primaryKey;autoIncrement" json:"id"`
	RecordID   int64     `gorm:"index;not null" json:"record_id"`
	AdviceType string    `gorm:"size:20;not null" json:"advice_type"` // diet/exercise/medication/recheck
	Content    string    `gorm:"type:text;not null" json:"content"`
	Priority   int       `gorm:"type:int;default:2" json:"priority"` // 1=高, 2=中, 3=低
	CreatedAt  time.Time `gorm:"autoCreateTime" json:"created_at"`
}

// TableName 指定表名
func (ParsedAdvice) TableName() string {
	return "parsed_advice"
}

// ParsedResultData 解析结果数据结构
type ParsedResultData struct {
	RehabCycle    int              `json:"rehab_cycle"`    // 康复周期
	DietTaboos    []string         `json:"diet_taboos"`    // 饮食禁忌
	Medications   []MedicationItem `json:"medications"`    // 每日用药清单
	ExerciseLimit string           `json:"exercise_limit"` // 运动限制
	RecheckTime   string           `json:"recheck_time"`   // 复查时间
	Advices       []AdviceItem     `json:"advices"`        // 核心提醒
}

// MedicationItem 药品项
type MedicationItem struct {
	Name     string `json:"name"`
	Dosage   string `json:"dosage"`
	Time     string `json:"time"`
	Duration string `json:"duration"`
}

// AdviceItem 核心提醒项
type AdviceItem struct {
	Type     string `json:"type"` // diet/exercise/medication/recheck
	Content  string `json:"content"`
	Priority int    `json:"priority"`
}

// MedicalRecordResponse 医嘱记录响应结构
type MedicalRecordResponse struct {
	ID           int64             `json:"id"`
	UserID       int64             `json:"user_id"`
	RecordType   RecordType        `json:"record_type"`
	FileURL      string            `json:"file_url"`
	OriginalText string            `json:"original_text"`
	ParsedResult *ParsedResultData `json:"parsed_result,omitempty"`
	RehabCycle   int               `json:"rehab_cycle"`
	Status       string            `json:"status"`
	ParsedAt     *time.Time        `json:"parsed_at"`
	CreatedAt    time.Time         `json:"created_at"`
}

// ToResponse 转换为响应结构
func (m *MedicalRecord) ToResponse() *MedicalRecordResponse {
	resp := &MedicalRecordResponse{
		ID:           m.ID,
		UserID:       m.UserID,
		RecordType:   m.RecordType,
		FileURL:      m.FileURL,
		OriginalText: m.OriginalText,
		RehabCycle:   m.RehabCycle,
		Status:       m.Status,
		ParsedAt:     m.ParsedAt,
		CreatedAt:    m.CreatedAt,
	}

	if m.ParsedResult != "" {
		var parsed ParsedResultData
		if err := json.Unmarshal([]byte(m.ParsedResult), &parsed); err == nil {
			resp.ParsedResult = &parsed
		}
	}

	return resp
}
