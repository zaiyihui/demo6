package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// FamilyRepository 亲友绑定Repository
type FamilyRepository struct {
	db *gorm.DB
}

// NewFamilyRepository 创建亲友Repository
func NewFamilyRepository(db *gorm.DB) *FamilyRepository {
	return &FamilyRepository{db: db}
}

// Create 创建亲友绑定
func (r *FamilyRepository) Create(binding *model.FamilyBinding) error {
	return r.db.Create(binding).Error
}

// GetByID 根据ID获取绑定
func (r *FamilyRepository) GetByID(id int64) (*model.FamilyBinding, error) {
	var binding model.FamilyBinding
	if err := r.db.First(&binding, id).Error; err != nil {
		return nil, err
	}
	return &binding, nil
}

// GetByUserID 获取用户的亲友列表
func (r *FamilyRepository) GetByUserID(userID int64) ([]*model.FamilyBinding, error) {
	var bindings []*model.FamilyBinding
	if err := r.db.Where("user_id = ?", userID).
		Order("created_at DESC").
		Find(&bindings).Error; err != nil {
		return nil, err
	}
	return bindings, nil
}

// GetFamilyUserIDs 获取用户的所有家人用户ID
func (r *FamilyRepository) GetFamilyUserIDs(userID int64) ([]int64, error) {
	var bindings []*model.FamilyBinding
	if err := r.db.Where("user_id = ?", userID).Find(&bindings).Error; err != nil {
		return nil, err
	}
	ids := make([]int64, len(bindings))
	for i, b := range bindings {
		ids[i] = b.FamilyID
	}
	return ids, nil
}

// Delete 删除绑定
func (r *FamilyRepository) Delete(id int64) error {
	return r.db.Delete(&model.FamilyBinding{}, id).Error
}

// IsExists 检查绑定是否已存在
func (r *FamilyRepository) IsExists(userID, familyID int64) (bool, error) {
	var count int64
	if err := r.db.Model(&model.FamilyBinding{}).
		Where("user_id = ? AND family_id = ?", userID, familyID).
		Count(&count).Error; err != nil {
		return false, err
	}
	return count > 0, nil
}
