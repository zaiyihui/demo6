package model

import (
	"time"
)

type BackupRecord struct {
	ID         uint      `gorm:"primaryKey"`
	UserID     uint      `gorm:"not null;index"`
	Filename   string    `gorm:"not null"`
	Size       int64     `gorm:"not null"`
	Status     string    `gorm:"not null;default:'completed'"`
	BackupType string    `gorm:"not null;default:'manual'"`
	CreatedAt  time.Time `gorm:"autoCreateTime"`
}

type BackupRequest struct {
	UserID uint `json:"user_id"`
}

type BackupResponse struct {
	ID         uint      `json:"id"`
	Filename   string    `json:"filename"`
	Size       int64     `json:"size"`
	Status     string    `json:"status"`
	BackupType string    `json:"backup_type"`
	CreatedAt  time.Time `json:"created_at"`
}

type BackupListResponse struct {
	Records []BackupResponse `json:"records"`
	Total   int64            `json:"total"`
}