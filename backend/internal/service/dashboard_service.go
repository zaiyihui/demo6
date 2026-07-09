package service

import (
	"context"
	"encoding/json"
	"fmt"
	"sync"
	"time"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"

	"github.com/go-redis/redis/v8"
)

// DashboardService 仪表盘聚合服务
type DashboardService struct {
	userRepo        *repository.UserRepository
	medicationRepo  *repository.MedicationRepository
	taskRepo        *repository.TaskRepository
	progressRepo    *repository.ProgressRepository
	medicalRepo     *repository.MedicalRepository
	redis           *redis.Client
}

// NewDashboardService 创建仪表盘服务
func NewDashboardService(
	userRepo *repository.UserRepository,
	medicationRepo *repository.MedicationRepository,
	taskRepo *repository.TaskRepository,
	progressRepo *repository.ProgressRepository,
	medicalRepo *repository.MedicalRepository,
	redis *redis.Client,
) *DashboardService {
	return &DashboardService{
		userRepo:        userRepo,
		medicationRepo:  medicationRepo,
		taskRepo:        taskRepo,
		progressRepo:    progressRepo,
		medicalRepo:     medicalRepo,
		redis:           redis,
	}
}

// GetDashboard 获取首页仪表盘数据
func (s *DashboardService) GetDashboard(userID int64) (*model.DashboardResponse, error) {
	if s.redis != nil {
		ctx := context.Background()
		cacheKey := fmt.Sprintf("dashboard:%d", userID)
		cached, err := s.redis.Get(ctx, cacheKey).Result()
		if err == nil {
			var dashboard model.DashboardResponse
			if json.Unmarshal([]byte(cached), &dashboard) == nil {
				return &dashboard, nil
			}
		}

		dashboard, err := s.fetchDashboardData(userID)
		if err != nil {
			return nil, err
		}

		data, _ := json.Marshal(dashboard)
		s.redis.Set(ctx, cacheKey, data, 5*time.Minute)

		return dashboard, nil
	}

	return s.fetchDashboardData(userID)
}

// fetchDashboardData 从数据库获取仪表盘数据
func (s *DashboardService) fetchDashboardData(userID int64) (*model.DashboardResponse, error) {
	var wg sync.WaitGroup
	var mu sync.Mutex

	dashboard := &model.DashboardResponse{}
	errors := make([]error, 0)

	wg.Add(1)
	go func() {
		defer wg.Done()
		user, err := s.userRepo.GetByID(userID)
		if err == nil {
			mu.Lock()
			dashboard.User = user.ToResponse()
			mu.Unlock()
		} else {
			mu.Lock()
			errors = append(errors, fmt.Errorf("获取用户信息失败: %w", err))
			mu.Unlock()
		}
	}()

	wg.Add(1)
	go func() {
		defer wg.Done()
		todayInfo, err := s.getTodayMedications(userID)
		if err == nil {
			mu.Lock()
			dashboard.TodayMedications = todayInfo
			mu.Unlock()
		} else {
			mu.Lock()
			errors = append(errors, fmt.Errorf("获取今日用药失败: %w", err))
			mu.Unlock()
		}
	}()

	wg.Add(1)
	go func() {
		defer wg.Done()
		taskInfo, err := s.getTaskInfo(userID)
		if err == nil {
			mu.Lock()
			dashboard.Tasks = taskInfo
			mu.Unlock()
		} else {
			mu.Lock()
			errors = append(errors, fmt.Errorf("获取任务列表失败: %w", err))
			mu.Unlock()
		}
	}()

	wg.Add(1)
	go func() {
		defer wg.Done()
		progress, err := s.getProgress(userID)
		if err == nil {
			mu.Lock()
			dashboard.Progress = progress
			mu.Unlock()
		} else {
			mu.Lock()
			errors = append(errors, fmt.Errorf("获取康复进度失败: %w", err))
			mu.Unlock()
		}
	}()

	wg.Add(1)
	go func() {
		defer wg.Done()
		record, err := s.getLatestMedicalRecord(userID)
		if err == nil {
			mu.Lock()
			dashboard.MedicalRecord = record
			mu.Unlock()
		} else {
			mu.Lock()
			errors = append(errors, fmt.Errorf("获取医嘱记录失败: %w", err))
			mu.Unlock()
		}
	}()

	wg.Wait()

	if len(errors) > 0 && dashboard.User == nil {
		return nil, errors[0]
	}

	return dashboard, nil
}

// getTodayMedications 获取今日用药信息
func (s *DashboardService) getTodayMedications(userID int64) (*model.TodayMedicationInfo, error) {
	medications, err := s.medicationRepo.GetByUserID(userID)
	if err != nil {
		return nil, err
	}

	logs, err := s.medicationRepo.GetTodayLogs(userID)
	if err != nil {
		return nil, err
	}

	takenMap := make(map[int64]bool)
	for _, log := range logs {
		takenMap[log.MedicationID] = true
	}

	today := time.Now()
	responses := make([]*model.MedicationResponse, 0)
	for _, m := range medications {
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

	return &model.TodayMedicationInfo{
		List:           responses,
		CompletedCount: completedCount,
		TotalCount:     len(responses),
	}, nil
}

// getTaskInfo 获取任务信息
func (s *DashboardService) getTaskInfo(userID int64) (*model.TaskInfo, error) {
	tasks, err := s.taskRepo.GetByUserID(userID)
	if err != nil {
		return nil, err
	}

	responses := make([]*model.TaskResponse, len(tasks))
	completedCount := 0
	for i, t := range tasks {
		responses[i] = t.ToResponse()
		if t.Status == model.TaskStatusCompleted {
			completedCount++
		}
	}

	return &model.TaskInfo{
		List:           responses,
		CompletedCount: completedCount,
		TotalCount:     len(tasks),
	}, nil
}

// getProgress 获取康复进度
func (s *DashboardService) getProgress(userID int64) (*model.ProgressResponse, error) {
	progress, err := s.progressRepo.GetOrCreate(userID)
	if err != nil {
		return nil, err
	}

	if progress.TotalDays > 0 {
		progress.ProgressPercentage = float64(progress.CompletedDays) / float64(progress.TotalDays) * 100
	}

	return progress.ToResponse(), nil
}

// getLatestMedicalRecord 获取最新医嘱记录
func (s *DashboardService) getLatestMedicalRecord(userID int64) (*model.MedicalRecordInfo, error) {
	records, _, err := s.medicalRepo.GetByUserID(userID, 1, 1)
	if err != nil {
		return nil, err
	}

	if len(records) == 0 {
		return nil, nil
	}

	record := records[0]
	info := &model.MedicalRecordInfo{
		ID:           record.ID,
		RecordType:   record.RecordType,
		FileURL:      record.FileURL,
		OriginalText: record.OriginalText,
		RehabCycle:   record.RehabCycle,
		Status:       record.Status,
		CreatedAt:    record.CreatedAt.Format(time.RFC3339),
	}

	if record.ParsedResult != "" {
		var parsed model.ParsedResultData
		if json.Unmarshal([]byte(record.ParsedResult), &parsed) == nil {
			info.ParsedResult = &parsed
		}
	}

	return info, nil
}

// ClearCache 清除仪表盘缓存
func (s *DashboardService) ClearCache(userID int64) {
	if s.redis == nil {
		return
	}
	ctx := context.Background()
	cacheKey := fmt.Sprintf("dashboard:%d", userID)
	s.redis.Del(ctx, cacheKey)
}