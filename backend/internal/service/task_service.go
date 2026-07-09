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

// TaskService 任务服务
type TaskService struct {
	taskRepo *repository.TaskRepository
	redis    *redis.Client
}

// NewTaskService 创建任务服务
func NewTaskService(taskRepo *repository.TaskRepository, redis *redis.Client) *TaskService {
	return &TaskService{
		taskRepo: taskRepo,
		redis:    redis,
	}
}

// CreateTaskRequest 创建任务请求
type CreateTaskRequest struct {
	Title        string `json:"title" binding:"required"`
	Description  string `json:"description"`
	Deadline     string `json:"deadline" binding:"required"`
	MedicationID int64  `json:"medication_id"`
}

// Create 创建任务
func (s *TaskService) Create(userID int64, req *CreateTaskRequest) (*model.DailyTask, error) {
	deadline, err := time.Parse(time.RFC3339, req.Deadline)
	if err != nil {
		return nil, errors.New("截止时间格式错误")
	}

	task := &model.DailyTask{
		UserID:       userID,
		Title:        req.Title,
		Description:  req.Description,
		Deadline:     deadline,
		Status:       model.TaskStatusPending,
		MedicationID: req.MedicationID,
	}

	if err := s.taskRepo.Create(task); err != nil {
		return nil, fmt.Errorf("创建任务失败: %w", err)
	}

	s.clearCache(userID)
	return task, nil
}

// GetList 获取任务列表
func (s *TaskService) GetList(userID int64) ([]*model.TaskResponse, error) {
	if s.redis != nil {
		ctx := context.Background()
		cacheKey := fmt.Sprintf("tasks:%d", userID)
		cached, err := s.redis.Get(ctx, cacheKey).Result()
		if err == nil {
			var tasks []*model.TaskResponse
			if json.Unmarshal([]byte(cached), &tasks) == nil {
				return tasks, nil
			}
		}

		dbTasks, err := s.taskRepo.GetByUserID(userID)
		if err != nil {
			return nil, fmt.Errorf("获取任务列表失败: %w", err)
		}

		tasks := make([]*model.TaskResponse, len(dbTasks))
		for i, t := range dbTasks {
			tasks[i] = t.ToResponse()
		}

		data, _ := json.Marshal(tasks)
		s.redis.Set(ctx, cacheKey, data, 2*time.Minute)

		return tasks, nil
	}

	dbTasks, err := s.taskRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取任务列表失败: %w", err)
	}

	tasks := make([]*model.TaskResponse, len(dbTasks))
	for i, t := range dbTasks {
		tasks[i] = t.ToResponse()
	}

	return tasks, nil
}

// UpdateTaskRequest 更新任务请求
type UpdateTaskRequest struct {
	Title        string `json:"title"`
	Description  string `json:"description"`
	Deadline     string `json:"deadline"`
	Status       int    `json:"status"`
	MedicationID int64  `json:"medication_id"`
}

// Update 更新任务
func (s *TaskService) Update(userID, taskID int64, req *UpdateTaskRequest) error {
	task, err := s.taskRepo.GetByID(taskID)
	if err != nil {
		return errors.New("任务不存在")
	}
	if task.UserID != userID {
		return errors.New("无权操作此任务")
	}

	if req.Title != "" {
		task.Title = req.Title
	}
	if req.Description != "" {
		task.Description = req.Description
	}
	if req.Deadline != "" {
		if deadline, err := time.Parse(time.RFC3339, req.Deadline); err == nil {
			task.Deadline = deadline
		}
	}
	if req.Status >= 0 {
		task.Status = model.TaskStatus(req.Status)
	}
	if req.MedicationID != 0 {
		task.MedicationID = req.MedicationID
	}

	if err := s.taskRepo.Update(task); err != nil {
		return fmt.Errorf("更新任务失败: %w", err)
	}

	s.clearCache(userID)
	return nil
}

// Delete 删除任务
func (s *TaskService) Delete(userID, taskID int64) error {
	task, err := s.taskRepo.GetByID(taskID)
	if err != nil {
		return errors.New("任务不存在")
	}
	if task.UserID != userID {
		return errors.New("无权操作此任务")
	}

	if err := s.taskRepo.Delete(taskID); err != nil {
		return fmt.Errorf("删除任务失败: %w", err)
	}

	s.clearCache(userID)
	return nil
}

// Complete 完成任务
func (s *TaskService) Complete(userID, taskID int64) error {
	task, err := s.taskRepo.GetByID(taskID)
	if err != nil {
		return errors.New("任务不存在")
	}
	if task.UserID != userID {
		return errors.New("无权操作此任务")
	}

	now := time.Now()
	task.Status = model.TaskStatusCompleted
	task.CompletedAt = &now

	if err := s.taskRepo.Update(task); err != nil {
		return fmt.Errorf("完成任务失败: %w", err)
	}

	s.clearCache(userID)
	return nil
}

// clearCache 清除缓存
func (s *TaskService) clearCache(userID int64) {
	if s.redis == nil {
		return
	}
	ctx := context.Background()
	cacheKey := fmt.Sprintf("tasks:%d", userID)
	s.redis.Del(ctx, cacheKey)
}
