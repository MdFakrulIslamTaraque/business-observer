# Business Observer

**Production-Ready System for Business Data Intelligence**

A modular, reusable framework for analyzing business performance across different client types and platforms.

---

## 🚀 Quick Start

### Initial Setup (One Time)
```bash
# Clone and setup
git clone <repo>
cd business-observer
chmod +x setup.sh
./setup.sh
```

This creates:
- Virtual environment (`.venv/`)
- Installs dependencies
- Sets up directory structure

### Activate Virtual Environment
```bash
source .venv/bin/activate
```

**Important:** Always activate venv before running commands.

---

## 📋 Basic Workflow

### 1. Create a New Client
```bash
./init_client.sh
```

Answer the prompts:
- Client slug (e.g., `noboavash`)
- Industry
- Revenue status
- Digital channels
- Data maturity
- Objectives

### 2. Upload Data
Place raw data in:
```
clients/<slug>/data/raw/
```

Supported formats:
- **Meta Business Suite:** `posts_performance.csv`
- More processors coming

### 3. Process Data
```bash
./manage.sh process <slug>
```

Auto-detects data source and runs appropriate processor.

### 4. Review Results
```
clients/<slug>/data/processed/       # Processed CSVs
clients/<slug>/analysis/insights/    # Generated reports
```

---

## 🛠️ Management Commands

```bash
# List all clients
./manage.sh list

# Process uploaded data
./manage.sh process <slug>

# Refresh client (archive old data, start fresh)
./manage.sh refresh <slug>

# Delete client entirely
./manage.sh clean <slug>

# List archived clients
./manage.sh archive

# Show help
./manage.sh help
```

---

## 📊 Data Versioning

Every time you run `refresh`, old data is automatically archived:

```
clients/<slug>/data/archive/20260215_001234/
  ├── processed/      # Previous analysis
  └── insights/       # Previous reports
```

**Benefits:**
- Track changes over time
- Compare before/after
- Revert if needed
- Never lose data

---

## 🗂️ Project Structure

```
business-observer/
├── setup.sh                 # Initial project setup
├── init_client.sh           # Create new client
├── manage.sh                # All operations CLI
├── requirements.txt         # Python dependencies
├── .venv/                   # Virtual environment
├── core_observers/          # Reusable analysis agents
├── core_processors/         # Data processing scripts
│   └── meta_processor.py    # Meta Business Suite processor
└── clients/                 # Client instances
    └── <slug>/
        ├── context/
        │   └── client_profile.yaml
        ├── data/
        │   ├── raw/         # Upload here
        │   ├── processed/   # Auto-generated
        │   └── archive/     # Versioned history
        └── analysis/
            └── insights/    # Final outputs
```

---

## 🔄 Typical Usage Pattern

```bash
# Step 1: Setup (once)
./setup.sh
source .venv/bin/activate

# Step 2: New client
./init_client.sh
# → Creates clients/acme/

# Step 3: Upload data
cp meta_export.csv clients/acme/data/raw/posts_performance.csv

# Step 4: Process
./manage.sh process acme

# Step 5: Review
cat clients/acme/data/processed/insights_report.md

# Step 6: Client wants updated analysis (2 weeks later)
./manage.sh refresh acme           # Archives old data
cp new_export.csv clients/acme/data/raw/posts_performance.csv
./manage.sh process acme           # Fresh analysis
```

---

## 🎯 Design Philosophy

### Modular
- Core processors work for any client
- Client-specific data isolated
- Easy to add new data sources

### Reusable
- One processor, many clients
- Improvements benefit all
- No code duplication

### Safe
- Data versioning prevents loss
- Archives preserve history
- Confirmations on destructive actions

### Lightweight
- Minimal dependencies
- No complex frameworks
- Pure Python + bash

---

## 🔧 Adding New Data Sources

1. Create processor: `core_processors/your_processor.py`
2. Update `manage.sh` to detect your data format
3. Process runs automatically

Example:
```python
# core_processors/shopify_processor.py
import csv

# Read from data/raw/shopify_orders.csv
# Write to data/processed/
# Auto-works for all clients
```

---

## 💡 Best Practices

### Virtual Environment
Always activate before working:
```bash
source .venv/bin/activate
```

### Data Versioning
Use `refresh` instead of manual deletion:
```bash
# ❌ Don't: rm -rf clients/acme/data/processed
# ✅ Do:
./manage.sh refresh acme
```

### Client Organization
Use descriptive slugs:
```
✅ vervemenbd
✅ daily-scroll-down
❌ client1
❌ test
```

---

## 🧹 Cleanup

### Remove Demo/Example Files
Already cleaned in production structure.

### Archive Inactive Client
```bash
# Move to archive (preserves data)
mv clients/old-client clients/_archive/old-client
```

### Delete Client Permanently
```bash
./manage.sh clean old-client
```

---

## 📦 Dependencies

Minimal Python requirements:
- `pandas` - Data processing
- `pyyaml` - Config files

Install via:
```bash
source .venv/bin/activate
pip install -r requirements.txt
```

---

## 🤝 Contributing

Add new processors:
1. Create in `core_processors/`
2. Update `manage.sh` detection logic
3. Add docs

---

## 📝 License

[Your License]

---

**Built for businesses at every stage. Modular. Versioned. Production-ready.**
