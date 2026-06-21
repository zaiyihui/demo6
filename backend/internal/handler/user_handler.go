package handler

import (
	"net/http"

	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
)

// UserHandler 用户处理器
type UserHandler struct {
	userService *service.UserService
}

// NewUserHandler 创建用户处理器
func NewUserHandler(userService *service.UserService) *UserHandler {
	return &UserHandler{userService: userService}
}

// GetProfile 获取用户资料
func (h *UserHandler) GetProfile(c *gin.Context) {
	userID := c.GetInt64("user_id")

	user, err := h.userService.GetProfile(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(user))
}

// UpdateProfile 更新用户资料
func (h *UserHandler) UpdateProfile(c *gin.Context) {
	userID := c.GetInt64("user_id")

	var req service.UpdateProfileRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	if err := h.userService.UpdateProfile(userID, &req); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// SwitchMode 切换模式
func (h *UserHandler) SwitchMode(c *gin.Context) {
	userID := c.GetInt64("user_id")

	var req service.SwitchModeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	if err := h.userService.SwitchMode(userID, req.Mode); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}
