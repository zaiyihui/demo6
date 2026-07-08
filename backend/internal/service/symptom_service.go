package service

import (
	"errors"
	"fmt"
	"time"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
)

// SymptomService 症状记录服务
type SymptomService struct {
	symptomRepo *repository.SymptomRepository
}

// NewSymptomService 创建症状记录服务
func NewSymptomService(symptomRepo *repository.SymptomRepository) *SymptomService {
	return &SymptomService{symptomRepo: symptomRepo}
}

// CreateSymptomRequest 创建症状记录请求
type CreateSymptomRequest struct {
	Symptom     string `json:"symptom" binding:"required"`
	Description string `json:"description"`
	Severity    string `json:"severity"`
	BodyPart    string `json:"body_part"`
	OccurredAt  string `json:"occurred_at"`
}

// Create 创建症状记录
func (s *SymptomService) Create(userID int64, req *CreateSymptomRequest) (*model.SymptomRecord, error) {
	if req.Symptom == "" {
		return nil, errors.New("症状名称不能为空")
	}

	occurredAt := time.Now()
	if req.OccurredAt != "" {
		var err error
		occurredAt, err = time.Parse(time.RFC3339, req.OccurredAt)
		if err != nil {
			occurredAt, err = time.Parse("2006-01-02", req.OccurredAt)
			if err != nil {
				return nil, errors.New("发生时间格式错误")
			}
		}
	}

	severity := req.Severity
	if severity == "" {
		severity = "mild"
	}

	record := &model.SymptomRecord{
		UserID:      userID,
		Symptom:     req.Symptom,
		Description: req.Description,
		Severity:    severity,
		BodyPart:    req.BodyPart,
		OccurredAt:  occurredAt,
	}

	if err := s.symptomRepo.Create(record); err != nil {
		return nil, fmt.Errorf("创建症状记录失败: %w", err)
	}

	return record, nil
}

// GetList 获取症状记录列表
func (s *SymptomService) GetList(userID int64) ([]*model.SymptomRecordResponse, error) {
	records, err := s.symptomRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取症状记录列表失败: %w", err)
	}

	responses := make([]*model.SymptomRecordResponse, len(records))
	for i, r := range records {
		responses[i] = r.ToResponse()
	}

	return responses, nil
}

// Update 更新症状记录
func (s *SymptomService) Update(userID, recordID int64, req *CreateSymptomRequest) error {
	record, err := s.symptomRepo.GetByID(recordID)
	if err != nil {
		return errors.New("症状记录不存在")
	}
	if record.UserID != userID {
		return errors.New("无权操作此记录")
	}

	if req.Symptom != "" {
		record.Symptom = req.Symptom
	}
	if req.Description != "" {
		record.Description = req.Description
	}
	if req.Severity != "" {
		record.Severity = req.Severity
	}
	if req.BodyPart != "" {
		record.BodyPart = req.BodyPart
	}
	if req.OccurredAt != "" {
		if occurredAt, err := time.Parse(time.RFC3339, req.OccurredAt); err == nil {
			record.OccurredAt = occurredAt
		}
	}

	return s.symptomRepo.Update(record)
}

// Delete 删除症状记录
func (s *SymptomService) Delete(userID, recordID int64) error {
	record, err := s.symptomRepo.GetByID(recordID)
	if err != nil {
		return errors.New("症状记录不存在")
	}
	if record.UserID != userID {
		return errors.New("无权操作此记录")
	}

	return s.symptomRepo.Delete(recordID)
}

// GetStats 获取症状统计数据
func (s *SymptomService) GetStats(userID int64) (*model.SymptomStats, error) {
	records, err := s.symptomRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取症状记录失败: %w", err)
	}

	now := time.Now()
	sevenDaysAgo := now.Add(-7 * 24 * time.Hour)
	thirtyDaysAgo := now.Add(-30 * 24 * time.Hour)

	stats := &model.SymptomStats{
		SeverityStats: make(map[string]int),
		SymptomCounts: make(map[string]int),
		BodyPartStats: make(map[string]int),
		TrendData:     make([]model.SymptomTrendItem, 0),
	}

	recent7Days := 0
	recent30Days := 0

	trendMap := make(map[string]int)
	levelMap := make(map[string]int)

	for _, record := range records {
		stats.TotalCount++

		if record.OccurredAt.After(sevenDaysAgo) {
			recent7Days++
		}
		if record.OccurredAt.After(thirtyDaysAgo) {
			recent30Days++
		}

		stats.SeverityStats[record.Severity]++
		stats.SymptomCounts[record.Symptom]++
		if record.BodyPart != "" {
			stats.BodyPartStats[record.BodyPart]++
		}

		dateKey := record.OccurredAt.Format("2006-01-02")
		trendMap[dateKey]++

		level := 1
		switch record.Severity {
		case "moderate":
			level = 2
		case "severe":
			level = 3
		}
		if existingLevel, ok := levelMap[dateKey]; ok {
			if level > existingLevel {
				levelMap[dateKey] = level
			}
		} else {
			levelMap[dateKey] = level
		}
	}

	stats.Recent7Days = recent7Days
	stats.Recent30Days = recent30Days

	for i := 6; i >= 0; i-- {
		date := now.Add(-time.Duration(i) * 24 * time.Hour).Format("2006-01-02")
		count := trendMap[date]
		level := levelMap[date]
		if level == 0 {
			level = 0
		}
		stats.TrendData = append(stats.TrendData, model.SymptomTrendItem{
			Date:  date,
			Count: count,
			Level: level,
		})
	}

	return stats, nil
}