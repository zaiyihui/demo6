package handler

import (
	"net/http"
	"strconv"

	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
)

// MedicalHandler 医嘱处理器
type MedicalHandler struct {
	medicalService *service.MedicalService
}

// NewMedicalHandler 创建医嘱处理器
func NewMedicalHandler(medicalService *service.MedicalService) *MedicalHandler {
	return &MedicalHandler{medicalService: medicalService}
}

// Upload 上传医嘱
func (h *MedicalHandler) Upload(c *gin.Context) {
	userID := c.GetInt64("user_id")

	fileType := c.PostForm("type")
	file, err := c.FormFile("file")
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "请选择文件"))
		return
	}

	f, err := file.Open()
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, "文件读取失败"))
		return
	}
	defer f.Close()

	record, err := h.medicalService.Upload(userID, &service.UploadRequest{
		File:     f,
		FileName: file.Filename,
		Type:     fileType,
	})
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"record_id": record.ID,
		"file_url":  record.FileURL,
	}))
}

// Voice 语音录入
func (h *MedicalHandler) Voice(c *gin.Context) {
	userID := c.GetInt64("user_id")

	file, err := c.FormFile("audio")
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "请选择音频文件"))
		return
	}

	f, err := file.Open()
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, "文件读取失败"))
		return
	}
	defer f.Close()

	record, err := h.medicalService.Voice(userID, &service.VoiceRequest{
		File: f,
	})
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"record_id": record.ID,
		"text":      record.OriginalText,
	}))
}

// Parse 解析医嘱
func (h *MedicalHandler) Parse(c *gin.Context) {
	userID := c.GetInt64("user_id")
	recordID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	record, err := h.medicalService.Parse(userID, recordID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"record_id":     record.ID,
		"parsed_result": record.ParsedResult,
		"status":        record.Status,
	}))
}

// GetRecords 获取医嘱列表
func (h *MedicalHandler) GetRecords(c *gin.Context) {
	userID := c.GetInt64("user_id")

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))

	records, total, err := h.medicalService.GetRecords(userID, page, pageSize)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"list":      records,
		"total":     total,
		"page":      page,
		"page_size": pageSize,
	}))
}

// GetRecordDetail 获取医嘱详情
func (h *MedicalHandler) GetRecordDetail(c *gin.Context) {
	userID := c.GetInt64("user_id")
	recordID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	record, advices, err := h.medicalService.GetRecordDetail(userID, recordID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"record":      record,
		"advice_list": advices,
	}))
}

// Delete 删除医嘱
func (h *MedicalHandler) Delete(c *gin.Context) {
	userID := c.GetInt64("user_id")
	recordID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	if err := h.medicalService.Delete(userID, recordID); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}
