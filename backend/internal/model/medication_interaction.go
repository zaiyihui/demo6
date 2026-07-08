package model

// MedicationInteraction 药物相互作用数据
type MedicationInteraction struct {
	DrugA        string `json:"drug_a"`
	DrugB        string `json:"drug_b"`
	Level        string `json:"level"`
	Description  string `json:"description"`
	Recommendation string `json:"recommendation"`
}

// InteractionCheckRequest 药物相互作用检查请求
type InteractionCheckRequest struct {
	Medications []string `json:"medications"`
}

// InteractionCheckResponse 药物相互作用检查响应
type InteractionCheckResponse struct {
	Interactions []InteractionResult `json:"interactions"`
	TotalCount   int                 `json:"total_count"`
	WarningCount int                 `json:"warning_count"`
	DangerCount  int                 `json:"danger_count"`
}

// InteractionResult 单个相互作用结果
type InteractionResult struct {
	DrugA        string `json:"drug_a"`
	DrugB        string `json:"drug_b"`
	Level        string `json:"level"`
	LevelName    string `json:"level_name"`
	Description  string `json:"description"`
	Recommendation string `json:"recommendation"`
}