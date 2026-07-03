package service

import (
	"errors"
	"fmt"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
)

// FamilyService 亲友服务
type FamilyService struct {
	familyRepo   *repository.FamilyRepository
	userRepo     *repository.UserRepository
	progressRepo *repository.ProgressRepository
}

// NewFamilyService 创建亲友服务
func NewFamilyService(familyRepo *repository.FamilyRepository, userRepo *repository.UserRepository, progressRepo *repository.ProgressRepository) *FamilyService {
	return &FamilyService{
		familyRepo:   familyRepo,
		userRepo:     userRepo,
		progressRepo: progressRepo,
	}
}

// GetList 获取亲友列表
func (s *FamilyService) GetList(userID int64) ([]*model.FamilyMemberResponse, error) {
	bindings, err := s.familyRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取亲友列表失败: %w", err)
	}

	members := make([]*model.FamilyMemberResponse, len(bindings))
	for i, b := range bindings {
		// 获取家人的用户信息
		familyUser, _ := s.userRepo.GetByID(b.FamilyID)
		members[i] = b.ToResponse(familyUser)
	}

	return members, nil
}

// AddFamilyRequest 添加亲友请求
type AddFamilyRequest struct {
	Phone    string `json:"phone" binding:"required"`
	Relation string `json:"relation" binding:"required"`
}

// Add 添加亲友
func (s *FamilyService) Add(userID int64, req *AddFamilyRequest) error {
	// 查找被绑定的用户
	familyUser, err := s.userRepo.GetByPhone(req.Phone)
	if err != nil {
		return errors.New("该手机号未注册")
	}

	// 不能绑定自己
	if familyUser.ID == userID {
		return errors.New("不能绑定自己")
	}

	// 检查是否已绑定
	exists, err := s.familyRepo.IsExists(userID, familyUser.ID)
	if err != nil {
		return fmt.Errorf("检查绑定失败: %w", err)
	}
	if exists {
		return errors.New("该用户已在绑定列表中")
	}

	binding := &model.FamilyBinding{
		UserID:   userID,
		FamilyID: familyUser.ID,
		Relation: model.FamilyRelation(req.Relation),
	}

	if err := s.familyRepo.Create(binding); err != nil {
		return fmt.Errorf("添加亲友失败: %w", err)
	}

	return nil
}

// Remove 移除亲友
func (s *FamilyService) Remove(userID, bindingID int64) error {
	binding, err := s.familyRepo.GetByID(bindingID)
	if err != nil {
		return errors.New("绑定记录不存在")
	}
	if binding.UserID != userID {
		return errors.New("无权操作此绑定")
	}

	return s.familyRepo.Delete(bindingID)
}

// GetFamilyProgress 获取家人的康复进度（验证绑定关系）
func (s *FamilyService) GetFamilyProgress(userID, familyID int64) (*model.ProgressResponse, error) {
	exists, err := s.familyRepo.IsExists(userID, familyID)
	if err != nil {
		return nil, fmt.Errorf("检查绑定关系失败: %w", err)
	}
	if !exists {
		return nil, errors.New("无权查看此用户的康复进度")
	}

	progress, err := s.progressRepo.GetOrCreate(familyID)
	if err != nil {
		return nil, fmt.Errorf("获取康复进度失败: %w", err)
	}

	if progress.TotalDays > 0 {
		progress.ProgressPercentage = float64(progress.CompletedDays) / float64(progress.TotalDays) * 100
	}

	return progress.ToResponse(), nil
}
