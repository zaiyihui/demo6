package middleware

import (
	"time"

	"github.com/gin-gonic/gin"
	"go.uber.org/zap"
)

var logger *zap.Logger

func InitLogger() {
	var err error
	logger, err = zap.NewProduction()
	if err != nil {
		panic("初始化日志失败: " + err.Error())
	}
}

func GetLogger() *zap.Logger {
	return logger
}

func Logger() gin.HandlerFunc {
	return func(c *gin.Context) {
		start := time.Now()
		path := c.Request.URL.Path
		method := c.Request.Method
		clientIP := c.ClientIP()

		c.Next()

		latency := time.Since(start)
		statusCode := c.Writer.Status()
		bodySize := c.Writer.Size()

		logger.Info("HTTP请求",
			zap.String("method", method),
			zap.String("path", path),
			zap.Int("status_code", statusCode),
			zap.Duration("latency", latency),
			zap.Int("body_size", bodySize),
			zap.String("client_ip", clientIP),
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
