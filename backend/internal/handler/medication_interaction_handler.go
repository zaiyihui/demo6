package handler

import (
	"net/http"

	"rehabilitation-assistant/internal/service"

	"github.com/gin-gonic/gin"
)

type MedicationInteractionHandler struct {
	interactionService *service.MedicationInteractionService
}

func NewMedicationInteractionHandler(interactionService *service.MedicationInteractionService) *MedicationInteractionHandler {
	return &MedicationInteractionHandler{interactionService: interactionService}
}

func (h *MedicationInteractionHandler) CheckInteractions(c *gin.Context) {
	userID := c.GetInt64("user_id")
	if userID == 0 {
		c.JSON(http.StatusUnauthorized, gin.H{"code": 401, "message": "用户未登录"})
		return
	}

	result, err := h.interactionService.CheckInteractions(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"code": 500, "message": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"code":    0,
		"message": "success",
		"data":    result,
	})
}

func (h *MedicationInteractionHandler) CheckInteractionsByName(c *gin.Context) {
	var req service.InteractionCheckRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"code": 400, "message": "参数错误"})
		return
	}

	result := h.interactionService.CheckInteractionsByName(req.Medications)

	c.JSON(http.StatusOK, gin.H{
		"code":    0,
		"message": "success",
		"data":    result,
	})
}