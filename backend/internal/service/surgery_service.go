package service

import (
	"errors"
	"fmt"
	"time"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
)

// SurgeryService 手术记录服务
type SurgeryService struct {
	surgeryRepo *repository.SurgeryRepository
}

// NewSurgeryService 创建手术记录服务
func NewSurgeryService(surgeryRepo *repository.SurgeryRepository) *SurgeryService {
	return &SurgeryService{surgeryRepo: surgeryRepo}
}

// CreateSurgeryRequest 创建手术记录请求
type CreateSurgeryRequest struct {
	SurgeryType string `json:"surgery_type" binding:"required"`
	SurgeryDate string `json:"surgery_date" binding:"required"`
	Hospital    string `json:"hospital"`
	Doctor      string `json:"doctor"`
	Notes       string `json:"notes"`
}

// Create 创建手术记录
func (s *SurgeryService) Create(userID int64, req *CreateSurgeryRequest) (*model.SurgeryRecord, error) {
	surgeryDate, err := time.Parse("2006-01-02", req.SurgeryDate)
	if err != nil {
		return nil, errors.New("手术日期格式错误")
	}

	record := &model.SurgeryRecord{
		UserID:      userID,
		SurgeryType: req.SurgeryType,
		SurgeryDate: surgeryDate,
		Hospital:    req.Hospital,
		Doctor:      req.Doctor,
		Notes:       req.Notes,
		Status:      1,
	}

	if err := s.surgeryRepo.Create(record); err != nil {
		return nil, fmt.Errorf("创建手术记录失败: %w", err)
	}

	return record, nil
}

// GetList 获取手术记录列表
func (s *SurgeryService) GetList(userID int64) ([]*model.SurgeryRecordResponse, error) {
	records, err := s.surgeryRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取手术记录列表失败: %w", err)
	}

	responses := make([]*model.SurgeryRecordResponse, len(records))
	for i, r := range records {
		responses[i] = r.ToResponse()
	}

	return responses, nil
}

// GetByID 获取手术记录详情
func (s *SurgeryService) GetByID(userID, recordID int64) (*model.SurgeryRecordResponse, error) {
	record, err := s.surgeryRepo.GetByID(recordID)
	if err != nil {
		return nil, errors.New("手术记录不存在")
	}
	if record.UserID != userID {
		return nil, errors.New("无权操作此记录")
	}

	return record.ToResponse(), nil
}

// Update 更新手术记录
func (s *SurgeryService) Update(userID, recordID int64, req *CreateSurgeryRequest) error {
	record, err := s.surgeryRepo.GetByID(recordID)
	if err != nil {
		return errors.New("手术记录不存在")
	}
	if record.UserID != userID {
		return errors.New("无权操作此记录")
	}

	if req.SurgeryType != "" {
		record.SurgeryType = req.SurgeryType
	}
	if req.SurgeryDate != "" {
		if surgeryDate, err := time.Parse("2006-01-02", req.SurgeryDate); err == nil {
			record.SurgeryDate = surgeryDate
		}
	}
	if req.Hospital != "" {
		record.Hospital = req.Hospital
	}
	if req.Doctor != "" {
		record.Doctor = req.Doctor
	}
	if req.Notes != "" {
		record.Notes = req.Notes
	}

	return s.surgeryRepo.Update(record)
}

// Delete 删除手术记录
func (s *SurgeryService) Delete(userID, recordID int64) error {
	record, err := s.surgeryRepo.GetByID(recordID)
	if err != nil {
		return errors.New("手术记录不存在")
	}
	if record.UserID != userID {
		return errors.New("无权操作此记录")
	}

	return s.surgeryRepo.Delete(recordID)
}
