package postgres

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"
	"github.com/lib/pq"
	"github.com/siagaid/backend/internal/domain"
)

// RiskAssessmentRepository implements domain.RiskAssessmentRepository
type RiskAssessmentRepository struct {
	db *sqlx.DB
}

// NewRiskAssessmentRepository creates a new risk assessment repository
func NewRiskAssessmentRepository(db *sqlx.DB) *RiskAssessmentRepository {
	return &RiskAssessmentRepository{db: db}
}

// Create creates a new risk assessment record
func (r *RiskAssessmentRepository) Create(ctx context.Context, assessment *domain.RiskAssessment) error {
	assessment.ID = uuid.New().String()
	assessment.CreatedAt = time.Now()

	query := `
		INSERT INTO risk_assessments (id, earthquake_id, risk_level, affected_areas, recommended_actions, impact_radius, analysis_text, created_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
	`

	_, err := r.db.ExecContext(ctx, query,
		assessment.ID,
		assessment.EarthquakeID,
		assessment.RiskLevel,
		assessment.AffectedAreas,
		assessment.RecommendedActions,
		assessment.ImpactRadius,
		assessment.AnalysisText,
		assessment.CreatedAt,
	)

	if err != nil {
		if pqErr, ok := err.(*pq.Error); ok && pqErr.Code == "23505" {
			return domain.ErrDuplicate
		}
		return fmt.Errorf("failed to create risk assessment: %w", err)
	}

	return nil
}

// GetByEarthquakeID retrieves a risk assessment by earthquake ID
func (r *RiskAssessmentRepository) GetByEarthquakeID(ctx context.Context, earthquakeID string) (*domain.RiskAssessment, error) {
	var assessment domain.RiskAssessment

	query := `
		SELECT id, earthquake_id, risk_level, affected_areas, recommended_actions, impact_radius, analysis_text, created_at
		FROM risk_assessments
		WHERE earthquake_id = $1
	`

	err := r.db.GetContext(ctx, &assessment, query, earthquakeID)
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, domain.ErrNotFound
		}
		return nil, fmt.Errorf("failed to get risk assessment: %w", err)
	}

	return &assessment, nil
}
