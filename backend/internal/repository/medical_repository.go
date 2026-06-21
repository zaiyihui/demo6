package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// MedicalRepository 医嘱Repository
type MedicalRepository struct {
	db *gorm.DB
}

// NewMedicalRepository 创建医嘱Repository
func NewMedicalRepository(db *gorm.DB) *MedicalRepository {
	return &MedicalRepository{db: db}
}

// Create 创建医嘱记录
func (r *MedicalRepository) Create(record *model.MedicalRecord) error {
	return r.db.Create(record).Error
}

// GetByID 根据ID获取医嘱记录
func (r *MedicalRepository) GetByID(id int64) (*model.MedicalRecord, error) {
	var record model.MedicalRecord
	if err := r.db.First(&record, id).Error; err != nil {
		return nil, err
	}
	return &record, nil
}

// GetByUserID 获取用户的所有医嘱记录
func (r *MedicalRepository) GetByUserID(userID int64, page, pageSize int) ([]*model.MedicalRecord, int64, error) {
	var records []*model.MedicalRecord
	var total int64

	// 计算总数
	r.db.Model(&model.MedicalRecord{}).Where("user_id = ?", userID).Count(&total)

	// 分页查询
	offset := (page - 1) * pageSize
	if err := r.db.Where("user_id = ?", userID).
		Order("created_at DESC").
		Offset(offset).
		Limit(pageSize).
		Find(&records).Error; err != nil {
		return nil, 0, err
	}
	return records, total, nil
}

// Update 更新医嘱记录
func (r *MedicalRepository) Update(record *model.MedicalRecord) error {
	return r.db.Save(record).Error
}

// Delete 删除医嘱记录
func (r *MedicalRepository) Delete(id int64) error {
	return r.db.Delete(&model.MedicalRecord{}, id).Error
}

// CreateAdvice 创建医嘱详情
func (r *MedicalRepository) CreateAdvice(advice *model.ParsedAdvice) error {
	return r.db.Create(advice).Error
}

// GetAdvicesByRecordID 获取医嘱的所有详情
func (r *MedicalRepository) GetAdvicesByRecordID(recordID int64) ([]*model.ParsedAdvice, error) {
	var advices []*model.ParsedAdvice
	if err := r.db.Where("record_id = ?", recordID).
		Order("priority ASC").
		Find(&advices).Error; err != nil {
		return nil, err
	}
	return advices, nil
}
