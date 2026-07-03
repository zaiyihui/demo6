package model

import (
	"time"
)

// TaskStatus 任务状态
type TaskStatus int

const (
	TaskStatusPending   TaskStatus = 0 // 待完成
	TaskStatusCompleted TaskStatus = 1 // 已完成
)

// DailyTask 每日任务表
type DailyTask struct {
	ID           int64      `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID       int64      `gorm:"index;not null" json:"user_id"`
	Title        string     `gorm:"size:200;not null" json:"title"`
	Description  string     `gorm:"type:text" json:"description"`
	Deadline     time.Time  `gorm:"index" json:"deadline"`
	Status       TaskStatus `gorm:"type:tinyint;default:0" json:"status"`
	CompletedAt  *time.Time `json:"completed_at"`
	MedicationID int64      `gorm:"index" json:"medication_id"`
	CreatedAt    time.Time  `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt    time.Time  `gorm:"autoUpdateTime" json:"updated_at"`
}

// TableName 指定表名
func (DailyTask) TableName() string {
	return "daily_tasks"
}

// TaskResponse 任务响应结构
type TaskResponse struct {
	ID           int64      `json:"id"`
	UserID       int64      `json:"user_id"`
	Title        string     `json:"title"`
	Description  string     `json:"description"`
	Deadline     time.Time  `json:"deadline"`
	Status       TaskStatus `json:"status"`
	CompletedAt  *time.Time `json:"completed_at"`
	IsOverdue    bool       `json:"is_overdue"`
	MedicationID int64      `json:"medication_id"`
}

// ToResponse 转换为响应结构
func (t *DailyTask) ToResponse() *TaskResponse {
	isOverdue := false
	if t.Status == TaskStatusPending && time.Now().After(t.Deadline) {
		isOverdue = true
	}
	return &TaskResponse{
		ID:           t.ID,
		UserID:       t.UserID,
		Title:        t.Title,
		Description:  t.Description,
		Deadline:     t.Deadline,
		Status:       t.Status,
		CompletedAt:  t.CompletedAt,
		IsOverdue:    isOverdue,
		MedicationID: t.MedicationID,
	}
}
