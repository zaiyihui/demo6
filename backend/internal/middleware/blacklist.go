package middleware

import (
	"context"
	"net/http"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/go-redis/redis/v8"
	"go.uber.org/zap"
)

type BlacklistMiddleware struct {
	redisClient *redis.Client
	prefix      string
}

func NewBlacklistMiddleware(redisClient *redis.Client) *BlacklistMiddleware {
	return &BlacklistMiddleware{
		redisClient: redisClient,
		prefix:      "jwt:blacklist:",
	}
}

func (m *BlacklistMiddleware) CheckToken() gin.HandlerFunc {
	return func(c *gin.Context) {
		if m.redisClient == nil {
			c.Next()
			return
		}

		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			c.Next()
			return
		}

		parts := strings.SplitN(authHeader, " ", 2)
		if len(parts) != 2 || parts[0] != "Bearer" {
			c.Next()
			return
		}

		tokenString := parts[1]

		key := m.prefix + tokenString
		exists, err := m.redisClient.Exists(c.Request.Context(), key).Result()
		if err != nil {
			zap.L().Error("检查Token黑名单失败", zap.Error(err))
			c.JSON(http.StatusInternalServerError, gin.H{"error": "服务器内部错误"})
			c.Abort()
			return
		}

		if exists > 0 {
			zap.L().Warn("Token已被列入黑名单", zap.String("token_prefix", tokenString[:min(10, len(tokenString))]))
			c.JSON(http.StatusUnauthorized, gin.H{"error": "Token已失效，请重新登录"})
			c.Abort()
			return
		}

		c.Next()
	}
}

func (m *BlacklistMiddleware) AddTokenToBlacklist(tokenString string, expireSeconds int64) error {
	if m.redisClient == nil {
		zap.L().Warn("Redis不可用，跳过Token黑名单")
		return nil
	}
	ctx := context.Background()
	key := m.prefix + tokenString
	
	if err := m.redisClient.Set(ctx, key, "1", time.Duration(expireSeconds)*time.Second).Err(); err != nil {
		zap.L().Error("将Token加入黑名单失败", zap.Error(err))
		return err
	}
	
	zap.L().Info("Token已加入黑名单", zap.String("token_prefix", tokenString[:min(10, len(tokenString))]))
	return nil
}

func (m *BlacklistMiddleware) RemoveTokenFromBlacklist(tokenString string) error {
	if m.redisClient == nil {
		return nil
	}
	key := m.prefix + tokenString
	return m.redisClient.Del(context.Background(), key).Err()
}

func (m *BlacklistMiddleware) AddRefreshTokenToBlacklist(refreshToken string, expireSeconds int64) error {
	if m.redisClient == nil {
		return nil
	}
	ctx := context.Background()
	key := "jwt:refresh_blacklist:" + refreshToken
	
	if err := m.redisClient.Set(ctx, key, "1", time.Duration(expireSeconds)*time.Second).Err(); err != nil {
		zap.L().Error("将RefreshToken加入黑名单失败", zap.Error(err))
		return err
	}
	
	return nil
}

func (m *BlacklistMiddleware) CheckRefreshToken(refreshToken string) (bool, error) {
	if m.redisClient == nil {
		return false, nil
	}
	key := "jwt:refresh_blacklist:" + refreshToken
	exists, err := m.redisClient.Exists(context.Background(), key).Result()
	if err != nil {
		return false, err
	}
	return exists > 0, nil
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}