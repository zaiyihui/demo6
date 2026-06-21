package handler

import (
	"net/http"
	"strconv"

	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
)

// MedicationHandler 用药处理器
type MedicationHandler struct {
	medicationService *service.MedicationService
}

// NewMedicationHandler 创建用药处理器
func NewMedicationHandler(medicationService *service.MedicationService) *MedicationHandler {
	return &MedicationHandler{medicationService: medicationService}
}

// GetList 获取药品列表
func (h *MedicationHandler) GetList(c *gin.Context) {
	userID := c.GetInt64("user_id")

	medications, err := h.medicationService.GetList(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"list": medications,
	}))
}

// Create 创建药品
func (h *MedicationHandler) Create(c *gin.Context) {
	userID := c.GetInt64("user_id")

	var req service.CreateMedicationRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	medication, err := h.medicationService.Create(userID, &req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"id": medication.ID,
	}))
}

// Update 更新药品
func (h *MedicationHandler) Update(c *gin.Context) {
	userID := c.GetInt64("user_id")
	medicationID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	var req service.UpdateMedicationRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	if err := h.medicationService.Update(userID, medicationID, &req); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// Delete 删除药品
func (h *MedicationHandler) Delete(c *gin.Context) {
	userID := c.GetInt64("user_id")
	medicationID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	if err := h.medicationService.Delete(userID, medicationID); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// Take 标记已服用
func (h *MedicationHandler) Take(c *gin.Context) {
	userID := c.GetInt64("user_id")
	medicationID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	if err := h.medicationService.Take(userID, medicationID); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// GetToday 获取今日用药
func (h *MedicationHandler) GetToday(c *gin.Context) {
	userID := c.GetInt64("user_id")

	resp, err := h.medicationService.GetToday(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(resp))
}
