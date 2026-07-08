package handler

import (
	"net/http"
	"strings"

	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
)

// AuthHandler 认证处理器
type AuthHandler struct {
	authService *service.AuthService
}

// NewAuthHandler 创建认证处理器
func NewAuthHandler(authService *service.AuthService) *AuthHandler {
	return &AuthHandler{authService: authService}
}

// SendSMS 发送验证码
func (h *AuthHandler) SendSMS(c *gin.Context) {
	var req service.SendSMSRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	sms, err := h.authService.SendSMS(&req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"expired_at": sms.ExpiredAt,
	}))
}

// Login 登录
func (h *AuthHandler) Login(c *gin.Context) {
	var req service.LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	resp, err := h.authService.Login(&req)
	if err != nil {
		c.JSON(http.StatusUnauthorized, utils.ErrorResponse(401, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(resp))
}

// ThirdPartyLogin 第三方登录(预留)
func (h *AuthHandler) ThirdPartyLogin(c *gin.Context) {
	var req service.ThirdPartyLoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	resp, err := h.authService.ThirdPartyLogin(&req)
	if err != nil {
		c.JSON(http.StatusNotImplemented, utils.ErrorResponse(501, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(resp))
}

// Logout 退出登录
func (h *AuthHandler) Logout(c *gin.Context) {
	userID := c.GetInt64("user_id")
	
	authHeader := c.GetHeader("Authorization")
	var token string
	if authHeader != "" {
		parts := strings.SplitN(authHeader, " ", 2)
		if len(parts) == 2 && parts[0] == "Bearer" {
			token = parts[1]
		}
	}
	
	if err := h.authService.Logout(userID, token); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// Register 注册
func (h *AuthHandler) Register(c *gin.Context) {
	var req service.RegisterRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误: "+err.Error()))
		return
	}

	resp, err := h.authService.Register(&req)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(resp))
}

// PasswordLogin 密码登录
func (h *AuthHandler) PasswordLogin(c *gin.Context) {
	var req service.PasswordLoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误: "+err.Error()))
		return
	}

	resp, err := h.authService.PasswordLogin(&req)
	if err != nil {
		c.JSON(http.StatusUnauthorized, utils.ErrorResponse(401, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(resp))
}

// RefreshToken 刷新Token
func (h *AuthHandler) RefreshToken(c *gin.Context) {
	var req service.RefreshTokenRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	resp, err := h.authService.RefreshToken(&req)
	if err != nil {
		c.JSON(http.StatusUnauthorized, utils.ErrorResponse(401, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(resp))
}
