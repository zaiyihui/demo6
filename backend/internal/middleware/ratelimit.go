package middleware

import (
	"net/http"
	"rehabilitation-assistant/pkg/utils"
	"sync"
	"time"

	"github.com/gin-gonic/gin"
)

// RateLimiter 令牌桶限流器
type RateLimiter struct {
	requests map[string]*bucket
	mu       sync.RWMutex
	rate     int           // 每秒令牌数
	burst    int           // 桶容量
	cleanup  time.Duration // 清理间隔
}

type bucket struct {
	tokens     float64
	lastUpdate time.Time
}

// NewRateLimiter 创建限流器
func NewRateLimiter(rate, burst int) *RateLimiter {
	rl := &RateLimiter{
		requests: make(map[string]*bucket),
		rate:     rate,
		burst:    burst,
		cleanup:  time.Minute * 5,
	}

	// 启动清理协程
	go rl.cleanupLoop()

	return rl
}

// Allow 检查是否允许请求
func (rl *RateLimiter) Allow(key string) bool {
	rl.mu.Lock()
	defer rl.mu.Unlock()

	now := time.Now()
	b, exists := rl.requests[key]

	if !exists {
		rl.requests[key] = &bucket{
			tokens:     float64(rl.burst - 1),
			lastUpdate: now,
		}
		return true
	}

	// 计算新增的令牌数
	elapsed := now.Sub(b.lastUpdate).Seconds()
	b.tokens += elapsed * float64(rl.rate)
	if b.tokens > float64(rl.burst) {
		b.tokens = float64(rl.burst)
	}
	b.lastUpdate = now

	if b.tokens >= 1 {
		b.tokens--
		return true
	}

	return false
}

// cleanupLoop 定期清理过期的key
func (rl *RateLimiter) cleanupLoop() {
	ticker := time.NewTicker(rl.cleanup)
	for range ticker.C {
		rl.mu.Lock()
		now := time.Now()
		for key, b := range rl.requests {
			if now.Sub(b.lastUpdate) > rl.cleanup {
				delete(rl.requests, key)
			}
		}
		rl.mu.Unlock()
	}
}

// RateLimitMiddleware 限流中间件
func RateLimitMiddleware(limiter *RateLimiter) gin.HandlerFunc {
	return func(c *gin.Context) {
		// 使用IP+路径作为限流key
		key := c.ClientIP() + c.Request.URL.Path

		if !limiter.Allow(key) {
			c.JSON(http.StatusTooManyRequests, utils.ErrorResponse(429, "请求过于频繁，请稍后再试"))
			c.Abort()
			return
		}
		c.Next()
	}
}

// NewDefaultRateLimiter 创建默认限流器（每秒10个请求，突发50）
func NewDefaultRateLimiter() *RateLimiter {
	return NewRateLimiter(10, 50)
}

// StrictRateLimiter 创建严格限流器（用于敏感接口）
func NewStrictRateLimiter() *RateLimiter {
	return NewRateLimiter(1, 5) // 每秒1个请求，最多突发5个
}
