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
	rdb := redis.NewClient(&redis.Options{
		Addr:     fmt.Sprintf("%s:%s", cfg.RedisHost, cfg.RedisPort),
		Password: cfg.RedisPassword,
		DB:       cfg.RedisDB,
	})

	// 测试连接
	ctx := context.Background()
	if err := rdb.Ping(ctx).Err(); err != nil {
		log.Printf("Redis连接失败: %v，将使用内存缓存", err)
	} else {
		log.Println("Redis连接成功")
	}

	return rdb
}
