package repository

import (
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

// SMSRepository 短信验证码Repository
type SMSRepository struct {
	db *gorm.DB
}

// NewSMSRepository 创建短信Repository
func NewSMSRepository(db *gorm.DB) *SMSRepository {
	return &SMSRepository{db: db}
}

// Create 创建验证码记录
func (r *SMSRepository) Create(sms *model.SMSCode) error {
	return r.db.Create(sms).Error
}

// GetValidCode 获取有效的验证码
func (r *SMSRepository) GetValidCode(phone string) (*model.SMSCode, error) {
	var sms model.SMSCode
	if err := r.db.Where("phone = ?", phone).
		Order("created_at DESC").
		First(&sms).Error; err != nil {
		return nil, err
	}
	return &sms, nil
}

// DeleteByPhone 删除手机号的所有验证码
func (r *SMSRepository) DeleteByPhone(phone string) error {
	return r.db.Where("phone = ?", phone).Delete(&model.SMSCode{}).Error
}
