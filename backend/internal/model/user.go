package model

import (
	"time"
)

// UserMode 用户模式枚举
type UserMode int

const (
	ModeStandard UserMode = iota // 标准版
	ModeElder                    // 长辈模式
)

// UserType 用户类型枚举
type UserType int

const (
	UserTypeNormal UserType = iota // 普通用户
	UserTypeTest                   // 内测账号
	UserTypeDemo                   // 公开内测账号
)

// User 用户表
type User struct {
	ID           int64     `gorm:"primaryKey;autoIncrement" json:"id"`
	Phone        *string   `gorm:"size:20;uniqueIndex" json:"phone"`
	PasswordHash string    `gorm:"size:255" json:"-"` // 不返回给前端
	Nickname     string    `gorm:"size:50" json:"nickname"`
	AvatarURL    string    `gorm:"size:255" json:"avatar_url"`
	Mode         UserMode  `gorm:"type:tinyint;default:0" json:"mode"` // 0=标准版, 1=长辈模式
	Type         UserType  `gorm:"type:tinyint;default:0" json:"type"` // 0=普通用户, 1=内测账号, 2=公开内测账号
	CreatedAt    time.Time `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt    time.Time `gorm:"autoUpdateTime" json:"updated_at"`
}

// TableName 指定表名
func (User) TableName() string {
	return "users"
}

// UserResponse 用户响应结构(脱敏)
type UserResponse struct {
	ID        int64     `json:"id"`
	Phone     string    `json:"phone"`
	Nickname  string    `json:"nickname"`
	AvatarURL string    `json:"avatar_url"`
	Mode      UserMode  `json:"mode"`
	Type      UserType  `json:"type"`
	CreatedAt time.Time `json:"created_at"`
}

// ToResponse 转换为响应结构
func (u *User) ToResponse() *UserResponse {
	phone := ""
	if u.Phone != nil {
		phone = *u.Phone
	}
	return &UserResponse{
		ID:        u.ID,
		Phone:     phone,
		Nickname:  u.Nickname,
		AvatarURL: u.AvatarURL,
		Mode:      u.Mode,
		Type:      u.Type,
		CreatedAt: u.CreatedAt,
	}
}
