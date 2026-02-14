# Core Observer: Business Context

**Assesses** current business stage and recommends focus areas.

---

## Input
- `context/client_profile.yaml`
- `data/processed/posts_analyzed.csv`

## Analysis
1. Stage detection (pre-revenue → growth → scale)
2. Channel health (which platforms work)
3. Data maturity assessment
4. Opportunity spotting (low-effort, high-impact wins)

## Output
```markdown
### Business Stage
[discovery|validation|growth|scale]

### Channel Performance
- Facebook: X% engagement
- Instagram: Y% engagement

### Current Focus Should Be
[Single sentence directive]

### Quick Wins
1. [Actionable recommendation]
2. [Another win]
```

## Usage
```bash
cat ../../core_observers/observer_context.md \
    context/client_profile.yaml \
    data/processed/posts_analyzed.csv | llm
```
