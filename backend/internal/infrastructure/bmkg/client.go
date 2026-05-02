package bmkg

import (
	"context"
	"encoding/xml"
	"fmt"
	"io"
	"net/http"
	"strconv"
	"strings"
	"time"

	"github.com/siagaid/backend/internal/domain"
)

// Client represents a BMKG API client
type Client struct {
	baseURL    string
	httpClient *http.Client
}

// NewClient creates a new BMKG API client
func NewClient(baseURL string) *Client {
	return &Client{
		baseURL: baseURL,
		httpClient: &http.Client{
			Timeout: 30 * time.Second,
		},
	}
}

// gempaResponse represents the XML response structure from BMKG
type gempaResponse struct {
	XMLName xml.Name `xml:"Infogempa"`
	Gempa   gempa    `xml:"gempa"`
}

type gempa struct {
	Tanggal   string `xml:"Tanggal"`
	Jam       string `xml:"Jam"`
	DateTime  string `xml:"DateTime"`
	Magnitude string `xml:"Magnitude"`
	Kedalaman string `xml:"Kedalaman"`
	Lintang   string `xml:"Lintang"`
	Bujur     string `xml:"Bujur"`
	Wilayah   string `xml:"Wilayah"`
}

// FetchLatestEarthquakes fetches the latest earthquake data from BMKG API
func (c *Client) FetchLatestEarthquakes(ctx context.Context) ([]*domain.Earthquake, error) {
	// BMKG provides autogempa.xml for latest significant earthquake
	url := c.baseURL + "autogempa.xml"

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return nil, fmt.Errorf("failed to create request: %w", err)
	}

	resp, err := c.httpClient.Do(req)
	if err != nil {
		return nil, fmt.Errorf("failed to fetch data from BMKG: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("BMKG API returned status %d", resp.StatusCode)
	}

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, fmt.Errorf("failed to read response body: %w", err)
	}

	var gempaResp gempaResponse
	if err := xml.Unmarshal(body, &gempaResp); err != nil {
		return nil, fmt.Errorf("failed to parse XML response: %w", err)
	}

	earthquake, err := parseGempa(gempaResp.Gempa)
	if err != nil {
		return nil, fmt.Errorf("failed to parse earthquake data: %w", err)
	}

	return []*domain.Earthquake{earthquake}, nil
}

// parseGempa converts BMKG gempa data to domain.Earthquake
func parseGempa(g gempa) (*domain.Earthquake, error) {
	// Parse magnitude
	magnitude, err := strconv.ParseFloat(g.Magnitude, 64)
	if err != nil {
		return nil, fmt.Errorf("invalid magnitude: %w", err)
	}

	// Parse depth (format: "10 km")
	depthStr := strings.TrimSpace(strings.Replace(g.Kedalaman, "km", "", 1))
	depth, err := strconv.ParseFloat(depthStr, 64)
	if err != nil {
		return nil, fmt.Errorf("invalid depth: %w", err)
	}

	// Parse coordinates
	latitude, err := parseCoordinate(g.Lintang)
	if err != nil {
		return nil, fmt.Errorf("invalid latitude: %w", err)
	}

	longitude, err := parseCoordinate(g.Bujur)
	if err != nil {
		return nil, fmt.Errorf("invalid longitude: %w", err)
	}

	// Parse timestamp (format: "2024-01-15T14:30:00+07:00" or separate date/time)
	var timestamp time.Time
	if g.DateTime != "" {
		timestamp, err = time.Parse(time.RFC3339, g.DateTime)
		if err != nil {
			return nil, fmt.Errorf("invalid datetime: %w", err)
		}
	} else {
		// Fallback to separate date and time
		dateTimeStr := fmt.Sprintf("%s %s", g.Tanggal, g.Jam)
		timestamp, err = time.Parse("02-Jan-06 15:04:05", dateTimeStr)
		if err != nil {
			return nil, fmt.Errorf("invalid date/time: %w", err)
		}
	}

	return &domain.Earthquake{
		Magnitude: magnitude,
		Latitude:  latitude,
		Longitude: longitude,
		Depth:     depth,
		Location:  g.Wilayah,
		Timestamp: timestamp,
	}, nil
}

// parseCoordinate parses BMKG coordinate format (e.g., "7.25 LS" or "112.75 BT")
func parseCoordinate(coord string) (float64, error) {
	parts := strings.Fields(coord)
	if len(parts) != 2 {
		return 0, fmt.Errorf("invalid coordinate format: %s", coord)
	}

	value, err := strconv.ParseFloat(parts[0], 64)
	if err != nil {
		return 0, err
	}

	// LS (Lintang Selatan) = South = negative
	// LU (Lintang Utara) = North = positive
	// BB (Bujur Barat) = West = negative
	// BT (Bujur Timur) = East = positive
	direction := parts[1]
	if direction == "LS" || direction == "BB" {
		value = -value
	}

	return value, nil
}
