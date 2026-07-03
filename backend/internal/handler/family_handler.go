package handler

import (
	"net/http"
	"strconv"

	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
)

// FamilyHandler 亲友处理器
type FamilyHandler struct {
	familyService *service.FamilyService
}

// NewFamilyHandler 创建亲友处理器
func NewFamilyHandler(familyService *service.FamilyService) *FamilyHandler {
	return &FamilyHandler{familyService: familyService}
}

// GetList 获取亲友列表
func (h *FamilyHandler) GetList(c *gin.Context) {
	userID := c.GetInt64("user_id")

	members, err := h.familyService.GetList(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"list": members,
	}))
}

// Add 添加亲友
func (h *FamilyHandler) Add(c *gin.Context) {
	userID := c.GetInt64("user_id")

	var req service.AddFamilyRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	if err := h.familyService.Add(userID, &req); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// Remove 移除亲友
func (h *FamilyHandler) Remove(c *gin.Context) {
	userID := c.GetInt64("user_id")
	bindingID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	if err := h.familyService.Remove(userID, bindingID); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// GetFamilyProgress 获取家人的康复进度
func (h *FamilyHandler) GetFamilyProgress(c *gin.Context) {
	userID := c.GetInt64("user_id")
	familyID, err := strconv.ParseInt(c.Param("family_id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	progress, err := h.familyService.GetFamilyProgress(userID, familyID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(progress))
}
