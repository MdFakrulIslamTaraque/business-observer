# Business Observer - Operator Manual

Quick reference for running the system.

---

## Initial Setup

```bash
# First time only
./setup.sh
source .venv/bin/activate
```

---

## Daily Workflow

### Always activate venv first
```bash
source .venv/bin/activate
```

### Create New Client
```bash
./init_client.sh
# Follow prompts
```

### Upload Data
```bash
# Place data in:
clients/<slug>/data/raw/posts_performance.csv
```

### Process Data
```bash
./manage.sh process <slug>
```

### View Results
```bash
# Processed data
ls clients/<slug>/data/processed/

# Analysis insights
ls clients/<slug>/analysis/insights/
```

---

## Data Refresh

When client sends updated data:

```bash
# Archive old data, prepare for new
./manage.sh refresh <slug>

# Upload new file
cp new_data.csv clients/<slug>/data/raw/posts_performance.csv

# Reprocess
./manage.sh process <slug>
```

Old data preserved in `data/archive/<timestamp>/`

---

## Management Commands

```bash
# List all clients
./manage.sh list

# Process client data
./manage.sh process <slug>

# Refresh (archive + clean)
./manage.sh refresh <slug>

# Delete client permanently
./manage.sh clean <slug>

# List archived clients
./manage.sh archive

# Help
./manage.sh help
```

---

## Project Structure

```
business-observer/
├── setup.sh              # Run once
├── init_client.sh        # Create client
├── manage.sh             # All operations
├── requirements.txt      # Dependencies
├── core_observers/       # Analysis prompts
├── core_processors/      # Data processors
└── clients/<slug>/
    ├── context/          # Business profile
    ├── data/
    │   ├── raw/          # Upload here
    │   ├── processed/    # Auto-generated
    │   └── archive/      # Versioned history
    └── analysis/
        └── insights/     # Final outputs
```

---

## Data Sources

### Meta Business Suite
1. Export: Meta Business Suite → Insights → Export
2. File: `posts_performance.csv`
3. Place in: `clients/<slug>/data/raw/`
4. Process: `./manage.sh process <slug>`

---

## Troubleshooting

### "Virtual environment not activated"
```bash
source .venv/bin/activate
```

### "Client not found"
```bash
# Check existing clients
./manage.sh list
```

### "No recognized data files"
```bash
# Check filename
ls clients/<slug>/data/raw/
# Should be: posts_performance.csv
```

---

## Best Practices

1. **Always use venv:** `source .venv/bin/activate`
2. **Use slugs consistently:** lowercase, hyphens/underscores only
3. **Don't delete manually:** Use `./manage.sh refresh` for safety
4. **Check archives:** Old data in `data/archive/` before cleanup
5. **Edit client profile:** Update `context/client_profile.yaml` as you learn

---

## Quick Commands Cheat Sheet

```bash
# Setup (once)
./setup.sh && source .venv/bin/activate

# New client workflow
./init_client.sh
cp data.csv clients/X/data/raw/posts_performance.csv
./manage.sh process X
cat clients/X/data/processed/insights_report.md

# Update existing client
./manage.sh refresh X
cp new_data.csv clients/X/data/raw/posts_performance.csv
./manage.sh process X

# Cleanup
./manage.sh clean old-client
```

---

**Remember:** Data is versioned. Don't fear the refresh command!
