package gemini

import (
	"context"
	"fmt"
	"strings"

	"github.com/google/generative-ai-go/genai"
	"github.com/siagaid/backend/internal/domain"
	"google.golang.org/api/option"
)

// Client represents a Gemini AI client
type Client struct {
	apiKey string
	model  string
}

// NewClient creates a new Gemini AI client
func NewClient(apiKey, model string) *Client {
	return &Client{
		apiKey: apiKey,
		model:  model,
	}
}

// AnalyzeEarthquakeRisk analyzes earthquake risk using Gemini AI
func (c *Client) AnalyzeEarthquakeRisk(ctx context.Context, earthquake *domain.Earthquake, populationDensity float64) (*domain.RiskAssessment, error) {
	client, err := genai.NewClient(ctx, option.WithAPIKey(c.apiKey))
	if err != nil {
		return nil, fmt.Errorf("failed to create Gemini client: %w", err)
	}
	defer client.Close()

	model := client.GenerativeModel(c.model)

	prompt := buildRiskAnalysisPrompt(earthquake, populationDensity)

	resp, err := model.GenerateContent(ctx, genai.Text(prompt))
	if err != nil {
		return nil, fmt.Errorf("failed to generate content: %w", err)
	}

	if len(resp.Candidates) == 0 || len(resp.Candidates[0].Content.Parts) == 0 {
		return nil, fmt.Errorf("no response from Gemini AI")
	}

	analysisText := fmt.Sprintf("%v", resp.Candidates[0].Content.Parts[0])

	// Parse the response to extract structured data
	assessment := parseRiskAnalysis(earthquake.ID, analysisText)

	return assessment, nil
}

// buildRiskAnalysisPrompt creates a prompt for Gemini AI
func buildRiskAnalysisPrompt(earthquake *domain.Earthquake, populationDensity float64) string {
	return fmt.Sprintf(`Analyze the following earthquake event and provide a risk assessment:

Earthquake Details:
- Magnitude: %.1f
- Depth: %.2f km
- Location: %s
- Coordinates: %.6f, %.6f
- Population Density: %.0f people/km²

Please provide:
1. Risk Level (low/medium/high/critical)
2. Affected Areas (list of regions)
3. Recommended Actions (list of safety measures)
4. Estimated Impact Radius (in kilometers)
5. Detailed Analysis

Format your response as:
RISK_LEVEL: [level]
AFFECTED_AREAS: [area1, area2, area3]
RECOMMENDED_ACTIONS: [action1, action2, action3]
IMPACT_RADIUS: [number]
ANALYSIS: [detailed text]`,
		earthquake.Magnitude,
		earthquake.Depth,
		earthquake.Location,
		earthquake.Latitude,
		earthquake.Longitude,
		populationDensity,
	)
}

// parseRiskAnalysis parses the Gemini AI response into a RiskAssessment
func parseRiskAnalysis(earthquakeID, analysisText string) *domain.RiskAssessment {
	lines := strings.Split(analysisText, "\n")

	assessment := &domain.RiskAssessment{
		EarthquakeID:       earthquakeID,
		RiskLevel:          domain.RiskLevelMedium, // Default
		AffectedAreas:      []string{},
		RecommendedActions: []string{},
		ImpactRadius:       50.0, // Default
		AnalysisText:       analysisText,
	}

	for _, line := range lines {
		line = strings.TrimSpace(line)

		if strings.HasPrefix(line, "RISK_LEVEL:") {
			level := strings.TrimSpace(strings.TrimPrefix(line, "RISK_LEVEL:"))
			switch strings.ToLower(level) {
			case "low":
				assessment.RiskLevel = domain.RiskLevelLow
			case "medium":
				assessment.RiskLevel = domain.RiskLevelMedium
			case "high":
				assessment.RiskLevel = domain.RiskLevelHigh
			case "critical":
				assessment.RiskLevel = domain.RiskLevelCritical
			}
		} else if strings.HasPrefix(line, "AFFECTED_AREAS:") {
			areasStr := strings.TrimSpace(strings.TrimPrefix(line, "AFFECTED_AREAS:"))
			areas := strings.Split(areasStr, ",")
			for _, area := range areas {
				if trimmed := strings.TrimSpace(area); trimmed != "" {
					assessment.AffectedAreas = append(assessment.AffectedAreas, trimmed)
				}
			}
		} else if strings.HasPrefix(line, "RECOMMENDED_ACTIONS:") {
			actionsStr := strings.TrimSpace(strings.TrimPrefix(line, "RECOMMENDED_ACTIONS:"))
			actions := strings.Split(actionsStr, ",")
			for _, action := range actions {
				if trimmed := strings.TrimSpace(action); trimmed != "" {
					assessment.RecommendedActions = append(assessment.RecommendedActions, trimmed)
				}
			}
		} else if strings.HasPrefix(line, "IMPACT_RADIUS:") {
			radiusStr := strings.TrimSpace(strings.TrimPrefix(line, "IMPACT_RADIUS:"))
			var radius float64
			fmt.Sscanf(radiusStr, "%f", &radius)
			if radius > 0 {
				assessment.ImpactRadius = radius
			}
		}
	}

	// Ensure we have at least some default values
	if len(assessment.AffectedAreas) == 0 {
		assessment.AffectedAreas = []string{"Area sekitar episentrum"}
	}
	if len(assessment.RecommendedActions) == 0 {
		assessment.RecommendedActions = []string{
			"Tetap tenang dan waspada",
			"Jauhi bangunan yang rusak",
			"Ikuti instruksi dari pihak berwenang",
		}
	}

	return assessment
}
