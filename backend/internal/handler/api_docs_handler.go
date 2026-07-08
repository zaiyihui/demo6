package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

type APIDocsHandler struct{}

func NewAPIDocsHandler() *APIDocsHandler {
	return &APIDocsHandler{}
}

type APIDoc struct {
	Version     string        `json:"version"`
	Title       string        `json:"title"`
	Description string        `json:"description"`
	Endpoints   []EndpointDoc `json:"endpoints"`
}

type EndpointDoc struct {
	Method      string        `json:"method"`
	Path        string        `json:"path"`
	Description string        `json:"description"`
	Auth        bool          `json:"auth"`
	Request     *RequestDoc   `json:"request,omitempty"`
	Response    *ResponseDoc  `json:"response,omitempty"`
	ErrorCodes  []ErrorCode   `json:"error_codes,omitempty"`
}

type RequestDoc struct {
	ContentType string                 `json:"content_type"`
	Parameters  []ParameterDoc         `json:"parameters,omitempty"`
	Body        map[string]interface{} `json:"body,omitempty"`
}

type ResponseDoc struct {
	ContentType string                 `json:"content_type"`
	StatusCodes []int                  `json:"status_codes"`
	Example     map[string]interface{} `json:"example,omitempty"`
}

type ParameterDoc struct {
	Name        string      `json:"name"`
	Type        string      `json:"type"`
	Location    string      `json:"location"`
	Required    bool        `json:"required"`
	Description string      `json:"description"`
	Example     interface{} `json:"example,omitempty"`
}

type ErrorCode struct {
	Code    int    `json:"code"`
	Message string `json:"message"`
	Reason  string `json:"reason"`
}

func (h *APIDocsHandler) GetDocs(c *gin.Context) {
	docs := APIDoc{
		Version:     "1.0.0",
		Title:       "康复陪伴助手 API",
		Description: "康复陪伴助手后端API文档",
		Endpoints: []EndpointDoc{
			{
				Method:      "POST",
				Path:        "/api/v1/auth/login",
				Description: "手机号验证码登录",
				Auth:        false,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"phone": "13800138000",
						"code":  "123456",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
					Example: map[string]interface{}{
						"code": 0,
						"message": "success",
						"data": map[string]interface{}{
							"token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
							"refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
							"user": map[string]interface{}{
								"id": 1,
								"nickname": "用户8000",
								"phone": "13800138000",
							},
						},
					},
				},
				ErrorCodes: []ErrorCode{
					{Code: 400, Message: "参数错误", Reason: "缺少必填参数"},
					{Code: 401, Message: "验证码错误或已过期", Reason: "验证码不正确或已失效"},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/auth/register",
				Description: "用户注册",
				Auth:        false,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"username": "testuser",
						"password": "Test1234",
						"phone":    "13800138000",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
				ErrorCodes: []ErrorCode{
					{Code: 400, Message: "用户名已被注册", Reason: "用户名重复"},
					{Code: 400, Message: "手机号已被注册", Reason: "手机号重复"},
					{Code: 400, Message: "密码长度至少8位", Reason: "密码不符合要求"},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/auth/password_login",
				Description: "密码登录",
				Auth:        false,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"username": "testuser",
						"password": "Test1234",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
				ErrorCodes: []ErrorCode{
					{Code: 401, Message: "账号或密码错误", Reason: "认证失败"},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/auth/refresh_token",
				Description: "刷新Token",
				Auth:        false,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
				ErrorCodes: []ErrorCode{
					{Code: 401, Message: "无效的刷新Token", Reason: "Token过期或无效"},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/auth/logout",
				Description: "退出登录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/user/profile",
				Description: "获取用户信息",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
					Example: map[string]interface{}{
						"code": 0,
						"message": "success",
						"data": map[string]interface{}{
							"id": 1,
							"nickname": "用户8000",
							"avatar": "",
							"phone": "13800138000",
						},
					},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/user/profile",
				Description: "更新用户信息",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"nickname": "新昵称",
						"avatar": "",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/user/mode",
				Description: "切换用户模式(标准/长辈)",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"mode": "elder",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/dashboard",
				Description: "获取仪表盘数据(聚合接口)",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
					Example: map[string]interface{}{
						"code": 0,
						"message": "success",
						"data": map[string]interface{}{
							"user": map[string]interface{}{},
							"today_medications": []interface{}{},
							"tasks": []interface{}{},
							"progress": map[string]interface{}{},
							"latest_medical_record": map[string]interface{}{},
						},
					},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/medications",
				Description: "获取用药列表",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/medications",
				Description: "添加用药记录",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"name": "阿司匹林",
						"dosage": "100mg",
						"frequency": "每日一次",
						"instructions": "饭后服用",
						"start_date": "2024-01-01",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/medications/:id",
				Description: "更新用药记录",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"name": "阿司匹林",
						"dosage": "200mg",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "DELETE",
				Path:        "/api/v1/medications/:id",
				Description: "删除用药记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/medications/:id/take",
				Description: "标记用药已服用",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/medications/today",
				Description: "获取今日用药",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/medications/interactions",
				Description: "检查药物相互作用",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/tasks",
				Description: "获取任务列表",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/tasks",
				Description: "创建任务",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"title": "康复训练",
						"description": "每天半小时康复训练",
						"due_date": "2024-01-10",
						"completed": false,
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/tasks/:id",
				Description: "更新任务",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "DELETE",
				Path:        "/api/v1/tasks/:id",
				Description: "删除任务",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/tasks/:id/complete",
				Description: "标记任务完成",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/progress",
				Description: "获取康复进度",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/progress",
				Description: "更新康复进度",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"pain_level": 3,
						"activity_level": "medium",
						"mood": "good",
						"note": "感觉不错",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/symptoms",
				Description: "获取症状记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/symptoms",
				Description: "添加症状记录",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"name": "头痛",
						"severity": "轻度",
						"description": "轻微头痛",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/symptoms/:id",
				Description: "更新症状记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "DELETE",
				Path:        "/api/v1/symptoms/:id",
				Description: "删除症状记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/symptoms/stats",
				Description: "获取症状统计",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/surgery",
				Description: "获取手术记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/surgery",
				Description: "添加手术记录",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"type": "膝关节置换手术",
						"date": "2024-01-01",
						"hospital": "三甲医院",
						"doctor": "张医生",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "PUT",
				Path:        "/api/v1/surgery/:id",
				Description: "更新手术记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "DELETE",
				Path:        "/api/v1/surgery/:id",
				Description: "删除手术记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/family",
				Description: "获取亲友列表",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/family",
				Description: "添加亲友",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "application/json",
					Body: map[string]interface{}{
						"name": "张三",
						"phone": "13900139000",
						"relation": "父亲",
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "DELETE",
				Path:        "/api/v1/family/:id",
				Description: "删除亲友",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/family/:family_id/progress",
				Description: "获取亲友康复进度",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/medical/upload",
				Description: "上传医疗记录",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "multipart/form-data",
					Parameters: []ParameterDoc{
						{
							Name: "file",
							Type: "file",
							Location: "form",
							Required: true,
							Description: "医疗记录文件",
						},
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/medical/records",
				Description: "获取医疗记录列表",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/medical/records/:id",
				Description: "获取医疗记录详情",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "DELETE",
				Path:        "/api/v1/medical/records/:id",
				Description: "删除医疗记录",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/medical/voice",
				Description: "语音录入医疗记录",
				Auth:        true,
				Request: &RequestDoc{
					ContentType: "multipart/form-data",
					Parameters: []ParameterDoc{
						{
							Name: "audio",
							Type: "file",
							Location: "form",
							Required: true,
							Description: "音频文件",
						},
					},
				},
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/api/v1/backup",
				Description: "获取备份列表",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/backup",
				Description: "创建备份",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "POST",
				Path:        "/api/v1/backup/restore/:id",
				Description: "恢复备份",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "DELETE",
				Path:        "/api/v1/backup/:id",
				Description: "删除备份",
				Auth:        true,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
				},
			},
			{
				Method:      "GET",
				Path:        "/health",
				Description: "健康检查",
				Auth:        false,
				Response: &ResponseDoc{
					ContentType: "application/json",
					StatusCodes: []int{200},
					Example: map[string]interface{}{
						"status": "ok",
					},
				},
			},
		},
	}

	c.JSON(http.StatusOK, docs)
}

func (h *APIDocsHandler) GetOpenAPI(c *gin.Context) {
	openapi := map[string]interface{}{
		"openapi": "3.0.0",
		"info": map[string]interface{}{
			"title": "康复陪伴助手 API",
			"description": "康复陪伴助手后端API文档",
			"version": "1.0.0",
		},
		"servers": []interface{}{
			map[string]interface{}{
				"url": "http://localhost:8086",
				"description": "开发环境",
			},
		},
		"paths": map[string]interface{}{
			"/api/v1/auth/login": map[string]interface{}{
				"post": map[string]interface{}{
					"summary": "手机号验证码登录",
					"requestBody": map[string]interface{}{
						"required": true,
						"content": map[string]interface{}{
							"application/json": map[string]interface{}{
								"schema": map[string]interface{}{
									"type": "object",
									"properties": map[string]interface{}{
										"phone": map[string]interface{}{"type": "string"},
										"code": map[string]interface{}{"type": "string"},
									},
									"required": []interface{}{"phone", "code"},
								},
							},
						},
					},
					"responses": map[string]interface{}{
						"200": map[string]interface{}{
							"description": "成功",
						},
					},
				},
			},
		},
	}

	c.JSON(http.StatusOK, openapi)
}
