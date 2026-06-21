package model

import (
	"time"
)

// SMSCode 短信验证码表
type SMSCode struct {
	ID        int64     `gorm:"primaryKey;autoIncrement" json:"id"`
	Phone     string    `gorm:"size:20;index;not null" json:"phone"`
	Code      string    `gorm:"size:10;not null" json:"code"`
	ExpiredAt time.Time `gorm:"not null" json:"expired_at"`
	CreatedAt time.Time `gorm:"autoCreateTime" json:"created_at"`
}

// TableName 指定表名
func (SMSCode) TableName() string {
	return "sms_codes"
}

// IsExpired 检查验证码是否过期
func (s *SMSCode) IsExpired() bool {
	return time.Now().After(s.ExpiredAt)
}
