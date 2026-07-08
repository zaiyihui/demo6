package controller

import (
	"net/http"
	"strconv"

	"rehabilitation-assistant/internal/service"

	"github.com/gin-gonic/gin"
)

type BackupController struct {
	service *service.BackupService
}

func NewBackupController(service *service.BackupService) *BackupController {
	return &BackupController{service: service}
}

func (c *BackupController) CreateBackup(ctx *gin.Context) {
	userID, _ := ctx.Get("user_id")

	record, err := c.service.CreateBackup(userID.(uint), "manual")
	if err != nil {
		ctx.JSON(http.StatusInternalServerError, gin.H{
			"code":    500,
			"message": "备份失败: " + err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"code":    200,
		"message": "备份成功",
		"data": gin.H{
			"id":         record.ID,
			"filename":   record.Filename,
			"size":       record.Size,
			"backupType": record.BackupType,
			"createdAt":  record.CreatedAt,
		},
	})
}

func (c *BackupController) GetBackupList(ctx *gin.Context) {
	userID, _ := ctx.Get("user_id")
	page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(ctx.DefaultQuery("pageSize", "10"))

	response, err := c.service.GetBackupList(userID.(uint), page, pageSize)
	if err != nil {
		ctx.JSON(http.StatusInternalServerError, gin.H{
			"code":    500,
			"message": "获取备份列表失败: " + err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"code":    200,
		"message": "success",
		"data":    response,
	})
}

func (c *BackupController) RestoreBackup(ctx *gin.Context) {
	userID, _ := ctx.Get("user_id")
	backupID, _ := strconv.ParseUint(ctx.Param("id"), 10, 64)

	if err := c.service.RestoreBackup(uint(backupID), userID.(uint)); err != nil {
		ctx.JSON(http.StatusInternalServerError, gin.H{
			"code":    500,
			"message": "恢复备份失败: " + err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"code":    200,
		"message": "恢复成功",
	})
}

func (c *BackupController) DeleteBackup(ctx *gin.Context) {
	userID, _ := ctx.Get("user_id")
	backupID, _ := strconv.ParseUint(ctx.Param("id"), 10, 64)

	if err := c.service.DeleteBackup(uint(backupID), userID.(uint)); err != nil {
		ctx.JSON(http.StatusInternalServerError, gin.H{
			"code":    500,
			"message": "删除备份失败: " + err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"code":    200,
		"message": "删除成功",
	})
}