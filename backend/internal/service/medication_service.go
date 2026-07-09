package service

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"

	"github.com/go-redis/redis/v8"
)

// MedicationService 用药服务
type MedicationService struct {
	medicationRepo *repository.MedicationRepository
	redis          *redis.Client
}

// NewMedicationService 创建用药服务
func NewMedicationService(medicationRepo *repository.MedicationRepository, redis *redis.Client) *MedicationService {
	return &MedicationService{
		medicationRepo: medicationRepo,
		redis:          redis,
	}
}

// CreateMedicationRequest 创建药品请求
type CreateMedicationRequest struct {
	Name            string   `json:"name" binding:"required"`
	Dosage          string   `json:"dosage"`
	UsageType       int      `json:"usage_type" binding:"required,oneof=1 2 3"`
	Frequency       string   `json:"frequency"`
	ReminderTimes   []string `json:"reminder_times"`
	VideoURL        string   `json:"video_url"`
	TreatmentPhase  int      `json:"treatment_phase"`
	StartDate       string   `json:"start_date"`
	EndDate         string   `json:"end_date"`
}

// Create 创建药品
func (s *MedicationService) Create(userID int64, req *CreateMedicationRequest) (*model.Medication, error) {
	medication := &model.Medication{
		UserID:         userID,
		Name:           req.Name,
		Dosage:         req.Dosage,
		UsageType:      model.MedicationUsageType(req.UsageType),
		Frequency:      req.Frequency,
		VideoURL:       req.VideoURL,
		TreatmentPhase: model.TreatmentPhase(req.TreatmentPhase),
	}
	if medication.TreatmentPhase == 0 {
		medication.TreatmentPhase = model.PhasePostoperative
	}
	medication.SetReminderTimes(req.ReminderTimes)

	// 解析日期
	if req.StartDate != "" {
		if t, err := time.Parse("2006-01-02", req.StartDate); err == nil {
			medication.StartDate = t
		}
	}
	if req.EndDate != "" {
		if t, err := time.Parse("2006-01-02", req.EndDate); err == nil {
			medication.EndDate = t
		}
	}

	if err := s.medicationRepo.Create(medication); err != nil {
		return nil, fmt.Errorf("创建药品失败: %w", err)
	}

	// 清除缓存
	s.clearCache(userID)

	return medication, nil
}

// GetList 获取药品列表
func (s *MedicationService) GetList(userID int64) ([]*model.MedicationResponse, error) {
	if s.redis != nil {
		ctx := context.Background()
		cacheKey := fmt.Sprintf("medications:%d", userID)
		cached, err := s.redis.Get(ctx, cacheKey).Result()
		if err == nil {
			var medications []*model.MedicationResponse
			if json.Unmarshal([]byte(cached), &medications) == nil {
				return medications, nil
			}
		}

		dbMedications, err := s.medicationRepo.GetByUserID(userID)
		if err != nil {
			return nil, fmt.Errorf("获取药品列表失败: %w", err)
		}

		medications := make([]*model.MedicationResponse, len(dbMedications))
		for i, m := range dbMedications {
			medications[i] = m.ToResponse()
		}

		data, _ := json.Marshal(medications)
		s.redis.Set(ctx, cacheKey, data, 5*time.Minute)

		return medications, nil
	}

	dbMedications, err := s.medicationRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取药品列表失败: %w", err)
	}

	medications := make([]*model.MedicationResponse, len(dbMedications))
	for i, m := range dbMedications {
		medications[i] = m.ToResponse()
	}

	return medications, nil
}

// UpdateMedicationRequest 更新药品请求
type UpdateMedicationRequest struct {
	Name            string   `json:"name"`
	Dosage          string   `json:"dosage"`
	UsageType       int      `json:"usage_type"`
	Frequency       string   `json:"frequency"`
	ReminderTimes   []string `json:"reminder_times"`
	VideoURL        string   `json:"video_url"`
	TreatmentPhase  int      `json:"treatment_phase"`
	StartDate       string   `json:"start_date"`
	EndDate         string   `json:"end_date"`
}

// Update 更新药品
func (s *MedicationService) Update(userID, medicationID int64, req *UpdateMedicationRequest) error {
	medication, err := s.medicationRepo.GetByID(medicationID)
	if err != nil {
		return errors.New("药品不存在")
	}
	if medication.UserID != userID {
		return errors.New("无权操作此药品")
	}

	if req.Name != "" {
		medication.Name = req.Name
	}
	if req.Dosage != "" {
		medication.Dosage = req.Dosage
	}
	if req.UsageType > 0 {
		medication.UsageType = model.MedicationUsageType(req.UsageType)
	}
	if req.Frequency != "" {
		medication.Frequency = req.Frequency
	}
	if len(req.ReminderTimes) > 0 {
		medication.SetReminderTimes(req.ReminderTimes)
	}
	if req.VideoURL != "" {
		medication.VideoURL = req.VideoURL
	}
	if req.TreatmentPhase > 0 {
		medication.TreatmentPhase = model.TreatmentPhase(req.TreatmentPhase)
	}
	if req.StartDate != "" {
		if t, err := time.Parse("2006-01-02", req.StartDate); err == nil {
			medication.StartDate = t
		}
	}
	if req.EndDate != "" {
		if t, err := time.Parse("2006-01-02", req.EndDate); err == nil {
			medication.EndDate = t
		}
	}

	if err := s.medicationRepo.Update(medication); err != nil {
		return fmt.Errorf("更新药品失败: %w", err)
	}

	s.clearCache(userID)
	return nil
}

// Delete 删除药品
func (s *MedicationService) Delete(userID, medicationID int64) error {
	medication, err := s.medicationRepo.GetByID(medicationID)
	if err != nil {
		return errors.New("药品不存在")
	}
	if medication.UserID != userID {
		return errors.New("无权操作此药品")
	}

	if err := s.medicationRepo.Delete(medicationID); err != nil {
		return fmt.Errorf("删除药品失败: %w", err)
	}

	s.clearCache(userID)
	return nil
}

// Take 标记已服用
func (s *MedicationService) Take(userID, medicationID int64) error {
	medication, err := s.medicationRepo.GetByID(medicationID)
	if err != nil {
		return errors.New("药品不存在")
	}
	if medication.UserID != userID {
		return errors.New("无权操作此药品")
	}

	log := &model.MedicationLog{
		MedicationID: medicationID,
		UserID:       userID,
		TakenAt:      time.Now(),
		Status:       1, // 已服用
	}

	if err := s.medicationRepo.CreateLog(log); err != nil {
		return fmt.Errorf("记录用药失败: %w", err)
	}

	return nil
}

// TodayMedicationResponse 今日用药响应
type TodayMedicationResponse struct {
	List           []*model.MedicationResponse `json:"list"`
	CompletedCount int                         `json:"completed_count"`
	TotalCount     int                         `json:"total_count"`
}

// GetToday 获取今日用药计划
func (s *MedicationService) GetToday(userID int64) (*TodayMedicationResponse, error) {
	// 获取所有药品
	medications, err := s.medicationRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取药品列表失败: %w", err)
	}

	// 获取今日用药记录
	logs, err := s.medicationRepo.GetTodayLogs(userID)
	if err != nil {
		return nil, fmt.Errorf("获取用药记录失败: %w", err)
	}

	// 创建已服用映射
	takenMap := make(map[int64]bool)
	for _, log := range logs {
		takenMap[log.MedicationID] = true
	}

	// 过滤今日药品(开始日期<=今天<=结束日期)
	today := time.Now()
	responses := make([]*model.MedicationResponse, 0)
	for _, m := range medications {
		// 如果没有设置日期，默认显示
		show := true
		if !m.StartDate.IsZero() && m.StartDate.After(today) {
			show = false
		}
		if !m.EndDate.IsZero() && m.EndDate.Before(today) {
			show = false
		}
		if show {
			resp := m.ToResponse()
			resp.Taken = takenMap[m.ID]
			responses = append(responses, resp)
		}
	}

	completedCount := 0
	for _, resp := range responses {
		if takenMap[resp.ID] {
			completedCount++
		}
	}

	return &TodayMedicationResponse{
		List:           responses,
		CompletedCount: completedCount,
		TotalCount:     len(responses),
	}, nil
}

// clearCache 清除缓存
func (s *MedicationService) clearCache(userID int64) {
	if s.redis == nil {
		return
	}
	ctx := context.Background()
	cacheKey := fmt.Sprintf("medications:%d", userID)
	s.redis.Del(ctx, cacheKey)
}
