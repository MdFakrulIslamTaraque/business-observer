# Core Observer: Audience Intelligence

**Discovers** who actually engages with the business.

---

## Input
- `context/client_profile.yaml`
- `data/processed/posts_analyzed.csv`
- `data/raw/audience_demographics.csv` (if available)

## Analysis
1. Engagement demographics (age, location, gender)
2. Behavioral clustering (price shoppers vs. buyers)
3. High-intent signals (comments showing purchase intent)
4. Trigger words (what makes people act)

## Output
```markdown
### ICP (Ideal Customer Profile)
- Who: [demographics]
- What they care about: [values]
- Buying signals: [intent indicators]

### Engagement Segments
1. Window Shoppers: X%
2. High Intent: Y%
3. Advocates: Z%

### Trigger Words
- [word/phrase]: conversion signal
```

## Usage
```bash
cat ../../core_observers/observer_audience.md \
    context/client_profile.yaml \
    data/processed/posts_analyzed.csv | llm
```
