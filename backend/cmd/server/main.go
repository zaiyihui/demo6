package main

import (
	"log"
	"os"
	"os/signal"
	"syscall"

	"rehabilitation-assistant/config"
	"rehabilitation-assistant/internal/handler"
	"rehabilitation-assistant/internal/middleware"
	"rehabilitation-assistant/internal/repository"
	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/database"
	"rehabilitation-assistant/pkg/redis"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
)

func main() {
	// 加载 .env 文件
	if err := godotenv.Load(); err != nil {
		log.Println("未找到 .env 文件，使用环境变量或默认配置")
	}

	// 加载配置
	cfg := config.LoadConfig()

	// 安全检查：关键配置必须设置
	if cfg.JWTSecret == "" {
		log.Fatal("错误: JWT_SECRET 环境变量未设置")
	}
	if cfg.EncryptionKey == "" {
		log.Fatal("错误: ENCRYPTION_KEY 环境变量未设置")
	}

	// 初始化加密密钥（32字节用于AES-256）
	if err := utils.InitEncryption(cfg.EncryptionKey); err != nil {
		log.Printf("警告: 加密密钥初始化失败: %v，将使用默认密钥（仅用于开发）", err)
	}

	// 初始化数据库
	db, err := database.InitDB(cfg)
	if err != nil {
		log.Fatalf("数据库初始化失败: %v", err)
	}
	log.Println("数据库连接成功")

	// 初始化Redis
	rdb := redis.InitRedis(cfg)
	log.Println("Redis连接成功")

	// 初始化限流器
	rateLimiter := middleware.NewDefaultRateLimiter()
	strictRateLimiter := middleware.NewStrictRateLimiter()

	// 自动迁移数据库表
	if err := database.AutoMigrate(db); err != nil {
		log.Fatalf("数据库迁移失败: %v", err)
	}
	log.Println("数据库迁移完成")

	// 初始化存储
	if err := os.MkdirAll(cfg.UploadDir, 0755); err != nil {
		log.Fatalf("创建上传目录失败: %v", err)
	}

	// 初始化Repository层
	userRepo := repository.NewUserRepository(db)
	medicationRepo := repository.NewMedicationRepository(db)
	taskRepo := repository.NewTaskRepository(db)
	medicalRepo := repository.NewMedicalRepository(db)
	progressRepo := repository.NewProgressRepository(db)
	familyRepo := repository.NewFamilyRepository(db)
	smsRepo := repository.NewSMSRepository(db)
	surgeryRepo := repository.NewSurgeryRepository(db)
	symptomRepo := repository.NewSymptomRepository(db)

	// 初始化Service层
	authService := service.NewAuthService(userRepo, smsRepo, rdb, cfg)
	userService := service.NewUserService(userRepo)
	medicationService := service.NewMedicationService(medicationRepo, rdb)
	taskService := service.NewTaskService(taskRepo, rdb)
	medicalService := service.NewMedicalService(medicalRepo, cfg)
	progressService := service.NewProgressService(progressRepo)
	familyService := service.NewFamilyService(familyRepo, userRepo, progressRepo)
	surgeryService := service.NewSurgeryService(surgeryRepo)
	symptomService := service.NewSymptomService(symptomRepo)
	dashboardService := service.NewDashboardService(userRepo, medicationRepo, taskRepo, progressRepo, medicalRepo, rdb)

	// 初始化Handler层
	authHandler := handler.NewAuthHandler(authService)
	userHandler := handler.NewUserHandler(userService)
	medicationHandler := handler.NewMedicationHandler(medicationService)
	taskHandler := handler.NewTaskHandler(taskService)
	medicalHandler := handler.NewMedicalHandler(medicalService)
	progressHandler := handler.NewProgressHandler(progressService)
	familyHandler := handler.NewFamilyHandler(familyService)
	surgeryHandler := handler.NewSurgeryHandler(surgeryService)
	symptomHandler := handler.NewSymptomHandler(symptomService)
	dashboardHandler := handler.NewDashboardHandler(dashboardService)

	// 设置Gin模式
	gin.SetMode(gin.ReleaseMode)

	// 创建Gin引擎
	r := gin.New()
	r.Use(middleware.Logger())  // 统一日志中间件
	r.Use(gin.Recovery())

	// 全局限流中间件
	r.Use(middleware.RateLimitMiddleware(rateLimiter))

	// CORS 跨域配置
	r.Use(func(c *gin.Context) {
		c.Header("Access-Control-Allow-Origin", "*")
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Origin, Content-Type, Authorization, X-Requested-With")
		c.Header("Access-Control-Expose-Headers", "Content-Length, Content-Type")
		c.Header("Access-Control-Max-Age", "86400")

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}
		c.Next()
	})

	// 静态文件服务
	r.Static("/uploads", cfg.UploadDir)

	// API路由组
	api := r.Group("/api/v1")
	{
		// 认证路由(不需要token)
		auth := api.Group("/auth")
		{
			auth.POST("/send_sms", middleware.RateLimitMiddleware(strictRateLimiter), authHandler.SendSMS) // 严格限流
			auth.POST("/login", authHandler.Login)
			auth.POST("/third_party_login", authHandler.ThirdPartyLogin) // 预留第三方登录
			auth.POST("/register", authHandler.Register)
			auth.POST("/password_login", authHandler.PasswordLogin)
			auth.POST("/refresh_token", authHandler.RefreshToken) // 刷新Token
		}

		// 需要token认证的路由
		protected := api.Group("")
		protected.Use(middleware.AuthMiddleware(cfg.JWTSecret))
		{
			// 用户相关
			user := protected.Group("/user")
			{
				user.GET("/profile", userHandler.GetProfile)
				user.PUT("/profile", userHandler.UpdateProfile)
				user.PUT("/mode", userHandler.SwitchMode)
			}

			// 医嘱相关
			medical := protected.Group("/medical")
			{
				medical.POST("/upload", medicalHandler.Upload)
				medical.POST("/voice", medicalHandler.Voice)
				medical.POST("/parse/:id", medicalHandler.Parse)
				medical.GET("/records", medicalHandler.GetRecords)
				medical.GET("/records/:id", medicalHandler.GetRecordDetail)
				medical.DELETE("/records/:id", medicalHandler.Delete)
			}

			// 用药相关
			medication := protected.Group("/medications")
			{
				medication.GET("", medicationHandler.GetList)
				medication.POST("", medicationHandler.Create)
				medication.PUT("/:id", medicationHandler.Update)
				medication.DELETE("/:id", medicationHandler.Delete)
				medication.POST("/:id/take", medicationHandler.Take)
				medication.GET("/today", medicationHandler.GetToday)
			}

			// 任务相关
			tasks := protected.Group("/tasks")
			{
				tasks.GET("", taskHandler.GetList)
				tasks.POST("", taskHandler.Create)
				tasks.PUT("/:id", taskHandler.Update)
				tasks.DELETE("/:id", taskHandler.Delete)
				tasks.PUT("/:id/complete", taskHandler.Complete)
			}

			// 康复进度
			protected.GET("/progress", progressHandler.Get)
			protected.PUT("/progress", progressHandler.Update)

			// 仪表盘聚合接口
			protected.GET("/dashboard", dashboardHandler.GetDashboard)

			// 手术记录
			surgery := protected.Group("/surgery")
			{
				surgery.GET("", surgeryHandler.GetList)
				surgery.GET("/:id", surgeryHandler.GetByID)
				surgery.POST("", surgeryHandler.Create)
				surgery.PUT("/:id", surgeryHandler.Update)
				surgery.DELETE("/:id", surgeryHandler.Delete)
			}

			// 症状记录
			symptoms := protected.Group("/symptoms")
			{
				symptoms.GET("", symptomHandler.GetList)
				symptoms.POST("", symptomHandler.Create)
				symptoms.PUT("/:id", symptomHandler.Update)
				symptoms.DELETE("/:id", symptomHandler.Delete)
			}

			// 亲友管理
			family := protected.Group("/family")
			{
				family.GET("", familyHandler.GetList)
				family.POST("", familyHandler.Add)
				family.DELETE("/:id", familyHandler.Remove)
				family.GET("/:family_id/progress", familyHandler.GetFamilyProgress)
			}

			// 数据备份
			protected.GET("/backup", func(c *gin.Context) {
				c.JSON(200, gin.H{"code": 0, "message": "备份功能开发中", "data": gin.H{
					"last_backup_at": "2024-01-01T00:00:00Z",
					"status":         "completed",
				}})
			})
			protected.POST("/backup", func(c *gin.Context) {
				c.JSON(200, gin.H{"code": 0, "message": "备份已启动"})
			})
		}
	}

	// 健康检查
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok"})
	})

	// 启动服务器
	go func() {
		log.Printf("服务器启动在端口 %s", cfg.ServerPort)
		if err := r.Run(":" + cfg.ServerPort); err != nil {
			log.Fatalf("服务器启动失败: %v", err)
		}
	}()

	// 优雅关闭
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	log.Println("服务器正在关闭...")
}
