package service

import (
	"fmt"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
)

// ProgressService 康复进度服务
type ProgressService struct {
	progressRepo *repository.ProgressRepository
}

// NewProgressService 创建进度服务
func NewProgressService(progressRepo *repository.ProgressRepository) *ProgressService {
	return &ProgressService{progressRepo: progressRepo}
}

// Get 获取康复进度
func (s *ProgressService) Get(userID int64) (*model.ProgressResponse, error) {
	progress, err := s.progressRepo.GetOrCreate(userID)
	if err != nil {
		return nil, fmt.Errorf("获取康复进度失败: %w", err)
	}

	// 计算百分比
	if progress.TotalDays > 0 {
		progress.ProgressPercentage = float64(progress.CompletedDays) / float64(progress.TotalDays) * 100
	}

	return progress.ToResponse(), nil
}

// UpdateProgressRequest 更新进度请求
type UpdateProgressRequest struct {
	CompletedDays int    `json:"completed_days"`
	TotalDays     int    `json:"total_days"`
	CurrentPhase  string `json:"current_phase"`
}

// Update 更新康复进度
func (s *ProgressService) Update(userID int64, req *UpdateProgressRequest) error {
	progress, err := s.progressRepo.GetOrCreate(userID)
	if err != nil {
		return fmt.Errorf("获取康复进度失败: %w", err)
	}

	if req.CompletedDays >= 0 {
		progress.CompletedDays = req.CompletedDays
	}
	if req.TotalDays > 0 {
		progress.TotalDays = req.TotalDays
	}
	if req.CurrentPhase != "" {
		progress.CurrentPhase = req.CurrentPhase
	}

	// 计算百分比
	if progress.TotalDays > 0 {
		progress.ProgressPercentage = float64(progress.CompletedDays) / float64(progress.TotalDays) * 100
	}

	if err := s.progressRepo.Update(progress); err != nil {
		return fmt.Errorf("更新康复进度失败: %w", err)
	}

	return nil
}
