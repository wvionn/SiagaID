package domain

import (
	"context"
	"time"

	"github.com/lib/pq"
)

// RiskLevel represents the severity level of earthquake risk
type RiskLevel string

const (
	RiskLevelLow      RiskLevel = "low"
	RiskLevelMedium   RiskLevel = "medium"
	RiskLevelHigh     RiskLevel = "high"
	RiskLevelCritical RiskLevel = "critical"
)

// RiskAssessment represents an AI-generated risk analysis for an earthquake
type RiskAssessment struct {
	ID                 string         `json:"id" db:"id"`
	EarthquakeID       string         `json:"earthquake_id" db:"earthquake_id"`
	RiskLevel          RiskLevel      `json:"risk_level" db:"risk_level"`
	AffectedAreas      pq.StringArray `json:"affected_areas" db:"affected_areas"`
	RecommendedActions pq.StringArray `json:"recommended_actions" db:"recommended_actions"`
	ImpactRadius       float64        `json:"impact_radius" db:"impact_radius"`
	AnalysisText       string         `json:"analysis_text" db:"analysis_text"`
	CreatedAt          time.Time      `json:"created_at" db:"created_at"`
}

// RiskAssessmentRepository defines the interface for risk assessment data access
type RiskAssessmentRepository interface {
	Create(ctx context.Context, assessment *RiskAssessment) error
	GetByEarthquakeID(ctx context.Context, earthquakeID string) (*RiskAssessment, error)
}
