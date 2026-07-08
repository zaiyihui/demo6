package model

import (
	"time"
)

// SymptomRecord 症状记录表
type SymptomRecord struct {
	ID          int64     `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID      int64     `gorm:"index;not null" json:"user_id"`
	Symptom     string    `gorm:"size:100;not null" json:"symptom"`           // 症状名称
	Description string    `gorm:"type:text" json:"description"`                // 症状描述
	Severity    string    `gorm:"size:20;default:'mild'" json:"severity"`      // mild, moderate, severe
	BodyPart    string    `gorm:"size:50" json:"body_part"`                    // 身体部位
	OccurredAt  time.Time `json:"occurred_at"`                                 // 发生时间
	CreatedAt   time.Time `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt   time.Time `gorm:"autoUpdateTime" json:"updated_at"`
}

// TableName 指定表名
func (SymptomRecord) TableName() string {
	return "symptom_records"
}

// SymptomRecordResponse 症状记录响应结构
type SymptomRecordResponse struct {
	ID          int64     `json:"id"`
	UserID      int64     `json:"user_id"`
	Symptom     string    `json:"symptom"`
	Description string    `json:"description"`
	Severity    string    `json:"severity"`
	BodyPart    string    `json:"body_part"`
	OccurredAt  string    `json:"occurred_at"`
	CreatedAt   time.Time `json:"created_at"`
}

// ToResponse 转换为响应结构
func (s *SymptomRecord) ToResponse() *SymptomRecordResponse {
	return &SymptomRecordResponse{
		ID:          s.ID,
		UserID:      s.UserID,
		Symptom:     s.Symptom,
		Description: s.Description,
		Severity:    s.Severity,
		BodyPart:    s.BodyPart,
		OccurredAt:  s.OccurredAt.Format(time.RFC3339),
		CreatedAt:   s.CreatedAt,
	}
}

// SymptomStats 症状统计数据
type SymptomStats struct {
	TotalCount    int                    `json:"total_count"`
	Recent7Days   int                    `json:"recent_7_days"`
	Recent30Days  int                    `json:"recent_30_days"`
	SeverityStats map[string]int         `json:"severity_stats"`
	SymptomCounts map[string]int         `json:"symptom_counts"`
	TrendData     []SymptomTrendItem     `json:"trend_data"`
	BodyPartStats map[string]int         `json:"body_part_stats"`
}

// SymptomTrendItem 症状趋势数据项
type SymptomTrendItem struct {
	Date   string `json:"date"`
	Count  int    `json:"count"`
	Level  int    `json:"level"`
}