package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// SurgeryRepository 手术记录仓储
type SurgeryRepository struct {
	db *gorm.DB
}

// NewSurgeryRepository 创建手术记录仓储
func NewSurgeryRepository(db *gorm.DB) *SurgeryRepository {
	return &SurgeryRepository{db: db}
}

// Create 创建手术记录
func (r *SurgeryRepository) Create(record *model.SurgeryRecord) error {
	return r.db.Create(record).Error
}

// GetByID 根据ID获取手术记录
func (r *SurgeryRepository) GetByID(id int64) (*model.SurgeryRecord, error) {
	var record model.SurgeryRecord
	if err := r.db.First(&record, id).Error; err != nil {
		return nil, err
	}
	return &record, nil
}

// GetByUserID 根据用户ID获取手术记录列表
func (r *SurgeryRepository) GetByUserID(userID int64) ([]*model.SurgeryRecord, error) {
	var records []*model.SurgeryRecord
	if err := r.db.Where("user_id = ?", userID).Order("surgery_date DESC").Find(&records).Error; err != nil {
		return nil, err
	}
	return records, nil
}

// Update 更新手术记录
func (r *SurgeryRepository) Update(record *model.SurgeryRecord) error {
	return r.db.Save(record).Error
}

// Delete 删除手术记录
func (r *SurgeryRepository) Delete(id int64) error {
	return r.db.Delete(&model.SurgeryRecord{}, id).Error
}
