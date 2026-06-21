package handler

import (
	"net/http"
	"strconv"

	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
)

// TaskHandler 任务处理器
type TaskHandler struct {
	taskService *service.TaskService
}

// NewTaskHandler 创建任务处理器
func NewTaskHandler(taskService *service.TaskService) *TaskHandler {
	return &TaskHandler{taskService: taskService}
}

// GetList 获取任务列表
func (h *TaskHandler) GetList(c *gin.Context) {
	userID := c.GetInt64("user_id")

	tasks, err := h.taskService.GetList(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"list":  tasks,
		"total": len(tasks),
	}))
}

// Create 创建任务
func (h *TaskHandler) Create(c *gin.Context) {
	userID := c.GetInt64("user_id")

	var req service.CreateTaskRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	task, err := h.taskService.Create(userID, &req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(gin.H{
		"id": task.ID,
	}))
}

// Update 更新任务
func (h *TaskHandler) Update(c *gin.Context) {
	userID := c.GetInt64("user_id")
	taskID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	var req service.UpdateTaskRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "参数错误"))
		return
	}

	if err := h.taskService.Update(userID, taskID, &req); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// Delete 删除任务
func (h *TaskHandler) Delete(c *gin.Context) {
	userID := c.GetInt64("user_id")
	taskID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	if err := h.taskService.Delete(userID, taskID); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}

// Complete 完成任务
func (h *TaskHandler) Complete(c *gin.Context) {
	userID := c.GetInt64("user_id")
	taskID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, utils.ErrorResponse(400, "无效的ID"))
		return
	}

	if err := h.taskService.Complete(userID, taskID); err != nil {
		c.JSON(http.StatusInternalServerError, utils.ErrorResponse(500, err.Error()))
		return
	}

	c.JSON(http.StatusOK, utils.SuccessResponse(nil))
}
