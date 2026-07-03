package model

// DashboardResponse 首页仪表盘聚合响应
type DashboardResponse struct {
	User          *UserResponse          `json:"user"`
	TodayMedications *TodayMedicationInfo `json:"today_medications"`
	Tasks         *TaskInfo              `json:"tasks"`
	Progress      *ProgressResponse      `json:"progress"`
	MedicalRecord *MedicalRecordInfo     `json:"latest_medical_record"`
}

// TodayMedicationInfo 今日用药信息
type TodayMedicationInfo struct {
	List           []*MedicationResponse `json:"list"`
	CompletedCount int                   `json:"completed_count"`
	TotalCount     int                   `json:"total_count"`
}

// TaskInfo 任务信息
type TaskInfo struct {
	List           []*TaskResponse `json:"list"`
	CompletedCount int             `json:"completed_count"`
	TotalCount     int             `json:"total_count"`
}

// MedicalRecordInfo 医嘱记录信息
type MedicalRecordInfo struct {
	ID           int64             `json:"id"`
	RecordType   RecordType        `json:"record_type"`
	FileURL      string            `json:"file_url"`
	OriginalText string            `json:"original_text"`
	ParsedResult *ParsedResultData `json:"parsed_result,omitempty"`
	RehabCycle   int               `json:"rehab_cycle"`
	Status       string            `json:"status"`
	CreatedAt    string            `json:"created_at"`
}