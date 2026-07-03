package model

import (
	"time"
)

// SurgeryRecord 手术记录表
type SurgeryRecord struct {
	ID          int64     `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID     int64     `gorm:"index;not null" json:"user_id"`
	SurgeryType string   `gorm:"size:50" json:"surgery_type"` // 手术类型
	SurgeryDate time.Time `json:"surgery_date"`                 // 手术日期
	Hospital    string   `gorm:"size:100" json:"hospital"`     // 医院名称
	Doctor      string   `gorm:"size:50" json:"doctor"`        // 主刀医生
	Notes       string   `gorm:"type:text" json:"notes"`       // 备注
	Status      int      `gorm:"type:int;default:1" json:"status"` // 状态
	CreatedAt   time.Time `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt   time.Time `gorm:"autoUpdateTime" json:"updated_at"`
}

// TableName 指定表名
func (SurgeryRecord) TableName() string {
	return "surgery_records"
}

// SurgeryRecordResponse 手术记录响应结构
type SurgeryRecordResponse struct {
	ID          int64     `json:"id"`
	UserID     int64     `json:"user_id"`
	SurgeryType string   `json:"surgery_type"`
	SurgeryDate string   `json:"surgery_date"`
	Hospital    string   `json:"hospital"`
	Doctor      string   `json:"doctor"`
	Notes       string   `json:"notes"`
	Status      int      `json:"status"`
	CreatedAt   time.Time `json:"created_at"`
}

// ToResponse 转换为响应结构
func (s *SurgeryRecord) ToResponse() *SurgeryRecordResponse {
	return &SurgeryRecordResponse{
		ID:          s.ID,
		UserID:     s.UserID,
		SurgeryType: s.SurgeryType,
		SurgeryDate: s.SurgeryDate.Format("2006-01-02"),
		Hospital:    s.Hospital,
		Doctor:      s.Doctor,
		Notes:       s.Notes,
		Status:      s.Status,
		CreatedAt:   s.CreatedAt,
	}
}
