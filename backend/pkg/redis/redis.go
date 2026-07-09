package redis

import (
	"context"
	"fmt"
	"log"

	"rehabilitation-assistant/config"

	"github.com/go-redis/redis/v8"
)

// InitRedis 初始化Redis连接
func InitRedis(cfg *config.Config) *redis.Client {
	if cfg.RedisHost == "" || cfg.RedisHost == "none" || cfg.RedisHost == "disabled" {
		log.Println("Redis未配置，使用内存缓存模式")
		return nil
	}

	rdb := redis.NewClient(&redis.Options{
		Addr:     fmt.Sprintf("%s:%s", cfg.RedisHost, cfg.RedisPort),
		Password: cfg.RedisPassword,
		DB:       cfg.RedisDB,
	})

	ctx := context.Background()
	if err := rdb.Ping(ctx).Err(); err != nil {
		log.Printf("Redis连接失败: %v，将使用内存缓存", err)
		return nil
	}

	log.Println("Redis连接成功")
	return rdb
}
