package model

import (
	"time"
)

type DiseaseType int

const (
	DiseaseTypeCardiovascular DiseaseType = iota + 1
	DiseaseTypeRespiratory
	DiseaseTypeDigestive
	DiseaseTypeNeurological
	DiseaseTypeMusculoskeletal
	DiseaseTypeEndocrine
	DiseaseTypeUrinary
	DiseaseTypeHematological
	DiseaseTypeInfectious
	DiseaseTypeNeoplastic
	DiseaseTypeOther
)

func (d DiseaseType) String() string {
	switch d {
	case DiseaseTypeCardiovascular:
		return "心血管疾病"
	case DiseaseTypeRespiratory:
		return "呼吸系统疾病"
	case DiseaseTypeDigestive:
		return "消化系统疾病"
	case DiseaseTypeNeurological:
		return "神经系统疾病"
	case DiseaseTypeMusculoskeletal:
		return "骨骼肌肉疾病"
	case DiseaseTypeEndocrine:
		return "内分泌疾病"
	case DiseaseTypeUrinary:
		return "泌尿系统疾病"
	case DiseaseTypeHematological:
		return "血液系统疾病"
	case DiseaseTypeInfectious:
		return "感染性疾病"
	case DiseaseTypeNeoplastic:
		return "肿瘤疾病"
	default:
		return "其他疾病"
	}
}

type DiseaseHistory struct {
	ID               int64      `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID           int64      `gorm:"index;not null" json:"user_id"`
	DiseaseName      string     `gorm:"size:100;not null" json:"disease_name"`
	DiseaseType      DiseaseType `gorm:"type:tinyint;not null" json:"disease_type"`
	DiagnosisDate    string     `gorm:"size:20" json:"diagnosis_date"`
	DiagnosisHospital string    `gorm:"size:200" json:"diagnosis_hospital"`
	DoctorName       string     `gorm:"size:50" json:"doctor_name"`
	Description      string     `gorm:"type:text" json:"description"`
	TreatmentPlan    string     `gorm:"type:text" json:"treatment_plan"`
	IsActive         bool       `gorm:"default:true" json:"is_active"`
	CreatedAt        time.Time  `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt        *time.Time `json:"updated_at"`
}

func (DiseaseHistory) TableName() string {
	return "disease_history"
}

type DiseaseHistoryResponse struct {
	ID               int64     `json:"id"`
	UserID           int64     `json:"user_id"`
	DiseaseName      string    `json:"disease_name"`
	DiseaseType      int       `json:"disease_type"`
	DiseaseTypeName  string    `json:"disease_type_name"`
	DiagnosisDate    string    `json:"diagnosis_date"`
	DiagnosisHospital string   `json:"diagnosis_hospital"`
	DoctorName       string    `json:"doctor_name"`
	Description      string    `json:"description"`
	TreatmentPlan    string    `json:"treatment_plan"`
	IsActive         bool      `json:"is_active"`
	CreatedAt        time.Time `json:"created_at"`
	UpdatedAt        *time.Time `json:"updated_at"`
}

func (d *DiseaseHistory) ToResponse() *DiseaseHistoryResponse {
	return &DiseaseHistoryResponse{
		ID:               d.ID,
		UserID:           d.UserID,
		DiseaseName:      d.DiseaseName,
		DiseaseType:      int(d.DiseaseType),
		DiseaseTypeName:  d.DiseaseType.String(),
		DiagnosisDate:    d.DiagnosisDate,
		DiagnosisHospital: d.DiagnosisHospital,
		DoctorName:       d.DoctorName,
		Description:      d.Description,
		TreatmentPlan:    d.TreatmentPlan,
		IsActive:         d.IsActive,
		CreatedAt:        d.CreatedAt,
		UpdatedAt:        d.UpdatedAt,
	}
}