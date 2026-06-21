package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// MedicationRepository 用药Repository
type MedicationRepository struct {
	db *gorm.DB
}

// NewMedicationRepository 创建用药Repository
func NewMedicationRepository(db *gorm.DB) *MedicationRepository {
	return &MedicationRepository{db: db}
}

// Create 创建药品
func (r *MedicationRepository) Create(medication *model.Medication) error {
	return r.db.Create(medication).Error
}

// GetByID 根据ID获取药品
func (r *MedicationRepository) GetByID(id int64) (*model.Medication, error) {
	var medication model.Medication
	if err := r.db.First(&medication, id).Error; err != nil {
		return nil, err
	}
	return &medication, nil
}

// GetByUserID 获取用户的所有药品
func (r *MedicationRepository) GetByUserID(userID int64) ([]*model.Medication, error) {
	var medications []*model.Medication
	if err := r.db.Where("user_id = ?", userID).
		Order("created_at DESC").
		Find(&medications).Error; err != nil {
		return nil, err
	}
	return medications, nil
}

// Update 更新药品
func (r *MedicationRepository) Update(medication *model.Medication) error {
	return r.db.Save(medication).Error
}

// Delete 删除药品
func (r *MedicationRepository) Delete(id int64) error {
	return r.db.Delete(&model.Medication{}, id).Error
}

// CreateLog 创建用药记录
func (r *MedicationRepository) CreateLog(log *model.MedicationLog) error {
	return r.db.Create(log).Error
}

// GetTodayLogs 获取今日用药记录
func (r *MedicationRepository) GetTodayLogs(userID int64) ([]*model.MedicationLog, error) {
	var logs []*model.MedicationLog
	if err := r.db.Where("user_id = ? AND DATE(taken_at) = CURDATE()", userID).
		Find(&logs).Error; err != nil {
		return nil, err
	}
	return logs, nil
}
