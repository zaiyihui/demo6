package service

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"time"

	"go.uber.org/zap"
	"gorm.io/gorm"
)

type MigrationService struct {
	db           *gorm.DB
	migrationsDir string
}

func NewMigrationService(db *gorm.DB, migrationsDir string) *MigrationService {
	return &MigrationService{
		db:           db,
		migrationsDir: migrationsDir,
	}
}

type MigrationRecord struct {
	ID        uint      `gorm:"primaryKey"`
	Version   string    `gorm:"size:255;uniqueIndex"`
	AppliedAt time.Time `gorm:"autoCreateTime"`
}

func (m *MigrationService) Initialize() error {
	err := m.db.AutoMigrate(&MigrationRecord{})
	if err != nil {
		return fmt.Errorf("初始化迁移记录表失败: %w", err)
	}
	return nil
}

func (m *MigrationService) GetAppliedMigrations() ([]string, error) {
	var records []MigrationRecord
	err := m.db.Order("version asc").Find(&records).Error
	if err != nil {
		return nil, fmt.Errorf("获取已应用迁移失败: %w", err)
	}
	versions := make([]string, len(records))
	for i, record := range records {
		versions[i] = record.Version
	}
	return versions, nil
}

func (m *MigrationService) GetPendingMigrations() ([]string, error) {
	applied, err := m.GetAppliedMigrations()
	if err != nil {
		return nil, err
	}
	appliedSet := make(map[string]bool)
	for _, v := range applied {
		appliedSet[v] = true
	}

	files, err := filepath.Glob(filepath.Join(m.migrationsDir, "*.sql"))
	if err != nil {
		return nil, fmt.Errorf("扫描迁移文件失败: %w", err)
	}

	var pending []string
	for _, file := range files {
		filename := filepath.Base(file)
		version := strings.TrimSuffix(filename, ".sql")
		if !appliedSet[version] {
			pending = append(pending, version)
		}
	}

	sort.Slice(pending, func(i, j int) bool {
		vi, _ := extractMigrationVersion(pending[i])
		vj, _ := extractMigrationVersion(pending[j])
		return vi < vj
	})

	return pending, nil
}

func extractMigrationVersion(filename string) (int64, error) {
	parts := strings.Split(filename, "_")
	if len(parts) > 0 {
		return strconv.ParseInt(parts[0], 10, 64)
	}
	return 0, fmt.Errorf("无法解析版本号: %s", filename)
}

func (m *MigrationService) ApplyMigration(version string) error {
	filePath := filepath.Join(m.migrationsDir, version+".sql")
	content, err := os.ReadFile(filePath)
	if err != nil {
		return fmt.Errorf("读取迁移文件失败: %w", err)
	}

	sqlStatements := splitSQL(string(content))

	for _, stmt := range sqlStatements {
		stmt = strings.TrimSpace(stmt)
		if stmt == "" {
			continue
		}
		err := m.db.Exec(stmt).Error
		if err != nil {
			return fmt.Errorf("执行迁移语句失败: %s, 错误: %w", stmt, err)
		}
	}

	err = m.db.Create(&MigrationRecord{Version: version}).Error
	if err != nil {
		return fmt.Errorf("记录迁移版本失败: %w", err)
	}

	zap.L().Info("迁移已应用", zap.String("version", version))
	return nil
}

func splitSQL(sql string) []string {
	var statements []string
	var current strings.Builder
	inString := false
	stringChar := '\x00'
	inComment := false

	for _, ch := range sql {
		if inComment {
			if ch == '\n' {
				inComment = false
			}
			continue
		}

		if ch == '-' && current.Len() >= 1 {
			lastChar := current.String()[current.Len()-1]
			if lastChar == '-' {
				inComment = true
				s := current.String()[:current.Len()-1]
				current.Reset()
				current.WriteString(s)
				continue
			}
		}

		if inString {
			current.WriteRune(ch)
			if ch == stringChar {
				inString = false
			}
			continue
		}

		if ch == '\'' || ch == '"' {
			inString = true
			stringChar = ch
			current.WriteRune(ch)
			continue
		}

		if ch == ';' {
			stmt := current.String()
			stmt = strings.TrimSpace(stmt)
			if stmt != "" {
				statements = append(statements, stmt)
			}
			current.Reset()
			continue
		}

		current.WriteRune(ch)
	}

	stmt := current.String()
	stmt = strings.TrimSpace(stmt)
	if stmt != "" {
		statements = append(statements, stmt)
	}

	return statements
}

func (m *MigrationService) Migrate() error {
	pending, err := m.GetPendingMigrations()
	if err != nil {
		return err
	}

	if len(pending) == 0 {
		zap.L().Info("没有待应用的迁移")
		return nil
	}

	zap.L().Info("发现待应用迁移", zap.Int("count", len(pending)))

	for _, version := range pending {
		zap.L().Info("应用迁移", zap.String("version", version))
		if err := m.ApplyMigration(version); err != nil {
			return fmt.Errorf("应用迁移 %s 失败: %w", version, err)
		}
	}

	zap.L().Info("迁移完成", zap.Int("applied_count", len(pending)))
	return nil
}

func (m *MigrationService) Rollback(version string) error {
	err := m.db.Where("version = ?", version).Delete(&MigrationRecord{}).Error
	if err != nil {
		return fmt.Errorf("删除迁移记录失败: %w", err)
	}

	zap.L().Info("迁移回滚", zap.String("version", version))
	return nil
}

func (m *MigrationService) CreateMigration(name string) (string, error) {
	now := time.Now()
	timestamp := fmt.Sprintf("%d%02d%02d%02d%02d%02d",
		now.Year(), now.Month(), now.Day(),
		now.Hour(), now.Minute(), now.Second())

	snakeName := strings.ReplaceAll(name, " ", "_")
	filename := fmt.Sprintf("%s_%s.sql", timestamp, snakeName)
	filePath := filepath.Join(m.migrationsDir, filename)

	content := "-- Migration: " + name + "\n" +
		"-- Date: " + now.Format(time.RFC3339) + "\n\n" +
		"-- 在此添加SQL语句\n"

	err := os.WriteFile(filePath, []byte(content), 0644)
	if err != nil {
		return "", fmt.Errorf("创建迁移文件失败: %w", err)
	}

	zap.L().Info("创建迁移文件", zap.String("file", filename))
	return filePath, nil
}

func (m *MigrationService) GetStatus() ([]map[string]interface{}, error) {
	applied, err := m.GetAppliedMigrations()
	if err != nil {
		return nil, err
	}

	appliedSet := make(map[string]bool)
	for _, v := range applied {
		appliedSet[v] = true
	}

	files, err := filepath.Glob(filepath.Join(m.migrationsDir, "*.sql"))
	if err != nil {
		return nil, fmt.Errorf("扫描迁移文件失败: %w", err)
	}

	var status []map[string]interface{}
	for _, file := range files {
		filename := filepath.Base(file)
		version := strings.TrimSuffix(filename, ".sql")
		isApplied := appliedSet[version]

		status = append(status, map[string]interface{}{
			"version":    version,
			"filename":   filename,
			"is_applied": isApplied,
		})
	}

	sort.Slice(status, func(i, j int) bool {
		vi, _ := extractMigrationVersion(status[i]["version"].(string))
		vj, _ := extractMigrationVersion(status[j]["version"].(string))
		return vi < vj
	})

	return status, nil
}

func (m *MigrationService) AutoMigrateWithRetry(ctx context.Context, maxRetries int) error {
	var err error
	for i := 0; i < maxRetries; i++ {
		err = m.Migrate()
		if err == nil {
			return nil
		}
		zap.L().Warn("迁移失败，重试中", zap.Int("attempt", i+1), zap.Error(err))
		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-time.After(time.Duration(i+1) * time.Second):
		}
	}
	return fmt.Errorf("迁移失败，已重试%d次: %w", maxRetries, err)
}
