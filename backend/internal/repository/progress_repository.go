package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// ProgressRepository 康复进度Repository
type ProgressRepository struct {
	db *gorm.DB
}

// NewProgressRepository 创建进度Repository
func NewProgressRepository(db *gorm.DB) *ProgressRepository {
	return &ProgressRepository{db: db}
}

// GetByUserID 获取用户康复进度
func (r *ProgressRepository) GetByUserID(userID int64) (*model.RehabilitationProgress, error) {
	var progress model.RehabilitationProgress
	if err := r.db.Where("user_id = ?", userID).First(&progress).Error; err != nil {
		return nil, err
	}
	return &progress, nil
}

// Create 创建康复进度记录
func (r *ProgressRepository) Create(progress *model.RehabilitationProgress) error {
	return r.db.Create(progress).Error
}

// Update 更新康复进度
func (r *ProgressRepository) Update(progress *model.RehabilitationProgress) error {
	return r.db.Save(progress).Error
}

// GetOrCreate 获取或创建康复进度
func (r *ProgressRepository) GetOrCreate(userID int64) (*model.RehabilitationProgress, error) {
	progress, err := r.GetByUserID(userID)
	if err == gorm.ErrRecordNotFound {
		progress = &model.RehabilitationProgress{
			UserID:        userID,
			TotalDays:     30, // 默认30天
			CompletedDays: 0,
			CurrentPhase:  "第一阶段",
		}
		if err := r.Create(progress); err != nil {
			return nil, err
		}
	}
	return progress, err
}
