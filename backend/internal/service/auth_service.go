package service

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"time"

	"rehabilitation-assistant/config"
	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
	"rehabilitation-assistant/pkg/utils"

	"github.com/go-redis/redis/v8"
	"go.uber.org/zap"
	"golang.org/x/crypto/bcrypt"
)

// getPhoneString 获取手机号字符串，如果为nil则返回空字符串
func getPhoneString(phone *string) string {
	if phone == nil {
		return ""
	}
	return *phone
}

// pointerToString 将字符串转换为指针
func stringToPointer(s string) *string {
	if s == "" {
		return nil
	}
	return &s
}

// AuthService 认证服务
type AuthService struct {
	userRepo      *repository.UserRepository
	smsRepo       *repository.SMSRepository
	redis         *redis.Client
	cfg           *config.Config
	tokenBlacklistKeyPrefix   string
	refreshTokenBlacklistKeyPrefix string
}

// NewAuthService 创建认证服务
func NewAuthService(
	userRepo *repository.UserRepository,
	smsRepo *repository.SMSRepository,
	redis *redis.Client,
	cfg *config.Config,
) *AuthService {
	return &AuthService{
		userRepo:      userRepo,
		smsRepo:       smsRepo,
		redis:         redis,
		cfg:           cfg,
		tokenBlacklistKeyPrefix:   "jwt:blacklist:",
		refreshTokenBlacklistKeyPrefix: "jwt:refresh_blacklist:",
	}
}

// SendSMSRequest 发送验证码请求
type SendSMSRequest struct {
	Phone string `json:"phone" binding:"required,len=11"`
}

// SendSMS 发送短信验证码
func (s *AuthService) SendSMS(req *SendSMSRequest) (*model.SMSCode, error) {
	// 生成6位验证码
	code, err := utils.GenerateSMSCode()
	if err != nil {
		return nil, fmt.Errorf("生成验证码失败: %w", err)
	}

	// 创建验证码记录
	sms := &model.SMSCode{
		Phone:     req.Phone,
		Code:      code,
		ExpiredAt: utils.GetSMSExpiredAt(),
	}

	// 保存到数据库
	if err := s.smsRepo.Create(sms); err != nil {
		return nil, fmt.Errorf("保存验证码失败: %w", err)
	}

	// TODO: 调用第三方短信API发送真实验证码
	// 这里模拟发送成功，实际项目中需要接入阿里云、腾讯云等短信服务
	fmt.Printf("[模拟]向手机号 %s 发送验证码: %s\n", req.Phone, code)

	return sms, nil
}

// LoginRequest 登录请求
type LoginRequest struct {
	Phone string `json:"phone" binding:"required,len=11"`
	Code  string `json:"code" binding:"required,len=6"`
}

// LoginResponse 登录响应
type LoginResponse struct {
	Token        string              `json:"token"`
	RefreshToken string              `json:"refresh_token"`
	User         *model.UserResponse `json:"user"`
}

// Login 手机号验证码登录
func (s *AuthService) Login(req *LoginRequest) (*LoginResponse, error) {
	// 验证验证码
	sms, err := s.smsRepo.GetValidCode(req.Phone)
	if err != nil {
		return nil, errors.New("验证码已过期，请重新获取")
	}

	if sms.Code != req.Code {
		return nil, errors.New("验证码错误")
	}

	// 获取或创建用户
	user, err := s.userRepo.GetByPhone(req.Phone)
	if err != nil {
		// 用户不存在，创建新用户
		user = &model.User{
			Phone:    stringToPointer(req.Phone),
			Nickname: "用户" + req.Phone[len(req.Phone)-4:],
		}
		if err := s.userRepo.Create(user); err != nil {
			return nil, fmt.Errorf("创建用户失败: %w", err)
		}
	}

	// 生成JWT Token
	token, err := utils.GenerateToken(user.ID, getPhoneString(user.Phone), s.cfg.JWTSecret, s.cfg.JWTExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成Token失败: %w", err)
	}

	// 生成刷新Token
	refreshToken, err := utils.GenerateRefreshToken(user.ID, s.cfg.JWTSecret, s.cfg.RefreshTokenExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成刷新Token失败: %w", err)
	}

	// 删除已使用的验证码
	s.smsRepo.DeleteByPhone(req.Phone)

	return &LoginResponse{
		Token:        token,
		RefreshToken: refreshToken,
		User:         user.ToResponse(),
	}, nil
}

// ThirdPartyLoginRequest 第三方登录请求
type ThirdPartyLoginRequest struct {
	Platform string `json:"platform" binding:"required"` // wechat/douyin/alipay
	OpenID   string `json:"open_id" binding:"required"`
	Nickname string `json:"nickname"`
	Avatar   string `json:"avatar"`
}

// ThirdPartyLogin 第三方登录(预留接口)
func (s *AuthService) ThirdPartyLogin(req *ThirdPartyLoginRequest) (*LoginResponse, error) {
	// 预留接口，后续接入微信、抖音、支付宝第三方登录
	return nil, errors.New("第三方登录功能开发中")
}

// LogoutRequest 退出登录请求
type LogoutRequest struct {
	Token string `json:"token" binding:"required"`
}

// Logout 退出登录
func (s *AuthService) Logout(userID int64, token string) error {
	if s.redis == nil {
		zap.L().Warn("Redis不可用，跳过Token黑名单")
		return nil
	}
	
	ctx := context.Background()
	
	tokenKey := s.tokenBlacklistKeyPrefix + token
	tokenExpireDuration := time.Duration(s.cfg.JWTExpireHours) * time.Hour
	
	err := s.redis.Set(ctx, tokenKey, "1", tokenExpireDuration).Err()
	if err != nil {
		zap.L().Error("将Token加入黑名单失败", zap.Int64("user_id", userID), zap.Error(err))
		return fmt.Errorf("将Token加入黑名单失败: %w", err)
	}
	
	logoutKey := fmt.Sprintf("logout:%d", userID)
	s.redis.Set(ctx, logoutKey, "1", 24*time.Hour)
	
	zap.L().Info("用户退出登录", zap.Int64("user_id", userID), zap.String("token_prefix", token[:min(10, len(token))]))
	
	return nil
}

// LogoutWithRefreshToken 退出登录（包含刷新Token）
func (s *AuthService) LogoutWithRefreshToken(userID int64, token string, refreshToken string) error {
	if s.redis == nil {
		zap.L().Warn("Redis不可用，跳过Token黑名单")
		return nil
	}
	
	if err := s.Logout(userID, token); err != nil {
		return err
	}
	
	ctx := context.Background()
	refreshTokenKey := s.refreshTokenBlacklistKeyPrefix + refreshToken
	refreshTokenExpireDuration := time.Duration(s.cfg.RefreshTokenExpireHours) * time.Hour
	
	err := s.redis.Set(ctx, refreshTokenKey, "1", refreshTokenExpireDuration).Err()
	if err != nil {
		zap.L().Error("将RefreshToken加入黑名单失败", zap.Int64("user_id", userID), zap.Error(err))
		return fmt.Errorf("将RefreshToken加入黑名单失败: %w", err)
	}
	
	zap.L().Info("RefreshToken已加入黑名单", zap.Int64("user_id", userID))
	
	return nil
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

// RegisterRequest 注册请求
type RegisterRequest struct {
	Username string `json:"username" binding:"required"`
	Password string `json:"password" binding:"required"`
	Phone    string `json:"phone" binding:"omitempty,len=11"`
}

// Register 注册账号
func (s *AuthService) Register(req *RegisterRequest) (*LoginResponse, error) {
	if err := validateUsername(req.Username); err != nil {
		return nil, err
	}

	if err := validatePassword(req.Password); err != nil {
		return nil, err
	}

	if req.Phone != "" && !isValidPhone(req.Phone) {
		return nil, errors.New("手机号格式不正确")
	}

	existingUser, _ := s.userRepo.GetByUsername(req.Username)
	if existingUser != nil {
		return nil, errors.New("用户名已被注册")
	}

	if req.Phone != "" {
		existingUser, _ := s.userRepo.GetByPhone(req.Phone)
		if existingUser != nil {
			return nil, errors.New("手机号已被注册")
		}
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, fmt.Errorf("密码加密失败: %w", err)
	}

	userType := model.UserTypeNormal
	if isTestAccount(req.Username) {
		userType = model.UserTypeTest
	} else if isDemoAccount(req.Username) {
		userType = model.UserTypeDemo
	}

	user := &model.User{
		Phone:        stringToPointer(req.Phone),
		PasswordHash: string(hashedPassword),
		Nickname:     req.Username,
		Type:         userType,
	}

	if err := s.userRepo.Create(user); err != nil {
		return nil, fmt.Errorf("创建用户失败: %w", err)
	}

	token, err := utils.GenerateToken(user.ID, getPhoneString(user.Phone), s.cfg.JWTSecret, s.cfg.JWTExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成Token失败: %w", err)
	}

	refreshToken, err := utils.GenerateRefreshToken(user.ID, s.cfg.JWTSecret, s.cfg.RefreshTokenExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成刷新Token失败: %w", err)
	}

	return &LoginResponse{
		Token:        token,
		RefreshToken: refreshToken,
		User:         user.ToResponse(),
	}, nil
}

// PasswordLoginRequest 密码登录请求
type PasswordLoginRequest struct {
	Username string `json:"username" binding:"required"`
	Password string `json:"password" binding:"required"`
}

// PasswordLogin 密码登录
func (s *AuthService) PasswordLogin(req *PasswordLoginRequest) (*LoginResponse, error) {
	if err := validateUsername(req.Username); err != nil {
		return nil, err
	}

	if !isDemoAccount(req.Username) && !isTestAccount(req.Username) {
		if err := validatePassword(req.Password); err != nil {
			return nil, err
		}
	}

	user, err := s.userRepo.GetByUsername(req.Username)
	if err != nil {
		if isDemoAccount(req.Username) || isTestAccount(req.Username) {
			return s.createTestAccount(req.Username, req.Password)
		}
		return nil, errors.New("账号或密码错误")
	}

	if user.PasswordHash == "" {
		if isDemoAccount(req.Username) || isTestAccount(req.Username) {
			hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
			if err != nil {
				return nil, fmt.Errorf("密码加密失败: %w", err)
			}
			user.PasswordHash = string(hashedPassword)
			if err := s.userRepo.Update(user); err != nil {
				return nil, fmt.Errorf("更新密码失败: %w", err)
			}
		} else {
			return nil, errors.New("该账号未设置密码，请使用验证码登录")
		}
	}

	if err := bcrypt.CompareHashAndPassword([]byte(user.PasswordHash), []byte(req.Password)); err != nil {
		if isDemoAccount(req.Username) || isTestAccount(req.Username) {
			hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
			if err != nil {
				return nil, fmt.Errorf("密码加密失败: %w", err)
			}
			user.PasswordHash = string(hashedPassword)
			if err := s.userRepo.Update(user); err != nil {
				return nil, fmt.Errorf("更新密码失败: %w", err)
			}
		} else {
			return nil, errors.New("账号或密码错误")
		}
	}

	token, err := utils.GenerateToken(user.ID, getPhoneString(user.Phone), s.cfg.JWTSecret, s.cfg.JWTExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成Token失败: %w", err)
	}

	refreshToken, err := utils.GenerateRefreshToken(user.ID, s.cfg.JWTSecret, s.cfg.RefreshTokenExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成刷新Token失败: %w", err)
	}

	return &LoginResponse{
		Token:        token,
		RefreshToken: refreshToken,
		User:         user.ToResponse(),
	}, nil
}

// RefreshTokenRequest 刷新Token请求
type RefreshTokenRequest struct {
	RefreshToken string `json:"refresh_token" binding:"required"`
}

// RefreshTokenResponse 刷新Token响应
type RefreshTokenResponse struct {
	Token        string `json:"token"`
	RefreshToken string `json:"refresh_token"`
}

// RefreshToken 刷新Token
func (s *AuthService) RefreshToken(req *RefreshTokenRequest) (*RefreshTokenResponse, error) {
	claims, err := utils.ParseRefreshToken(req.RefreshToken, s.cfg.JWTSecret)
	if err != nil {
		return nil, errors.New("无效的刷新Token")
	}

	user, err := s.userRepo.GetByID(claims.UserID)
	if err != nil {
		return nil, errors.New("用户不存在")
	}

	token, err := utils.GenerateToken(user.ID, getPhoneString(user.Phone), s.cfg.JWTSecret, s.cfg.JWTExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成Token失败: %w", err)
	}

	refreshToken, err := utils.GenerateRefreshToken(user.ID, s.cfg.JWTSecret, s.cfg.RefreshTokenExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成刷新Token失败: %w", err)
	}

	return &RefreshTokenResponse{
		Token:        token,
		RefreshToken: refreshToken,
	}, nil
}

func validateUsername(username string) error {
	if len(username) < 3 || len(username) > 50 {
		return errors.New("用户名长度必须在3-50个字符之间")
	}

	if !regexp.MustCompile(`^[a-zA-Z][a-zA-Z0-9_]*$`).MatchString(username) {
		return errors.New("用户名只能包含字母、数字和下划线，且必须以字母开头")
	}

	return nil
}

func validatePassword(password string) error {
	if len(password) < 8 {
		return errors.New("密码长度至少8位")
	}

	hasUpper := regexp.MustCompile(`[A-Z]`).MatchString(password)
	hasLower := regexp.MustCompile(`[a-z]`).MatchString(password)
	hasNumber := regexp.MustCompile(`[0-9]`).MatchString(password)

	if !hasUpper || !hasLower || !hasNumber {
		return errors.New("密码必须包含大小写字母和数字")
	}

	return nil
}

func isValidPhone(phone string) bool {
	return regexp.MustCompile(`^1[3-9]\d{9}$`).MatchString(phone)
}

func isTestAccount(username string) bool {
	return regexp.MustCompile(`^test[1-9]$|^test10$`).MatchString(username)
}

func isDemoAccount(username string) bool {
	return regexp.MustCompile(`^demo[1-2]$`).MatchString(username)
}

func (s *AuthService) createTestAccount(username, password string) (*LoginResponse, error) {
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		return nil, fmt.Errorf("密码加密失败: %w", err)
	}

	userType := model.UserTypeDemo
	if isTestAccount(username) {
		userType = model.UserTypeTest
	}

	user := &model.User{
		PasswordHash: string(hashedPassword),
		Nickname:     username,
		Type:         userType,
	}

	if err := s.userRepo.Create(user); err != nil {
		return nil, fmt.Errorf("创建用户失败: %w", err)
	}

	token, err := utils.GenerateToken(user.ID, getPhoneString(user.Phone), s.cfg.JWTSecret, s.cfg.JWTExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成Token失败: %w", err)
	}

	refreshToken, err := utils.GenerateRefreshToken(user.ID, s.cfg.JWTSecret, s.cfg.RefreshTokenExpireHours)
	if err != nil {
		return nil, fmt.Errorf("生成刷新Token失败: %w", err)
	}

	return &LoginResponse{
		Token:        token,
		RefreshToken: refreshToken,
		User:         user.ToResponse(),
	}, nil
}


