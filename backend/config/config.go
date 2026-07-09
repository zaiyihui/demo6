package config

import (
	"os"
	"strconv"
	"strings"
)

// Config 应用配置结构体
type Config struct {
	// 服务配置
	ServerPort string

	// CORS配置
	AllowedOrigins []string

	// 数据库配置
	DBDriver   string
	DBHost     string
	DBPort     string
	DBUser     string
	DBPassword string
	DBName     string
	DBPath     string

	// Redis配置
	RedisHost     string
	RedisPort     string
	RedisPassword string
	RedisDB       int

	// JWT配置
	JWTSecret               string
	JWTExpireHours          int
	RefreshTokenExpireHours int

	// 加密配置
	EncryptionKey string

	// 文件上传配置
	UploadDir string
	MaxSize   int64

	// 短信配置(预留)
	SMSAppID  string
	SMSSecret string
}

// LoadConfig 加载配置
func LoadConfig() *Config {
	allowedOrigins := getEnv("ALLOWED_ORIGINS", "http://localhost:8080,http://localhost:3000,http://127.0.0.1:8080")
	var origins []string
	if allowedOrigins != "" {
		for _, origin := range strings.Split(allowedOrigins, ",") {
			origins = append(origins, strings.TrimSpace(origin))
		}
	}

	return &Config{
		ServerPort:     getEnv("SERVER_PORT", "8086"),
		AllowedOrigins: origins,

		DBDriver:   getEnv("DB_DRIVER", "mysql"),
		DBHost:     getEnv("DB_HOST", "localhost"),
		DBPort:     getEnv("DB_PORT", "3306"),
		DBUser:     getEnv("DB_USER", "root"),
		DBPassword: getEnv("DB_PASSWORD", ""),
		DBName:     getEnv("DB_NAME", "rehabilitation"),
		DBPath:     getEnv("DB_PATH", "./data/app.db"),

		RedisHost:     getEnv("REDIS_HOST", "localhost"),
		RedisPort:     getEnv("REDIS_PORT", "6379"),
		RedisPassword: getEnv("REDIS_PASSWORD", ""),
		RedisDB:       getEnvInt("REDIS_DB", 0),

		JWTSecret:               getEnv("JWT_SECRET", ""),
		JWTExpireHours:          getEnvInt("JWT_EXPIRE_HOURS", 2),
		RefreshTokenExpireHours: getEnvInt("REFRESH_TOKEN_EXPIRE_HOURS", 24*7),

		EncryptionKey: getEnv("ENCRYPTION_KEY", ""),

		UploadDir: getEnv("UPLOAD_DIR", "./uploads"),
		MaxSize:   getEnvInt64("MAX_SIZE", 10*1024*1024),

		SMSAppID:  getEnv("SMS_APP_ID", ""),
		SMSSecret: getEnv("SMS_SECRET", ""),
	}
}

// getEnv 获取环境变量字符串值
func getEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}

// getEnvInt 获取环境变量整数值
func getEnvInt(key string, defaultValue int) int {
	if value := os.Getenv(key); value != "" {
		if intVal, err := strconv.Atoi(value); err == nil {
			return intVal
		}
	}
	return defaultValue
}

// getEnvInt64 获取环境变量int64值
func getEnvInt64(key string, defaultValue int64) int64 {
	if value := os.Getenv(key); value != "" {
		if intVal, err := strconv.ParseInt(value, 10, 64); err == nil {
			return intVal
		}
	}
	return defaultValue
}
