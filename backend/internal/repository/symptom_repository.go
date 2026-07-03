package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// SymptomRepository 症状记录仓储
type SymptomRepository struct {
	db *gorm.DB
}

// NewSymptomRepository 创建症状记录仓储
func NewSymptomRepository(db *gorm.DB) *SymptomRepository {
	return &SymptomRepository{db: db}
}

// Create 创建症状记录
func (r *SymptomRepository) Create(record *model.SymptomRecord) error {
	return r.db.Create(record).Error
}

// GetByID 根据ID获取症状记录
func (r *SymptomRepository) GetByID(id int64) (*model.SymptomRecord, error) {
	var record model.SymptomRecord
	if err := r.db.First(&record, id).Error; err != nil {
		return nil, err
	}
	return &record, nil
}

// GetByUserID 根据用户ID获取症状记录列表
func (r *SymptomRepository) GetByUserID(userID int64) ([]*model.SymptomRecord, error) {
	var records []*model.SymptomRecord
	if err := r.db.Where("user_id = ?", userID).Order("occurred_at DESC").Find(&records).Error; err != nil {
		return nil, err
	}
	return records, nil
}

// Update 更新症状记录
func (r *SymptomRepository) Update(record *model.SymptomRecord) error {
	return r.db.Save(record).Error
}

// Delete 删除症状记录
func (r *SymptomRepository) Delete(id int64) error {
	return r.db.Delete(&model.SymptomRecord{}, id).Error
}