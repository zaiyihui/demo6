package main

import (
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"rehabilitation-assistant/config"
	"rehabilitation-assistant/internal/controller"
	"rehabilitation-assistant/internal/handler"
	"rehabilitation-assistant/internal/middleware"
	"rehabilitation-assistant/internal/repository"
	"rehabilitation-assistant/internal/service"
	"rehabilitation-assistant/pkg/database"
	"rehabilitation-assistant/pkg/redis"
	"rehabilitation-assistant/pkg/utils"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
	"go.uber.org/zap"
)

func main() {
	// 初始化结构化日志
	middleware.InitLogger()
	logger := middleware.GetLogger()

	// 加载 .env 文件（支持从多个位置加载）
	for _, path := range []string{".env", "../.env", "../../.env", "./backend/.env"} {
		if err := godotenv.Load(path); err == nil {
			break
		}
	}

	// 加载配置
	cfg := config.LoadConfig()

	// 安全检查：关键配置必须设置
	var missingConfigs []string
	if cfg.JWTSecret == "" {
		missingConfigs = append(missingConfigs, "JWT_SECRET")
	}
	if len(cfg.JWTSecret) < 32 {
		logger.Fatal("错误: JWT_SECRET 长度至少32个字符")
	}
	if cfg.EncryptionKey == "" {
		logger.Warn("警告: ENCRYPTION_KEY 未设置，敏感数据将不加密存储")
	} else if len(cfg.EncryptionKey) != 32 {
		logger.Warn("警告: ENCRYPTION_KEY 长度不是32个字符，敏感数据将不加密存储")
		cfg.EncryptionKey = ""
	}
	if cfg.DBDriver == "mysql" {
		if cfg.DBHost == "" {
			missingConfigs = append(missingConfigs, "DB_HOST")
		}
		if cfg.DBUser == "" {
			missingConfigs = append(missingConfigs, "DB_USER")
		}
		if cfg.DBName == "" {
			missingConfigs = append(missingConfigs, "DB_NAME")
		}
	}
	if len(missingConfigs) > 0 {
		logger.Fatal("错误: 关键配置未设置", zap.Strings("missing", missingConfigs))
	}

	// 初始化加密密钥（32字节用于AES-256）
	if err := utils.InitEncryption(cfg.EncryptionKey); err != nil {
		logger.Fatal("错误: 加密密钥初始化失败", zap.Error(err))
	}

	// 初始化数据库
	db, err := database.InitDB(cfg)
	if err != nil {
		logger.Fatal("数据库初始化失败", zap.Error(err))
	}
	logger.Info("数据库连接成功")

	// 初始化Redis（可选）
	rdb := redis.InitRedis(cfg)
	if rdb == nil {
		logger.Warn("Redis不可用，将使用内存缓存模式")
	} else {
		logger.Info("Redis连接成功")
	}

	// 初始化限流器
	rateLimiter := middleware.NewDefaultRateLimiter()
	strictRateLimiter := middleware.NewStrictRateLimiter()

	// 初始化Token黑名单中间件
	blacklistMiddleware := middleware.NewBlacklistMiddleware(rdb)

	// 初始化迁移服务
	migrationService := service.NewMigrationService(db, "../database/migrations")
	if err := migrationService.Initialize(); err != nil {
		logger.Fatal("初始化迁移服务失败", zap.Error(err))
	}

	// 应用数据库迁移
	if err := migrationService.Migrate(); err != nil {
		logger.Fatal("数据库迁移失败", zap.Error(err))
	}
	logger.Info("数据库迁移完成")

	// 初始化存储
	if err := os.MkdirAll(cfg.UploadDir, 0755); err != nil {
		logger.Fatal("创建上传目录失败", zap.Error(err))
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
	apiDocsHandler := handler.NewAPIDocsHandler()

	backupService := service.NewBackupService(db, cfg)
	backupController := controller.NewBackupController(backupService)

	medicationInteractionService := service.NewMedicationInteractionService(repository.NewMedicationRepository(db))
	medicationInteractionHandler := handler.NewMedicationInteractionHandler(medicationInteractionService)

	// 设置Gin模式
	gin.SetMode(gin.ReleaseMode)

	// 创建Gin引擎
	r := gin.New()
	r.Use(middleware.Logger()) // 统一日志中间件
	r.Use(gin.Recovery())
	r.Use(middleware.RequestID()) // 请求ID追踪
	r.Use(middleware.ResponseTime()) // 响应时间日志

	// 全局限流中间件
	r.Use(middleware.RateLimitMiddleware(rateLimiter))

	// CORS 跨域配置
	r.Use(middleware.CORSMiddleware(cfg))

	// 静态文件服务
	r.Static("/uploads", cfg.UploadDir)

	// API路由组
	api := r.Group("/api/v1")
	{
		// API文档
		api.GET("/docs", apiDocsHandler.GetDocs)
		api.GET("/docs/openapi", apiDocsHandler.GetOpenAPI)

		// 认证路由(不需要token)
		auth := api.Group("/auth")
		{
			auth.POST("/send_sms", middleware.RateLimitMiddleware(strictRateLimiter), authHandler.SendSMS) // 严格限流
			auth.POST("/login", authHandler.Login)
			auth.POST("/third_party_login", authHandler.ThirdPartyLogin) // 预留第三方登录
			auth.POST("/register", authHandler.Register)
			auth.POST("/password_login", authHandler.PasswordLogin)
			auth.POST("/refresh_token", authHandler.RefreshToken) // 刷新Token
			auth.POST("/logout", authHandler.Logout)              // 退出登录
		}

		// 需要token认证的路由
		protected := api.Group("")
		protected.Use(middleware.AuthMiddleware(cfg.JWTSecret))
		protected.Use(blacklistMiddleware.CheckToken())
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
				medication.GET("/interactions", medicationInteractionHandler.CheckInteractions)
				medication.POST("/interactions/check", medicationInteractionHandler.CheckInteractionsByName)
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
				symptoms.GET("/stats", symptomHandler.GetStats)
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
			backup := protected.Group("/backup")
			{
				backup.GET("", backupController.GetBackupList)
				backup.POST("", backupController.CreateBackup)
				backup.POST("/restore/:id", backupController.RestoreBackup)
				backup.DELETE("/:id", backupController.DeleteBackup)
			}
		}
	}

	// 健康检查
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok"})
	})

	// 启动定时自动备份（每天凌晨1点）
	go func() {
		for {
			now := time.Now()
			nextBackup := time.Date(now.Year(), now.Month(), now.Day(), 1, 0, 0, 0, now.Location())
			if now.After(nextBackup) {
				nextBackup = nextBackup.Add(24 * time.Hour)
			}
			sleepDuration := nextBackup.Sub(now)
			logger.Info("下次自动备份将在", zap.Duration("duration", sleepDuration))
			time.Sleep(sleepDuration)
			backupService.AutoBackup()
		}
	}()

	// 启动服务器
	go func() {
		logger.Info("服务器启动", zap.String("port", cfg.ServerPort))
		srv := &http.Server{
			Addr:         ":" + cfg.ServerPort,
			Handler:      r,
			ReadTimeout:  30 * time.Second,
			WriteTimeout: 60 * time.Second,
			IdleTimeout:  120 * time.Second,
		}
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			logger.Fatal("服务器启动失败", zap.Error(err))
		}
	}()

	// 优雅关闭
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	logger.Info("服务器正在关闭...")
}
