# Business Observer: noboavash

**Industry**: Handcrafts  
**Initialized**: 2026-02-14

## Business Profile
- **Revenue Stage**: 1
- **Data Maturity**: 1
- **Active Channels**: facebook,instagram,tiktoklive_sales

## Active Analysis Modules
Check `active_modules/` to see which observers are enabled for this client.

## How to Use

### 1. Add Data
Place raw data files in `data/raw/`:
- Social media exports (CSV/JSON)
- Sales records
- Ad performance data

### 2. Process Data
```bash
python3 process_data.py
```

### 3. Run Analysis
Use the active observer modules with your LLM:
```bash
# Example: Analyze audience
cat active_modules/observer_audience.md context/client_profile.yaml data/processed/comments.csv | your-llm-client
```

### 4. Review Insights
Check `analysis/insights/` for generated reports.

## Next Steps
1. Document business constraints in `context/client_profile.yaml`
2. Upload first dataset to `data/raw/`
3. Run initial context analysis
4. Review data infrastructure recommendations
