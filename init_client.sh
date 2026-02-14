#!/bin/bash

# ==========================================
# BUSINESS OBSERVER: Client Initialization
# Creates a new client project structure
# ==========================================

# Ensure venv is activated
if [ -z "$VIRTUAL_ENV" ]; then
    echo "⚠️  Virtual environment not activated"
    echo "Run: source .venv/bin/activate"
    exit 1
fi

clear
echo "════════════════════════════════════════════════════════════"
echo "🔍 BUSINESS OBSERVER: New Client Setup"
echo "════════════════════════════════════════════════════════════"
echo ""

# ==========================================
# CLIENT IDENTITY
# ==========================================

read -p "📋 Client Slug (lowercase, no spaces): " CLIENT_SLUG
read -p "🏢 Industry: " INDUSTRY

# Validate slug
if [[ ! "$CLIENT_SLUG" =~ ^[a-z0-9_-]+$ ]]; then
    echo "❌ Invalid slug. Use only: a-z, 0-9, -, _"
    exit 1
fi

# Check if exists
if [ -d "./clients/$CLIENT_SLUG" ]; then
    echo "❌ Client '$CLIENT_SLUG' already exists"
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 BUSINESS CONTEXT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Revenue Status
echo "💰 Revenue Status:"
echo "  1) Pre-revenue (No sales yet)"
echo "  2) Early revenue (Inconsistent)"
echo "  3) Established (Regular sales)"
read -p "Select [1-3]: " REVENUE_STATUS

# Digital Channels
echo ""
echo "🌐 Digital Presence (comma-separated):"
echo "  Examples: facebook,instagram,website,shopify,tiktok"
read -p "Channels: " CHANNELS

# Data Maturity
echo ""
echo "📈 Current Data Collection:"
echo "  1) None (just posting/selling)"
echo "  2) Basic (platform insights only)"
echo "  3) Intermediate (pixel + some analytics)"
echo "  4) Advanced (full tracking)"
read -p "Select [1-4]: " DATA_MATURITY

# Primary Objectives
echo ""
echo "🎯 Primary Objectives (comma-separated):"
echo "  icp       - Who is my customer?"
echo "  content   - What content works?"
echo "  journey   - How do people find/buy?"
echo "  cac       - Customer acquisition cost?"
echo "  retention - Are customers returning?"
echo "  conversion- Why aren't visitors buying?"
read -p "Objectives: " OBJECTIVES

# ==========================================
# CREATE STRUCTURE
# ==========================================

BASE_DIR="./clients/$CLIENT_SLUG"
echo ""
echo "🏗️  Creating project structure..."

# Core directories
mkdir -p "$BASE_DIR/context"
mkdir -p "$BASE_DIR/data/raw"
mkdir -p "$BASE_DIR/data/processed"
mkdir -p "$BASE_DIR/data/archive"
mkdir -p "$BASE_DIR/analysis/insights"
mkdir -p "$BASE_DIR/analysis/reports"

# ==========================================
# GENERATE CLIENT PROFILE
# ==========================================

cat << EOF > "$BASE_DIR/context/client_profile.yaml"
# ==========================================
# CLIENT PROFILE: $CLIENT_SLUG
# Generated: $(date +%Y-%m-%d)
# ==========================================

client:
  slug: $CLIENT_SLUG
  industry: $INDUSTRY
  
business_maturity:
  revenue_status: $REVENUE_STATUS
  data_maturity: $DATA_MATURITY
  
digital_presence:
  channels: [$CHANNELS]
  
objectives:
  primary: [$OBJECTIVES]
  
notes: |
  Add observations and learnings here.
  This file evolves with your understanding of the client.
EOF

# ==========================================
# CREATE DATA README
# ==========================================

cat << EOF > "$BASE_DIR/data/raw/README.md"
# Data Upload Instructions

Place your raw data files here.

## Supported Data Sources

### Meta Business Suite
- **File:** \`posts_performance.csv\`
- **Export from:** Meta Business Suite → Insights → Export
- **Columns needed:** Reach, Engagement, Post type, etc.

### Custom CSV
- Define your own format in \`context/data_schema.yaml\`

## After Upload

Run: \`./manage.sh process $CLIENT_SLUG\`

## Data Versioning

- Each processing creates timestamped archive
- Old data preserved in \`../archive/\`
- Safe to re-upload and reprocess
EOF

# ==========================================
# CREATE NEXT STEPS GUIDE
# ==========================================

cat << EOF > "$BASE_DIR/NEXT_STEPS.md"
# 🚀 Next Steps: $CLIENT_SLUG

**Initialized:** $(date +%Y-%m-%d)

## Immediate Actions

### 1. Upload Data
Place data files in \`data/raw/\`:
- Meta Business Suite: \`posts_performance.csv\`
- Other sources: See \`data/raw/README.md\`

### 2. Process Data
\`\`\`bash
./manage.sh process $CLIENT_SLUG
\`\`\`

### 3. Review Outputs
Check \`data/processed/\` and \`analysis/insights/\`

## Data Versioning

Every time you refresh:
\`\`\`bash
./manage.sh refresh $CLIENT_SLUG
\`\`\`

Old data archived to \`data/archive/<timestamp>/\`

## Quick Commands

\`\`\`bash
# List all clients
./manage.sh list

# Refresh this client (archive + clean)
./manage.sh refresh $CLIENT_SLUG

# Delete this client
./manage.sh clean $CLIENT_SLUG
\`\`\`
EOF

# ==========================================
# COMPLETION
# ==========================================

echo "✅ Directories created"
echo "✅ Client profile generated"
echo "✅ Documentation added"
echo ""
echo "════════════════════════════════════════════════════════════"
echo "✅ Client '$CLIENT_SLUG' initialized!"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "📂 Location: $BASE_DIR/"
echo ""
echo "📖 Next Steps:"
echo "   1. Read: $BASE_DIR/NEXT_STEPS.md"
echo "   2. Upload data to: $BASE_DIR/data/raw/"
echo "   3. Process: ./manage.sh process $CLIENT_SLUG"
echo ""
echo "💡 Tip: Edit context/client_profile.yaml as you learn more"
echo "════════════════════════════════════════════════════════════"
