package service

import (
	"errors"
	"fmt"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
)

// UserService 用户服务
type UserService struct {
	userRepo *repository.UserRepository
}

// NewUserService 创建用户服务
func NewUserService(userRepo *repository.UserRepository) *UserService {
	return &UserService{userRepo: userRepo}
}

// GetProfile 获取用户资料
func (s *UserService) GetProfile(userID int64) (*model.UserResponse, error) {
	user, err := s.userRepo.GetByID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取用户资料失败: %w", err)
	}
	return user.ToResponse(), nil
}

// UpdateProfileRequest 更新资料请求
type UpdateProfileRequest struct {
	Nickname  string `json:"nickname"`
	AvatarURL string `json:"avatar_url"`
}

// UpdateProfile 更新用户资料
func (s *UserService) UpdateProfile(userID int64, req *UpdateProfileRequest) error {
	user, err := s.userRepo.GetByID(userID)
	if err != nil {
		return fmt.Errorf("获取用户失败: %w", err)
	}

	if req.Nickname != "" {
		user.Nickname = req.Nickname
	}
	if req.AvatarURL != "" {
		user.AvatarURL = req.AvatarURL
	}

	return s.userRepo.Update(user)
}

// SwitchModeRequest 切换模式请求
type SwitchModeRequest struct {
	Mode int `json:"mode" binding:"required,oneof=0 1"`
}

// SwitchMode 切换模式
func (s *UserService) SwitchMode(userID int64, mode int) error {
	if mode != 0 && mode != 1 {
		return errors.New("无效的模式值")
	}
	return s.userRepo.UpdateMode(userID, model.UserMode(mode))
}
