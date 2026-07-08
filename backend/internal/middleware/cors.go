package middleware

import (
	"net/http"
	"strings"

	"rehabilitation-assistant/config"

	"github.com/gin-gonic/gin"
	"go.uber.org/zap"
)

func CORSMiddleware(cfg *config.Config) gin.HandlerFunc {
	return func(c *gin.Context) {
		origin := c.GetHeader("Origin")

		var allowedOrigin string
		isAllowed := false

		if len(cfg.AllowedOrigins) > 0 {
			for _, allowed := range cfg.AllowedOrigins {
				if allowed == "*" {
					isAllowed = true
					allowedOrigin = origin
					break
				}
				if allowed == origin {
					isAllowed = true
					allowedOrigin = origin
					break
				}
				if strings.HasPrefix(origin, allowed) {
					isAllowed = true
					allowedOrigin = origin
					break
				}
			}
			if !isAllowed && strings.HasPrefix(origin, "http://localhost") {
				isAllowed = true
				allowedOrigin = origin
			}
			if !isAllowed && strings.HasPrefix(origin, "http://127.0.0.1") {
				isAllowed = true
				allowedOrigin = origin
			}
			if !isAllowed && strings.HasPrefix(origin, "http://0.0.0.0") {
				isAllowed = true
				allowedOrigin = origin
			}
		} else {
			isAllowed = true
			allowedOrigin = "*"
		}

		if !isAllowed {
			zap.L().Warn("CORS: 未授权的来源", zap.String("origin", origin))
			c.AbortWithStatus(http.StatusForbidden)
			return
		}

		c.Header("Access-Control-Allow-Origin", allowedOrigin)
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Origin, Content-Type, Authorization, X-Requested-With, X-CSRF-Token, X-Platform")
		c.Header("Access-Control-Expose-Headers", "Content-Length, Content-Type, X-Total-Count, X-Page, X-Page-Size")
		c.Header("Access-Control-Max-Age", "86400")
		c.Header("Access-Control-Allow-Credentials", "true")

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(http.StatusNoContent)
			return
		}

		c.Next()
	}
}
