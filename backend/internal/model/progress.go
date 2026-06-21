package model

import (
	"time"
)

// RehabilitationProgress 康复进度表
type RehabilitationProgress struct {
	ID                 int64     `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID             int64     `gorm:"uniqueIndex;not null" json:"user_id"`
	TotalDays          int       `gorm:"default:0" json:"total_days"`     // 总康复天数
	CompletedDays      int       `gorm:"default:0" json:"completed_days"` // 已完成天数
	ProgressPercentage float64   `gorm:"type:decimal(5,2);default:0" json:"progress_percentage"`
	CurrentPhase       string    `gorm:"size:50" json:"current_phase"` // 当前阶段
	UpdatedAt          time.Time `gorm:"autoUpdateTime" json:"updated_at"`
}

// TableName 指定表名
func (RehabilitationProgress) TableName() string {
	return "rehabilitation_progress"
}

// ProgressResponse 进度响应结构
type ProgressResponse struct {
	UserID        int64   `json:"user_id"`
	TotalDays     int     `json:"total_days"`
	CompletedDays int     `json:"completed_days"`
	Percentage    float64 `json:"percentage"`
	CurrentPhase  string  `json:"current_phase"`
}

// ToResponse 转换为响应结构
func (p *RehabilitationProgress) ToResponse() *ProgressResponse {
	return &ProgressResponse{
		UserID:        p.UserID,
		TotalDays:     p.TotalDays,
		CompletedDays: p.CompletedDays,
		Percentage:    p.ProgressPercentage,
		CurrentPhase:  p.CurrentPhase,
	}
}
