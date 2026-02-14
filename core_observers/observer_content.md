# Core Observer: Content Performance

**Analyzes** what content drives engagement and business outcomes.

---

## Input
- `context/client_profile.yaml`
- `data/processed/posts_analyzed.csv`

## Analysis
1. Format performance (photos/reels/videos)
2. Topic performance (grouped by theme)
3. Winning patterns (caption/visual/CTA style)
4. Timing insights (when to post)

## Output
```markdown
### Top Formats
- Reels: X% engagement
- Photos: Y% engagement

### Top Topics  
- [topic]: X% engagement
- Examples: [best posts]

### Content Formula
Format + Topic + Style = Success

### Kill List
Stop: [low performers]

### 30-Day Plan
[Specific recommendations]
```

## Usage
```bash
cat ../../core_observers/observer_content.md \
    context/client_profile.yaml \
    data/processed/posts_analyzed.csv | llm
```
