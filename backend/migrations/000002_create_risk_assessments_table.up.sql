CREATE TABLE risk_assessments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    earthquake_id UUID NOT NULL REFERENCES earthquakes(id) ON DELETE CASCADE,
    risk_level VARCHAR(20) NOT NULL CHECK (risk_level IN ('low', 'medium', 'high', 'critical')),
    affected_areas TEXT[] NOT NULL,
    recommended_actions TEXT[] NOT NULL,
    impact_radius DECIMAL(6,2) NOT NULL,
    analysis_text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(earthquake_id)
);

CREATE INDEX idx_risk_assessments_earthquake_id ON risk_assessments(earthquake_id);
