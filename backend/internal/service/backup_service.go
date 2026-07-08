package service

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"log"
	"os"
	"os/exec"
	"path/filepath"
	"time"

	"rehabilitation-assistant/config"
	"rehabilitation-assistant/internal/model"

	"gorm.io/gorm"
)

type BackupService struct {
	db     *gorm.DB
	cfg    *config.Config
	backupDir string
}

func NewBackupService(db *gorm.DB, cfg *config.Config) *BackupService {
	backupDir := filepath.Join(cfg.UploadDir, "backups")
	os.MkdirAll(backupDir, 0755)
	return &BackupService{
		db:        db,
		cfg:       cfg,
		backupDir: backupDir,
	}
}

func (s *BackupService) CreateBackup(userID uint, backupType string) (*model.BackupRecord, error) {
	timestamp := time.Now().Format("20060102_150405")
	filename := fmt.Sprintf("backup_%d_%s.sql", userID, timestamp)
	tempPath := filepath.Join(os.TempDir(), filename)
	encryptedPath := filepath.Join(s.backupDir, filename+".enc")

	cmd := exec.Command("mysqldump",
		"--user="+s.cfg.DBUser,
		"--password="+s.cfg.DBPassword,
		"--host="+s.cfg.DBHost,
		"--port="+s.cfg.DBPort,
		"--databases", s.cfg.DBName,
		"--single-transaction",
		"--quick",
		"--lock-tables=false",
	)

	outputFile, err := os.Create(tempPath)
	if err != nil {
		return nil, fmt.Errorf("创建备份文件失败: %w", err)
	}
	defer outputFile.Close()

	cmd.Stdout = outputFile
	cmd.Stderr = os.Stderr

	if err := cmd.Run(); err != nil {
		os.Remove(tempPath)
		return nil, fmt.Errorf("执行mysqldump失败: %w", err)
	}

	fileInfo, err := os.Stat(tempPath)
	if err != nil {
		os.Remove(tempPath)
		return nil, fmt.Errorf("获取文件信息失败: %w", err)
	}

	if err := s.encryptFile(tempPath, encryptedPath); err != nil {
		os.Remove(tempPath)
		return nil, fmt.Errorf("加密文件失败: %w", err)
	}

	os.Remove(tempPath)

	record := &model.BackupRecord{
		UserID:     userID,
		Filename:   filename + ".enc",
		Size:       fileInfo.Size(),
		Status:     "completed",
		BackupType: backupType,
	}

	if err := s.db.Create(record).Error; err != nil {
		os.Remove(encryptedPath)
		return nil, fmt.Errorf("保存备份记录失败: %w", err)
	}

	log.Printf("备份创建成功: userID=%d, filename=%s, size=%d", userID, record.Filename, record.Size)
	return record, nil
}

func (s *BackupService) encryptFile(inputPath, outputPath string) error {
	key := sha256.Sum256([]byte(s.cfg.EncryptionKey))

	inputFile, err := os.Open(inputPath)
	if err != nil {
		return fmt.Errorf("打开输入文件失败: %w", err)
	}
	defer inputFile.Close()

	outputFile, err := os.Create(outputPath)
	if err != nil {
		return fmt.Errorf("创建输出文件失败: %w", err)
	}
	defer outputFile.Close()

	block, err := aes.NewCipher(key[:])
	if err != nil {
		return fmt.Errorf("创建加密块失败: %w", err)
	}

	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return fmt.Errorf("创建GCM失败: %w", err)
	}

	nonce := make([]byte, gcm.NonceSize())
	if _, err := io.ReadFull(rand.Reader, nonce); err != nil {
		return fmt.Errorf("生成nonce失败: %w", err)
	}

	outputFile.Write(nonce)

	buf := make([]byte, 32*1024)
	for {
		n, err := inputFile.Read(buf)
		if err == io.EOF {
			break
		}
		if err != nil {
			return fmt.Errorf("读取文件失败: %w", err)
		}

		encrypted := gcm.Seal(nil, nonce, buf[:n], nil)
		outputFile.Write(encrypted)
	}

	return nil
}

func (s *BackupService) decryptFile(inputPath, outputPath string) error {
	key := sha256.Sum256([]byte(s.cfg.EncryptionKey))

	inputFile, err := os.Open(inputPath)
	if err != nil {
		return fmt.Errorf("打开输入文件失败: %w", err)
	}
	defer inputFile.Close()

	outputFile, err := os.Create(outputPath)
	if err != nil {
		return fmt.Errorf("创建输出文件失败: %w", err)
	}
	defer outputFile.Close()

	block, err := aes.NewCipher(key[:])
	if err != nil {
		return fmt.Errorf("创建解密块失败: %w", err)
	}

	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return fmt.Errorf("创建GCM失败: %w", err)
	}

	nonce := make([]byte, gcm.NonceSize())
	if _, err := io.ReadFull(inputFile, nonce); err != nil {
		return fmt.Errorf("读取nonce失败: %w", err)
	}

	buf := make([]byte, 32*1024)
	for {
		n, err := inputFile.Read(buf)
		if err == io.EOF {
			break
		}
		if err != nil {
			return fmt.Errorf("读取文件失败: %w", err)
		}

		decrypted, err := gcm.Open(nil, nonce, buf[:n], nil)
		if err != nil {
			return fmt.Errorf("解密失败: %w", err)
		}
		outputFile.Write(decrypted)
	}

	return nil
}

func (s *BackupService) RestoreBackup(backupID, userID uint) error {
	var record model.BackupRecord
	if err := s.db.Where("id = ? AND user_id = ?", backupID, userID).First(&record).Error; err != nil {
		return fmt.Errorf("备份记录不存在: %w", err)
	}

	encryptedPath := filepath.Join(s.backupDir, record.Filename)
	tempPath := filepath.Join(os.TempDir(), "restore_"+hex.EncodeToString([]byte(record.Filename))+".sql")

	if err := s.decryptFile(encryptedPath, tempPath); err != nil {
		return fmt.Errorf("解密备份文件失败: %w", err)
	}
	defer os.Remove(tempPath)

	cmd := exec.Command("mysql",
		"--user="+s.cfg.DBUser,
		"--password="+s.cfg.DBPassword,
		"--host="+s.cfg.DBHost,
		"--port="+s.cfg.DBPort,
		s.cfg.DBName,
	)

	inputFile, err := os.Open(tempPath)
	if err != nil {
		return fmt.Errorf("打开备份文件失败: %w", err)
	}
	defer inputFile.Close()

	cmd.Stdin = inputFile
	cmd.Stderr = os.Stderr

	if err := cmd.Run(); err != nil {
		return fmt.Errorf("执行mysql恢复失败: %w", err)
	}

	log.Printf("备份恢复成功: backupID=%d, userID=%d", backupID, userID)
	return nil
}

func (s *BackupService) GetBackupList(userID uint, page, pageSize int) (*model.BackupListResponse, error) {
	var records []model.BackupRecord
	var total int64

	s.db.Model(&model.BackupRecord{}).Where("user_id = ?", userID).Count(&total)

	err := s.db.Where("user_id = ?", userID).
		Order("created_at DESC").
		Offset((page - 1) * pageSize).
		Limit(pageSize).
		Find(&records).Error

	if err != nil {
		return nil, fmt.Errorf("查询备份记录失败: %w", err)
	}

	response := &model.BackupListResponse{
		Records: make([]model.BackupResponse, len(records)),
		Total:   total,
	}

	for i, record := range records {
		response.Records[i] = model.BackupResponse{
			ID:         record.ID,
			Filename:   record.Filename,
			Size:       record.Size,
			Status:     record.Status,
			BackupType: record.BackupType,
			CreatedAt:  record.CreatedAt,
		}
	}

	return response, nil
}

func (s *BackupService) DeleteBackup(backupID, userID uint) error {
	var record model.BackupRecord
	if err := s.db.Where("id = ? AND user_id = ?", backupID, userID).First(&record).Error; err != nil {
		return fmt.Errorf("备份记录不存在: %w", err)
	}

	filePath := filepath.Join(s.backupDir, record.Filename)
	os.Remove(filePath)

	if err := s.db.Delete(&record).Error; err != nil {
		return fmt.Errorf("删除备份记录失败: %w", err)
	}

	log.Printf("备份删除成功: backupID=%d, userID=%d", backupID, userID)
	return nil
}

func (s *BackupService) AutoBackup() {
	log.Println("开始自动备份...")

	var users []model.User
	s.db.Select("id").Find(&users)

	for _, user := range users {
		if _, err := s.CreateBackup(uint(user.ID), "auto"); err != nil {
			log.Printf("自动备份失败: userID=%d, error=%v", user.ID, err)
		}
	}

	log.Println("自动备份完成")
}