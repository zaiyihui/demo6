# AI大模型集成部署指南

## 一、项目环境要求分析

### 1.1 现有技术栈

| 层级 | 技术 | 版本 | 说明 |
|------|------|------|------|
| 后端 | Go | 1.25.0 | 核心业务逻辑，Gin框架 |
| 前端 | Flutter | 3.0+ | 跨平台移动端应用 |
| 数据库 | MySQL | - | 结构化数据存储 |
| 缓存 | Redis | 8.x | 会话管理、数据缓存 |
| 语音 | speech_to_text | 6.6.0 | 语音识别 |
| 语音 | flutter_tts | 3.8.5 | 文字转语音 |

### 1.2 核心业务场景

- **并发症自查**：基于症状进行AI辅助分析
- **语音交互**：已具备语音识别和TTS能力
- **康复指导**：用药提醒、康复计划
- **健康记录**：症状记录、医疗报告管理

### 1.3 环境依赖

```bash
# Go后端
go 1.25.0
gin-gonic/gin v1.9.1
go-redis/redis/v8 v8.11.5
gorm.io/gorm v1.25.5

# AI服务（新增）
Python 3.10+
PyTorch/TensorFlow
FastAPI/Flask（推理API）
```

---

## 二、大模型选型建议

### 2.1 选型原则

1. **医疗领域能力**：优先选择具备医学知识的模型
2. **中文能力**：必须支持中文输入输出
3. **部署灵活性**：支持云端API和私有化部署
4. **数据隐私**：医疗数据合规要求高，优先选择可私有化部署的模型

### 2.2 推荐模型

#### 云端API方案（快速验证）

| 模型 | 提供商 | 优势 | 适用场景 |
|------|--------|------|----------|
| 通义千问医疗版 | 阿里云 | 医疗领域优化，中文能力强 | 症状分析、医疗问答 |
| 智谱GLM-Med | 智谱AI | 医学知识库丰富 | 并发症自查、用药建议 |
| 文心一言医疗版 | 百度 | 多模态能力，支持图片分析 | 医学报告解读 |
| GPT-4o | OpenAI | 综合能力最强 | 复杂推理、报告分析 |

#### 私有化部署方案（生产环境）

| 模型 | 大小 | 能力 | 部署要求 |
|------|------|------|----------|
| Qwen2-Med-7B | 7B | 中文医疗问答 | 16GB+ GPU |
| LLaMA-3-Med-8B | 8B | 多语言医疗 | 24GB+ GPU |
| Baichuan3-Med-7B | 7B | 中文医疗优化 | 16GB+ GPU |
| Mistral-Med-7B | 7B | 高效推理 | 16GB+ GPU |

#### 端侧轻量化方案（离线使用）

| 模型 | 大小 | 能力 | 适用场景 |
|------|------|------|----------|
| Qwen2-0.5B | 0.5B | 基础问答 | 简单对话 |
| Phi-3-mini | 3.8B | 轻量高效 | 症状识别 |

### 2.3 选型建议

```
阶段一（验证）：云端API（通义千问医疗版）
阶段二（内测）：私有化部署（Qwen2-Med-7B）
阶段三（生产）：混合架构（云端+私有+端侧）
```

---

## 三、模型适配与优化步骤

### 3.1 数据准备

```python
# 医疗领域微调数据格式示例
{
  "instruction": "根据患者症状分析可能的并发症",
  "input": "患者术后3天，出现发热38.5℃，伤口红肿，疼痛加剧",
  "output": "可能存在伤口感染，建议立即联系医生处理"
}
```

### 3.2 模型微调流程

```bash
# 1. 数据预处理
python scripts/data_preprocess.py \
  --input data/medical_data.json \
  --output data/train_data.jsonl

# 2. 模型微调（使用LoRA）
python scripts/finetune.py \
  --model Qwen2-Med-7B \
  --data data/train_data.jsonl \
  --lora_rank 8 \
  --epochs 3 \
  --batch_size 4

# 3. 模型合并
python scripts/merge_lora.py \
  --base_model Qwen2-Med-7B \
  --lora_model ./lora_weights \
  --output ./merged_model

# 4. 模型量化（减少显存占用）
python scripts/quantize.py \
  --model ./merged_model \
  --output ./quantized_model \
  --quantization 4bit
```

### 3.3 Prompt工程

```python
# 医疗场景通用Prompt模板
MEDICAL_PROMPT = """
你是一个专业的医疗康复助手，请根据患者信息提供专业建议。

患者信息：
- 手术类型：{surgery_type}
- 术后天数：{post_op_days}
- 当前症状：{symptoms}
- 用药情况：{medications}

请分析：
1. 当前症状的可能原因
2. 是否存在并发症风险
3. 建议的处理措施
4. 是否需要立即就医

注意：你的建议仅供参考，不能替代专业医生诊断。
"""
```

---

## 四、部署架构设计

### 4.1 整体架构

```
┌─────────────────────────────────────────────────────────────┐
│                     Flutter 前端                            │
│  [语音交互] [症状记录] [并发症自查] [康复指导]                │
└──────────────────────────┬──────────────────────────────────┘
                           │ HTTP API
┌──────────────────────────▼──────────────────────────────────┐
│                      Go 后端 (Gin)                          │
│  [业务逻辑] [认证鉴权] [数据存储] [API网关]                  │
└──────────────────────────┬──────────────────────────────────┘
                           │ gRPC / HTTP
┌──────────────────────────▼──────────────────────────────────┐
│                   AI 推理服务 (Python)                       │
│  [模型加载] [Prompt处理] [推理引擎] [结果缓存]               │
└──────────────────────────┬──────────────────────────────────┘
                           │ 本地调用
┌──────────────────────────▼──────────────────────────────────┐
│                     AI 模型文件                             │
│  [Qwen2-Med-7B] [LoRA权重] [量化模型]                      │
└─────────────────────────────────────────────────────────────┘
```

### 4.2 目录结构设计

```
backend/
├── internal/
│   ├── handler/
│   │   └── ai_handler.go        # AI接口处理
│   ├── service/
│   │   └── ai_service.go        # AI业务逻辑
│   └── client/
│       └── ai_client.go         # gRPC客户端
├── pkg/
│   └── ai/
│       ├── prompt.go            # Prompt模板
│       └── config.go            # AI配置
└── proto/
    └── ai_service.proto         # gRPC协议定义

ai_service/
├── main.py                      # FastAPI入口
├── api/
│   └── routes.py                # API路由
├── model/
│   ├── loader.py                # 模型加载
│   └── inference.py             # 推理逻辑
├── utils/
│   ├── prompt.py                # Prompt处理
│   └── cache.py                 # 结果缓存
└── config/
    └── settings.py              # 配置文件
```

### 4.3 gRPC协议定义

```protobuf
// proto/ai_service.proto
syntax = "proto3";

package ai;

service AIService {
  rpc AnalyzeSymptoms(SymptomRequest) returns (AnalysisResponse);
  rpc CheckComplication(ComplicationRequest) returns (CheckResponse);
  rpc GenerateRecoveryPlan(PlanRequest) returns (PlanResponse);
  rpc AnswerMedicalQuestion(QuestionRequest) returns (AnswerResponse);
}

message SymptomRequest {
  string patient_id = 1;
  string symptoms = 2;
  string surgery_type = 3;
  int32 post_op_days = 4;
  string medications = 5;
}

message AnalysisResponse {
  string analysis = 1;
  string risk_level = 2;
  repeated string suggestions = 3;
  bool need_doctor = 4;
}
```

---

## 五、API接口开发规范

### 5.1 后端API设计

```go
// internal/handler/ai_handler.go
type AIHandler struct {
    service *ai_service.AIService
}

// POST /api/v1/ai/analyze
func (h *AIHandler) AnalyzeSymptoms(c *gin.Context) {
    var req SymptomRequest
    if err := c.ShouldBindJSON(&req); err != nil {
        c.JSON(400, gin.H{"error": err.Error()})
        return
    }
    
    resp, err := h.service.AnalyzeSymptoms(req)
    if err != nil {
        c.JSON(500, gin.H{"error": "AI服务异常"})
        return
    }
    
    c.JSON(200, resp)
}

// POST /api/v1/ai/complication-check
func (h *AIHandler) CheckComplication(c *gin.Context) { ... }

// POST /api/v1/ai/recovery-plan
func (h *AIHandler) GenerateRecoveryPlan(c *gin.Context) { ... }

// POST /api/v1/ai/chat
func (h *AIHandler) Chat(c *gin.Context) { ... }
```

### 5.2 AI推理服务API

```python
# ai_service/api/routes.py
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="AI医疗推理服务")

class SymptomRequest(BaseModel):
    patient_id: str
    symptoms: str
    surgery_type: str
    post_op_days: int
    medications: str = ""

@app.post("/api/v1/analyze")
async def analyze_symptoms(req: SymptomRequest):
    result = await model.inference.analyze(req)
    return {
        "analysis": result.analysis,
        "risk_level": result.risk_level,
        "suggestions": result.suggestions,
        "need_doctor": result.need_doctor,
        "disclaimer": "本分析仅供参考，不能替代专业医生诊断"
    }
```

### 5.3 前端调用示例

```dart
// lib/services/ai_service.dart
class AIService {
  final Dio _dio = Dio();

  Future<SymptomAnalysis> analyzeSymptoms(SymptomAnalysisRequest request) async {
    final response = await _dio.post(
      '/api/v1/ai/analyze',
      data: request.toJson(),
    );
    return SymptomAnalysis.fromJson(response.data);
  }
}
```

---

## 六、性能测试指标

### 6.1 关键性能指标

| 指标 | 目标值 | 测量方法 |
|------|--------|----------|
| 推理延迟 | < 2秒 | 从请求到响应的时间 |
| QPS | > 50 | 每秒处理请求数 |
| 并发数 | > 100 | 同时处理的请求数 |
| 准确率 | > 85% | 与医生诊断的一致性 |
| 可用性 | 99.9% | 服务正常运行时间 |

### 6.2 测试方案

```bash
# 性能测试（使用locust）
locust -f tests/locustfile.py --host=http://localhost:8080

# 压力测试脚本
python tests/benchmark.py \
  --url http://localhost:8080/api/v1/ai/analyze \
  --concurrency 100 \
  --requests 1000
```

---

## 七、资源配置要求

### 7.1 开发环境

| 资源 | 配置 | 说明 |
|------|------|------|
| CPU | 8核 | 基础开发 |
| 内存 | 16GB | 模型加载 |
| GPU | RTX 3090 (24GB) | 模型推理 |
| 存储 | 100GB | 模型文件存储 |

### 7.2 生产环境

| 资源 | 配置 | 说明 |
|------|------|------|
| CPU | 16核+ | 多进程并发 |
| 内存 | 64GB+ | 模型缓存 |
| GPU | A100 (80GB) x 2 | 高并发推理 |
| 存储 | 500GB SSD | 模型文件和日志 |

### 7.3 模型文件大小

| 模型 | 原始大小 | 4bit量化 | 8bit量化 |
|------|----------|----------|----------|
| Qwen2-Med-7B | ~13GB | ~4GB | ~7GB |
| LLaMA-3-Med-8B | ~15GB | ~5GB | ~8GB |
| Baichuan3-Med-7B | ~13GB | ~4GB | ~7GB |

---

## 八、安全措施实施

### 8.1 数据安全

```python
# 数据脱敏处理
def desensitize_patient_data(data):
    # 移除姓名、身份证号等敏感信息
    data['patient_name'] = '***'
    data['id_card'] = data['id_card'][:4] + '**********' + data['id_card'][-4:]
    return data
```

### 8.2 API安全

```go
// internal/middleware/ai_auth.go
func AIAPIAuth() gin.HandlerFunc {
    return func(c *gin.Context) {
        apiKey := c.GetHeader("X-AI-API-Key")
        if apiKey != os.Getenv("AI_API_KEY") {
            c.AbortWithStatusJSON(401, gin.H{"error": "Unauthorized"})
            return
        }
        c.Next()
    }
}
```

### 8.3 输出控制

```python
# 医疗免责声明
DISCLAIMER = """
⚠️ 重要提示：本AI分析结果仅供参考，不能替代专业医生的诊断和建议。
如出现紧急情况，请立即就医或拨打急救电话。
"""

def add_disclaimer(response):
    response['disclaimer'] = DISCLAIMER
    return response
```

### 8.4 合规措施

1. **数据本地化**：医疗数据不出境
2. **用户授权**：明确告知用户数据用途
3. **日志审计**：记录所有AI调用记录
4. **权限控制**：基于角色的访问控制

---

## 九、部署后监控与维护

### 9.1 监控指标

```yaml
# prometheus配置示例
scrape_configs:
  - job_name: 'ai_service'
    static_configs:
      - targets: ['localhost:8000']
    metrics_path: '/metrics'
```

### 9.2 日志管理

```python
# 结构化日志
import logging
import json

logger = logging.getLogger('ai_service')

def log_inference(request, response, latency):
    logger.info(json.dumps({
        'request_id': request.id,
        'patient_id': request.patient_id,
        'symptoms': request.symptoms[:100],
        'risk_level': response.risk_level,
        'latency_ms': latency,
        'timestamp': datetime.now().isoformat()
    }))
```

### 9.3 模型更新流程

```bash
# 1. 停止旧服务
systemctl stop ai-service

# 2. 备份旧模型
cp -r /models/current /models/backup/$(date +%Y%m%d)

# 3. 更新模型文件
cp -r /tmp/new_model /models/current

# 4. 启动新服务
systemctl start ai-service

# 5. 健康检查
curl http://localhost:8000/health
```

### 9.4 故障处理

| 故障类型 | 处理方案 | 恢复时间 |
|----------|----------|----------|
| 模型加载失败 | 自动回退到上一版本 | < 1分钟 |
| 推理超时 | 降级到云端API | < 30秒 |
| GPU内存不足 | 自动切换到CPU推理 | < 1分钟 |
| 服务宕机 | 自动重启 + 告警通知 | < 5分钟 |

---

## 十、实施计划

### 10.1 第一阶段：云端API集成（2周）

```
第1周：
- 注册通义千问/智谱GLM API账号
- 开发AI服务客户端（Go）
- 实现症状分析API
- 前端集成测试

第2周：
- 实现并发症自查功能
- 开发康复计划生成
- 性能测试与优化
- 内部测试验证
```

### 10.2 第二阶段：私有化部署（4周）

```
第1周：
- 准备GPU服务器环境
- 下载并配置模型
- 开发推理服务（FastAPI）
- 实现gRPC通信

第2周：
- 模型微调（医疗数据）
- 模型量化优化
- 开发缓存机制
- 压力测试

第3周：
- 安全措施实施
- 监控系统部署
- 日志系统配置
- 容灾方案设计

第4周：
- 灰度发布
- 用户反馈收集
- 模型迭代优化
- 文档完善
```

### 10.3 第三阶段：端侧轻量化（3周）

```
第1周：
- 选择端侧模型
- 模型裁剪优化
- 开发Flutter插件
- 离线推理测试

第2周：
- 端侧模型集成
- 网络状态适配
- 用户体验优化
- 性能测试

第3周：
- 混合架构设计
- 智能分流策略
- 全面测试
- 正式发布
```

---

## 十一、关键技术难点解决方案

### 11.1 Go与Python服务通信

**方案**：使用gRPC进行高效通信

```go
// pkg/ai/client/grpc_client.go
func NewAIGRPCClient() (*AIServiceClient, error) {
    conn, err := grpc.Dial(
        os.Getenv("AI_SERVICE_ADDR"),
        grpc.WithInsecure(),
        grpc.WithUnaryInterceptor(interceptors.LoggingInterceptor),
    )
    if err != nil {
        return nil, err
    }
    return NewAIServiceClient(conn), nil
}
```

### 11.2 模型推理延迟优化

**方案**：多策略组合优化

```python
# 推理优化组合
class OptimizedInference:
    def __init__(self):
        self.model = AutoModelForCausalLM.from_pretrained(
            "Qwen2-Med-7B",
            load_in_4bit=True,           # 4bit量化
            device_map="auto",           # 自动设备分配
            torch_dtype=torch.bfloat16, # 混合精度
        )
        self.tokenizer = AutoTokenizer.from_pretrained("Qwen2-Med-7B")
    
    async def inference(self, prompt):
        # 使用流式输出减少感知延迟
        stream = self.model.generate(
            **self.tokenizer(prompt, return_tensors="pt"),
            stream=True,
            max_new_tokens=512,
        )
        return stream
```

### 11.3 医疗数据合规

**方案**：端到端加密 + 数据脱敏

```python
# 医疗数据处理流水线
class MedicalDataPipeline:
    def process(self, data):
        # 1. 数据脱敏
        data = self.desensitize(data)
        # 2. 数据加密
        data = self.encrypt(data)
        # 3. 数据校验
        data = self.validate(data)
        # 4. 格式转换
        data = self.transform(data)
        return data
```

### 11.4 模型输出质量控制

**方案**：多层校验机制

```python
class OutputValidator:
    def validate(self, output):
        # 1. 医疗术语校验
        if not self._check_medical_terms(output):
            return False, "包含不规范医疗术语"
        
        # 2. 风险等级校验
        if not self._check_risk_level(output):
            return False, "风险等级评估异常"
        
        # 3. 免责声明检查
        if "仅供参考" not in output:
            output += DISCLAIMER
        
        return True, output
```

---

## 附录：环境配置清单

### A.1 后端环境变量

```bash
# AI服务配置
AI_SERVICE_ADDR=localhost:50051
AI_SERVICE_PROTOCOL=grpc

# 云端API配置（备用）
ALIBABA_API_KEY=your_api_key
ALIBABA_API_SECRET=your_api_secret
ZHIPU_API_KEY=your_api_key

# 模型配置
MODEL_NAME=Qwen2-Med-7B
MODEL_PATH=/models/qwen2-med-7b
QUANTIZATION=4bit

# 缓存配置
AI_CACHE_ENABLED=true
AI_CACHE_TTL=3600
```

### A.2 AI服务环境变量

```bash
# 服务配置
HOST=0.0.0.0
PORT=8000
GRPC_PORT=50051

# 模型配置
MODEL_PATH=/models/qwen2-med-7b
MAX_NEW_TOKENS=512
TEMPERATURE=0.7

# 资源配置
GPU_MEMORY=16GB
MAX_CONCURRENT_REQUESTS=50

# 日志配置
LOG_LEVEL=INFO
LOG_FILE=/logs/ai_service.log
```

---

**文档版本**: v1.0  
**创建日期**: 2026-06-30  
**适用项目**: rehabilitation-assistant