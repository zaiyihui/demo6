package middleware

import (
	"log"
	"time"

	"github.com/gin-gonic/gin"
)

// Logger 中间件 - 统一日志记录
func Logger() gin.HandlerFunc {
	return func(c *gin.Context) {
		start := time.Now()
		path := c.Request.URL.Path
		method := c.Request.Method
		clientIP := c.ClientIP()

		// 处理请求
		c.Next()

		// 记录日志
		latency := time.Since(start)
		statusCode := c.Writer.Status()
		bodySize := c.Writer.Size()

		log.Printf("[%s] %s %s | %d | %v | %d bytes | %s",
			time.Now().Format("2006-01-02 15:04:05"),
			method,
			path,
			statusCode,
			latency,
			bodySize,
			clientIP,
		)
	}
}

// ErrorResponse 统一错误响应
type ErrorResponse struct {
	Code    int         `json:"code"`
	Message string      `json:"message"`
	Error   interface{} `json:"error,omitempty"`
}

// SuccessResponse 统一成功响应
type SuccessResponse struct {
	Code    int         `json:"code"`
	Message string      `json:"message"`
	Data    interface{} `json:"data,omitempty"`
}

// RespondSuccess 成功响应
func RespondSuccess(c *gin.Context, data interface{}) {
	c.JSON(200, SuccessResponse{
		Code:    0,
		Message: "success",
		Data:    data,
	})
}

// RespondError 错误响应
func RespondError(c *gin.Context, statusCode int, code int, message string, err error) {
	errorMsg := ""
	if err != nil {
		errorMsg = err.Error()
	}
	c.JSON(statusCode, ErrorResponse{
		Code:    code,
		Message: message,
		Error:   errorMsg,
	})
}

// RespondBadRequest 400错误
func RespondBadRequest(c *gin.Context, message string) {
	RespondError(c, 400, 400, message, nil)
}

// RespondUnauthorized 401错误
func RespondUnauthorized(c *gin.Context, message string) {
	RespondError(c, 401, 401, message, nil)
}

// RespondForbidden 403错误
func RespondForbidden(c *gin.Context, message string) {
	RespondError(c, 403, 403, message, nil)
}

// RespondNotFound 404错误
func RespondNotFound(c *gin.Context, message string) {
	RespondError(c, 404, 404, message, nil)
}

// RespondInternalError 500错误
func RespondInternalError(c *gin.Context, message string, err error) {
	RespondError(c, 500, 500, message, err)
}
