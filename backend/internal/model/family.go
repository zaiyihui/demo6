package model

import (
	"time"
)

// FamilyRelation 亲友关系类型
type FamilyRelation string

const (
	RelationParent FamilyRelation = "父母" // 父母
	RelationChild  FamilyRelation = "子女" // 子女
	RelationSpouse FamilyRelation = "配偶" // 配偶
	RelationOther  FamilyRelation = "其他" // 其他
)

// FamilyBinding 亲友绑定表
type FamilyBinding struct {
	ID        int64          `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID    int64          `gorm:"index;not null" json:"user_id"`
	FamilyID  int64          `gorm:"index;not null" json:"family_id"`
	Relation  FamilyRelation `gorm:"size:20;not null" json:"relation"`
	CreatedAt time.Time      `gorm:"autoCreateTime" json:"created_at"`
}

// TableName 指定表名
func (FamilyBinding) TableName() string {
	return "family_bindings"
}

// FamilyMember 家庭成员信息(包含用户信息)
type FamilyMember struct {
	FamilyBinding
	FamilyUser *UserResponse `gorm:"foreignKey:FamilyID" json:"family_user"`
}

// FamilyMemberResponse 家庭成员响应结构
type FamilyMemberResponse struct {
	ID         int64          `json:"id"`
	FamilyID   int64          `json:"family_id"`
	Relation   FamilyRelation `json:"relation"`
	FamilyUser *UserResponse  `json:"family_user"`
}

// ToResponse 转换为响应结构
func (f *FamilyBinding) ToResponse(user *User) *FamilyMemberResponse {
	var familyUser *UserResponse
	if user != nil {
		familyUser = user.ToResponse()
	}
	return &FamilyMemberResponse{
		ID:         f.ID,
		FamilyID:   f.FamilyID,
		Relation:   f.Relation,
		FamilyUser: familyUser,
	}
}
