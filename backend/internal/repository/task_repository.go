package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// TaskRepository 任务Repository
type TaskRepository struct {
	db *gorm.DB
}

// NewTaskRepository 创建任务Repository
func NewTaskRepository(db *gorm.DB) *TaskRepository {
	return &TaskRepository{db: db}
}

// Create 创建任务
func (r *TaskRepository) Create(task *model.DailyTask) error {
	return r.db.Create(task).Error
}

// GetByID 根据ID获取任务
func (r *TaskRepository) GetByID(id int64) (*model.DailyTask, error) {
	var task model.DailyTask
	if err := r.db.First(&task, id).Error; err != nil {
		return nil, err
	}
	return &task, nil
}

// GetByUserID 获取用户的所有任务
func (r *TaskRepository) GetByUserID(userID int64) ([]*model.DailyTask, error) {
	var tasks []*model.DailyTask
	if err := r.db.Where("user_id = ?", userID).
		Order("deadline ASC").
		Find(&tasks).Error; err != nil {
		return nil, err
	}
	return tasks, nil
}

// GetPendingByUserID 获取用户待完成的任务
func (r *TaskRepository) GetPendingByUserID(userID int64) ([]*model.DailyTask, error) {
	var tasks []*model.DailyTask
	if err := r.db.Where("user_id = ? AND status = ?", userID, model.TaskStatusPending).
		Order("deadline ASC").
		Find(&tasks).Error; err != nil {
		return nil, err
	}
	return tasks, nil
}

// Update 更新任务
func (r *TaskRepository) Update(task *model.DailyTask) error {
	return r.db.Save(task).Error
}

// Delete 删除任务
func (r *TaskRepository) Delete(id int64) error {
	return r.db.Delete(&model.DailyTask{}, id).Error
}
