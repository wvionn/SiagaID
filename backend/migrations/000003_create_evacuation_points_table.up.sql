CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE evacuation_points (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    address TEXT NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    location GEOGRAPHY(POINT, 4326) NOT NULL,
    capacity INTEGER NOT NULL,
    facility_type VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_evacuation_points_location ON evacuation_points USING GIST(location);
