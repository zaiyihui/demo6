package service

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"mime/multipart"
	"os"
	"path/filepath"
	"time"

	"rehabilitation-assistant/config"
	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
)

// MedicalService 医嘱服务
type MedicalService struct {
	medicalRepo *repository.MedicalRepository
	cfg         *config.Config
}

// NewMedicalService 创建医嘱服务
func NewMedicalService(medicalRepo *repository.MedicalRepository, cfg *config.Config) *MedicalService {
	return &MedicalService{
		medicalRepo: medicalRepo,
		cfg:         cfg,
	}
}

// UploadRequest 上传请求
type UploadRequest struct {
	File     multipart.File
	FileName string // 文件名
	Type     string // image/pdf
}

var (
	allowedImageMIMEs = map[string]bool{
		"image/jpeg": true,
		"image/jpg":  true,
		"image/png":  true,
		"image/gif":  true,
		"image/webp": true,
	}
	allowedImageExts = map[string]bool{
		".jpg":  true,
		".jpeg": true,
		".png":  true,
		".gif":  true,
		".webp": true,
	}
	allowedPDFMIMEs = map[string]bool{
		"application/pdf": true,
	}
	allowedPDFExts = map[string]bool{
		".pdf": true,
	}
)

func detectMIMEType(data []byte) string {
	if bytes.HasPrefix(data, []byte("%PDF-")) {
		return "application/pdf"
	}
	if bytes.HasPrefix(data, []byte("\xFF\xD8\xFF")) {
		return "image/jpeg"
	}
	if bytes.HasPrefix(data, []byte("\x89\x50\x4E\x47\x0D\x0A\x1A\x0A")) {
		return "image/png"
	}
	if bytes.HasPrefix(data, []byte("GIF8")) {
		return "image/gif"
	}
	if bytes.HasPrefix(data, []byte("RIFF")) && bytes.HasPrefix(data[8:], []byte("WEBP")) {
		return "image/webp"
	}
	return ""
}

// Upload 上传医嘱文件
func (s *MedicalService) Upload(userID int64, req *UploadRequest) (*model.MedicalRecord, error) {
	var recordType model.RecordType
	var allowedMIMEs, allowedExts map[string]bool

	switch req.Type {
	case "image":
		recordType = model.RecordTypeImage
		allowedMIMEs = allowedImageMIMEs
		allowedExts = allowedImageExts
	case "pdf":
		recordType = model.RecordTypePDF
		allowedMIMEs = allowedPDFMIMEs
		allowedExts = allowedPDFExts
	default:
		return nil, errors.New("不支持的文件类型，请选择image或pdf")
	}

	ext := filepath.Ext(req.FileName)
	if ext == "" || !allowedExts[ext] {
		return nil, errors.New("文件扩展名不允许")
	}

	buffer := make([]byte, 512)
	readLen, err := req.File.Read(buffer)
	if err != nil && err != io.EOF {
		return nil, errors.New("文件读取失败")
	}
	if readLen == 0 {
		return nil, errors.New("文件内容为空")
	}

	mimeType := detectMIMEType(buffer[:readLen])
	if mimeType == "" || !allowedMIMEs[mimeType] {
		return nil, errors.New("文件内容与类型不匹配，请检查文件是否损坏")
	}

	if _, err := req.File.Seek(0, io.SeekStart); err != nil {
		return nil, errors.New("文件重置失败")
	}

	filename := fmt.Sprintf("%d_%d%s", userID, time.Now().UnixNano(), ext)
	filePath := filepath.Join(s.cfg.UploadDir, filename)

	dst, err := os.Create(filePath)
	if err != nil {
		return nil, fmt.Errorf("创建文件失败: %w", err)
	}
	defer dst.Close()

	var reader io.Reader = req.File
	if s.cfg.MaxSize > 0 {
		reader = io.LimitReader(req.File, s.cfg.MaxSize+1)
	}

	copyN, err := io.Copy(dst, reader)
	if err != nil {
		return nil, fmt.Errorf("保存文件失败: %w", err)
	}

	if s.cfg.MaxSize > 0 && copyN > s.cfg.MaxSize {
		os.Remove(filePath)
		return nil, fmt.Errorf("文件大小超过限制(最大%dMB)", s.cfg.MaxSize/(1024*1024))
	}

	// 创建记录
	record := &model.MedicalRecord{
		UserID:     userID,
		RecordType: recordType,
		FileURL:    "/uploads/" + filename,
		Status:     "pending",
	}

	if err := s.medicalRepo.Create(record); err != nil {
		return nil, fmt.Errorf("创建记录失败: %w", err)
	}

	return record, nil
}

// VoiceRequest 语音上传请求
type VoiceRequest struct {
	File multipart.File
}

// Voice 语音录入
func (s *MedicalService) Voice(userID int64, req *VoiceRequest) (*model.MedicalRecord, error) {
	// 生成唯一文件名
	filename := fmt.Sprintf("%d_%d.ogg", userID, time.Now().UnixNano())
	filePath := filepath.Join(s.cfg.UploadDir, filename)

	// 创建目标文件
	dst, err := os.Create(filePath)
	if err != nil {
		return nil, fmt.Errorf("创建文件失败: %w", err)
	}
	defer dst.Close()

	// 复制文件内容
	if _, err := io.Copy(dst, req.File); err != nil {
		return nil, fmt.Errorf("保存文件失败: %w", err)
	}

	// 创建记录
	record := &model.MedicalRecord{
		UserID:     userID,
		RecordType: model.RecordTypeVoice,
		FileURL:    "/uploads/" + filename,
		Status:     "pending",
	}

	if err := s.medicalRepo.Create(record); err != nil {
		return nil, fmt.Errorf("创建记录失败: %w", err)
	}

	// TODO: 调用语音转文字API
	// 这里模拟语音转文字结果
	record.OriginalText = "模拟语音转文字结果：注意休息，清淡饮食，每日服药两次..."

	return record, nil
}

// Parse 解析医嘱
func (s *MedicalService) Parse(userID, recordID int64) (*model.MedicalRecord, error) {
	record, err := s.medicalRepo.GetByID(recordID)
	if err != nil {
		return nil, errors.New("医嘱记录不存在")
	}
	if record.UserID != userID {
		return nil, errors.New("无权操作此记录")
	}

	// TODO: 调用AI解析接口
	// 这里模拟AI解析结果
	parsedResult := &model.ParsedResultData{
		RehabCycle: 30,
		DietTaboos: []string{"忌辛辣", "忌油腻", "忌酒"},
		Medications: []model.MedicationItem{
			{Name: "阿司匹林", Dosage: "100mg", Time: "08:00", Duration: "30天"},
			{Name: "维生素B", Dosage: "1片", Time: "20:00", Duration: "30天"},
		},
		ExerciseLimit: "避免剧烈运动，建议散步",
		RecheckTime:   "2024-02-01",
		Advices: []model.AdviceItem{
			{Type: "diet", Content: "清淡饮食，忌辛辣油腻", Priority: 1},
			{Type: "medication", Content: "按时服药，不可间断", Priority: 1},
			{Type: "exercise", Content: "适度活动，避免劳累", Priority: 2},
		},
	}

	// 更新记录
	now := time.Now()
	data, _ := json.Marshal(parsedResult)
	record.ParsedResult = string(data)
	record.RehabCycle = parsedResult.RehabCycle
	record.ParsedAt = &now
	record.Status = "completed"

	if err := s.medicalRepo.Update(record); err != nil {
		return nil, fmt.Errorf("更新记录失败: %w", err)
	}

	// 保存解析详情
	for _, advice := range parsedResult.Advices {
		parsedAdvice := &model.ParsedAdvice{
			RecordID:   recordID,
			AdviceType: advice.Type,
			Content:    advice.Content,
			Priority:   advice.Priority,
		}
		s.medicalRepo.CreateAdvice(parsedAdvice)
	}

	return record, nil
}

// GetRecords 获取医嘱记录列表
func (s *MedicalService) GetRecords(userID int64, page, pageSize int) ([]*model.MedicalRecordResponse, int64, error) {
	if page < 1 {
		page = 1
	}
	if pageSize < 1 || pageSize > 50 {
		pageSize = 20
	}

	records, total, err := s.medicalRepo.GetByUserID(userID, page, pageSize)
	if err != nil {
		return nil, 0, fmt.Errorf("获取记录列表失败: %w", err)
	}

	responses := make([]*model.MedicalRecordResponse, len(records))
	for i, r := range records {
		responses[i] = r.ToResponse()
	}

	return responses, total, nil
}

// GetRecordDetail 获取医嘱详情
func (s *MedicalService) GetRecordDetail(userID, recordID int64) (*model.MedicalRecordResponse, []*model.ParsedAdvice, error) {
	record, err := s.medicalRepo.GetByID(recordID)
	if err != nil {
		return nil, nil, errors.New("医嘱记录不存在")
	}
	if record.UserID != userID {
		return nil, nil, errors.New("无权操作此记录")
	}

	advices, err := s.medicalRepo.GetAdvicesByRecordID(recordID)
	if err != nil {
		return nil, nil, fmt.Errorf("获取医嘱详情失败: %w", err)
	}

	return record.ToResponse(), advices, nil
}

// Delete 删除医嘱记录
func (s *MedicalService) Delete(userID, recordID int64) error {
	record, err := s.medicalRepo.GetByID(recordID)
	if err != nil {
		return errors.New("医嘱记录不存在")
	}
	if record.UserID != userID {
		return errors.New("无权操作此记录")
	}

	return s.medicalRepo.Delete(recordID)
}


