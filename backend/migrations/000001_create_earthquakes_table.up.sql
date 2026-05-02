CREATE TABLE earthquakes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    magnitude DECIMAL(3,1) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    depth DECIMAL(6,2) NOT NULL,
    location VARCHAR(255) NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(timestamp, magnitude, location)
);

CREATE INDEX idx_earthquakes_timestamp ON earthquakes(timestamp DESC);
CREATE INDEX idx_earthquakes_magnitude ON earthquakes(magnitude);
