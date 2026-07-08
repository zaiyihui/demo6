package service

import (
	"fmt"
	"strings"

	"rehabilitation-assistant/internal/model"
	"rehabilitation-assistant/internal/repository"
)

type InteractionCheckRequest struct {
	Medications []string `json:"medications"`
}

var interactionDatabase = []model.MedicationInteraction{
	{
		DrugA:          "阿司匹林",
		DrugB:          "布洛芬",
		Level:          "warning",
		Description:    "两者均为非甾体抗炎药，同时使用可能增加胃肠道出血风险",
		Recommendation: "避免同时服用，如需联合用药请咨询医生",
	},
	{
		DrugA:          "阿司匹林",
		DrugB:          "华法林",
		Level:          "danger",
		Description:    "阿司匹林增强华法林的抗凝作用，显著增加出血风险",
		Recommendation: "严禁自行联合使用，必须在医生监控下使用",
	},
	{
		DrugA:          "阿司匹林",
		DrugB:          "氯吡格雷",
		Level:          "warning",
		Description:    "两者均为抗血小板药物，联合使用增加出血风险",
		Recommendation: "仅在医生指导下联合使用，不可自行决定",
	},
	{
		DrugA:          "阿司匹林",
		DrugB:          "糖皮质激素",
		Level:          "warning",
		Description:    "联合使用增加胃肠道溃疡和出血风险",
		Recommendation: "如需联合使用请咨询医生，可能需要胃黏膜保护剂",
	},
	{
		DrugA:          "阿莫西林",
		DrugB:          "头孢类抗生素",
		Level:          "warning",
		Description:    "两者同属β-内酰胺类抗生素，同时使用可能增加耐药性",
		Recommendation: "仅在医生指导下联合使用，不可自行混用",
	},
	{
		DrugA:          "阿莫西林",
		DrugB:          "克拉维酸钾",
		Level:          "safe",
		Description:    "克拉维酸钾可增强阿莫西林对耐药菌的疗效",
		Recommendation: "这是常用的联合用药方案，按医嘱使用",
	},
	{
		DrugA:          "地高辛",
		DrugB:          "呋塞米",
		Level:          "warning",
		Description:    "呋塞米可增加地高辛血药浓度，可能导致中毒",
		Recommendation: "联合使用时需监测地高辛血药浓度",
	},
	{
		DrugA:          "地高辛",
		DrugB:          "红霉素",
		Level:          "danger",
		Description:    "红霉素抑制地高辛代谢，显著增加血药浓度",
		Recommendation: "禁止联合使用，如需使用请咨询医生更换药物",
	},
	{
		DrugA:          "地高辛",
		DrugB:          "维拉帕米",
		Level:          "danger",
		Description:    "维拉帕米显著增加地高辛血药浓度，易导致中毒",
		Recommendation: "禁止联合使用，如需使用请咨询医生",
	},
	{
		DrugA:          "降压药",
		DrugB:          "硝苯地平",
		Level:          "warning",
		Description:    "多种降压药联合使用可能导致血压过低",
		Recommendation: "需在医生指导下调整剂量",
	},
	{
		DrugA:          "降压药",
		DrugB:          "利尿剂",
		Level:          "warning",
		Description:    "联合使用可能导致电解质紊乱和血压过低",
		Recommendation: "需定期监测电解质和血压",
	},
	{
		DrugA:          "降压药",
		DrugB:          "布洛芬",
		Level:          "warning",
		Description:    "布洛芬可能降低降压药疗效",
		Recommendation: "如需使用请咨询医生调整降压药剂量",
	},
	{
		DrugA:          "酮康唑",
		DrugB:          "华法林",
		Level:          "danger",
		Description:    "酮康唑增强华法林抗凝作用，增加出血风险",
		Recommendation: "禁止联合使用，如需抗真菌治疗请咨询医生",
	},
	{
		DrugA:          "酮康唑",
		DrugB:          "他汀类药物",
		Level:          "danger",
		Description:    "酮康唑抑制他汀类药物代谢，增加肌肉损伤风险",
		Recommendation: "禁止联合使用，如需使用请咨询医生",
	},
	{
		DrugA:          "他汀类药物",
		DrugB:          "红霉素",
		Level:          "danger",
		Description:    "红霉素增加他汀类药物血药浓度，增加肌肉损伤风险",
		Recommendation: "禁止联合使用，如需使用请咨询医生",
	},
	{
		DrugA:          "他汀类药物",
		DrugB:          "葡萄柚汁",
		Level:          "danger",
		Description:    "葡萄柚汁抑制他汀类药物代谢，增加血药浓度",
		Recommendation: "服药期间避免饮用葡萄柚汁",
	},
	{
		DrugA:          "他汀类药物",
		DrugB:          "贝特类药物",
		Level:          "danger",
		Description:    "联合使用显著增加横纹肌溶解风险",
		Recommendation: "避免联合使用，如需使用请密切监测",
	},
	{
		DrugA:          "甲硝唑",
		DrugB:          "酒精",
		Level:          "danger",
		Description:    "甲硝唑抑制酒精代谢，引起双硫仑样反应",
		Recommendation: "服药期间及停药后7天内严禁饮酒",
	},
	{
		DrugA:          "头孢类抗生素",
		DrugB:          "酒精",
		Level:          "danger",
		Description:    "头孢类药物抑制酒精代谢，引起双硫仑样反应",
		Recommendation: "服药期间及停药后7天内严禁饮酒",
	},
	{
		DrugA:          "氨基糖苷类抗生素",
		DrugB:          "强效利尿剂",
		Level:          "warning",
		Description:    "两者均有肾毒性和耳毒性，联合使用风险增加",
		Recommendation: "避免联合使用，如需使用请密切监测肾功能",
	},
	{
		DrugA:          "氨基糖苷类抗生素",
		DrugB:          "头孢类抗生素",
		Level:          "warning",
		Description:    "联合使用增加肾毒性风险",
		Recommendation: "避免联合使用，如需使用请监测肾功能",
	},
	{
		DrugA:          "华法林",
		DrugB:          "维生素K",
		Level:          "warning",
		Description:    "维生素K降低华法林抗凝效果",
		Recommendation: "保持饮食中维生素K摄入量稳定，避免大量食用菠菜等",
	},
	{
		DrugA:          "华法林",
		DrugB:          "奥美拉唑",
		Level:          "warning",
		Description:    "奥美拉唑可能增加华法林血药浓度",
		Recommendation: "联合使用时需监测凝血功能",
	},
	{
		DrugA:          "氯吡格雷",
		DrugB:          "奥美拉唑",
		Level:          "warning",
		Description:    "奥美拉唑可能降低氯吡格雷抗血小板效果",
		Recommendation: "如需使用质子泵抑制剂，请咨询医生更换药物",
	},
	{
		DrugA:          "口服降糖药",
		DrugB:          "磺脲类药物",
		Level:          "warning",
		Description:    "多种口服降糖药联合使用可能导致低血糖",
		Recommendation: "需在医生指导下调整剂量",
	},
	{
		DrugA:          "口服降糖药",
		DrugB:          "胰岛素",
		Level:          "warning",
		Description:    "联合使用可能导致低血糖风险增加",
		Recommendation: "需密切监测血糖，调整胰岛素剂量",
	},
	{
		DrugA:          "口服降糖药",
		DrugB:          "酒精",
		Level:          "warning",
		Description:    "酒精可能增强降糖药效果，导致低血糖",
		Recommendation: "服药期间避免饮酒",
	},
	{
		DrugA:          "抗组胺药",
		DrugB:          "镇静催眠药",
		Level:          "warning",
		Description:    "联合使用增强中枢抑制作用，可能导致嗜睡、头晕",
		Recommendation: "避免联合使用，如需使用请减少剂量",
	},
	{
		DrugA:          "抗组胺药",
		DrugB:          "酒精",
		Level:          "warning",
		Description:    "联合使用增强镇静作用，增加意外风险",
		Recommendation: "服药期间避免饮酒",
	},
	{
		DrugA:          "糖皮质激素",
		DrugB:          "非甾体抗炎药",
		Level:          "warning",
		Description:    "联合使用增加胃肠道溃疡和出血风险",
		Recommendation: "如需联合使用请咨询医生，可能需要胃黏膜保护剂",
	},
	{
		DrugA:          "糖皮质激素",
		DrugB:          "口服降糖药",
		Level:          "warning",
		Description:    "糖皮质激素升高血糖，降低降糖药效果",
		Recommendation: "需增加降糖药剂量，密切监测血糖",
	},
	{
		DrugA:          "喹诺酮类抗生素",
		DrugB:          "茶碱",
		Level:          "warning",
		Description:    "喹诺酮类药物增加茶碱血药浓度，可能导致中毒",
		Recommendation: "联合使用时需监测茶碱血药浓度",
	},
	{
		DrugA:          "喹诺酮类抗生素",
		DrugB:          "非甾体抗炎药",
		Level:          "warning",
		Description:    "联合使用增加中枢神经系统不良反应风险",
		Recommendation: "避免联合使用，如需使用请密切观察",
	},
	{
		DrugA:          "苯二氮䓬类药物",
		DrugB:          "酒精",
		Level:          "danger",
		Description:    "联合使用显著增强中枢抑制，可能导致呼吸抑制",
		Recommendation: "严禁联合使用，服药期间避免饮酒",
	},
	{
		DrugA:          "苯二氮䓬类药物",
		DrugB:          "阿片类药物",
		Level:          "danger",
		Description:    "联合使用显著增强中枢抑制，可能导致呼吸停止",
		Recommendation: "严禁联合使用，必须在医生监控下使用",
	},
	{
		DrugA:          "抗凝药",
		DrugB:          "活血化瘀中药",
		Level:          "warning",
		Description:    "活血化瘀中药可能增强抗凝药效果，增加出血风险",
		Recommendation: "如需使用请咨询医生，密切监测凝血功能",
	},
	{
		DrugA:          "降压药",
		DrugB:          "人参",
		Level:          "warning",
		Description:    "人参可能升高血压，降低降压药效果",
		Recommendation: "如需使用请咨询医生，监测血压变化",
	},
}

type MedicationInteractionService struct {
	medicationRepo *repository.MedicationRepository
}

func NewMedicationInteractionService(medicationRepo *repository.MedicationRepository) *MedicationInteractionService {
	return &MedicationInteractionService{medicationRepo: medicationRepo}
}

func (s *MedicationInteractionService) CheckInteractions(userID int64) (*model.InteractionCheckResponse, error) {
	medications, err := s.medicationRepo.GetByUserID(userID)
	if err != nil {
		return nil, fmt.Errorf("获取用药列表失败: %w", err)
	}

	medicationNames := make([]string, 0, len(medications))
	for _, m := range medications {
		medicationNames = append(medicationNames, m.Name)
	}

	return s.CheckInteractionsByName(medicationNames), nil
}

func (s *MedicationInteractionService) CheckInteractionsByName(medications []string) *model.InteractionCheckResponse {
	result := &model.InteractionCheckResponse{
		Interactions: make([]model.InteractionResult, 0),
	}

	for i := 0; i < len(medications); i++ {
		for j := i + 1; j < len(medications); j++ {
			if interaction := findInteraction(medications[i], medications[j]); interaction != nil {
				result.Interactions = append(result.Interactions, model.InteractionResult{
					DrugA:          interaction.DrugA,
					DrugB:          interaction.DrugB,
					Level:          interaction.Level,
					LevelName:      getLevelName(interaction.Level),
					Description:    interaction.Description,
					Recommendation: interaction.Recommendation,
				})

				if interaction.Level == "danger" {
					result.DangerCount++
				} else if interaction.Level == "warning" {
					result.WarningCount++
				}
			}
		}
	}

	result.TotalCount = len(result.Interactions)
	return result
}

func findInteraction(drug1, drug2 string) *model.MedicationInteraction {
	for _, interaction := range interactionDatabase {
		matchA := containsDrug(drug1, interaction.DrugA) && containsDrug(drug2, interaction.DrugB)
		matchB := containsDrug(drug1, interaction.DrugB) && containsDrug(drug2, interaction.DrugA)
		if matchA || matchB {
			return &interaction
		}
	}
	return nil
}

func containsDrug(fullName, keyword string) bool {
	return strings.Contains(strings.ToLower(fullName), strings.ToLower(keyword))
}

func getLevelName(level string) string {
	switch level {
	case "danger":
		return "危险"
	case "warning":
		return "警告"
	case "safe":
		return "安全"
	default:
		return "提示"
	}
}