#!/bin/bash

# ==========================================
# BUSINESS OBSERVER: Initial Setup
# Run once after cloning the project
# ==========================================

set -e

echo "🏗️  Setting up Business Observer..."

# Check if venv exists
if [ ! -d ".venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv .venv
    echo "✅ Virtual environment created"
else
    echo "✅ Virtual environment already exists"
fi

# Activate venv
echo "🔌 Activating virtual environment..."
source .venv/bin/activate

# Install dependencies
echo "📥 Installing dependencies..."
pip install --upgrade pip
pip install -r requirements.txt

# Create core directories
echo "📁 Creating directory structure..."
mkdir -p core_observers
mkdir -p core_processors
mkdir -p clients

# Make scripts executable
echo "🔧 Setting permissions..."
chmod +x init_client.sh
chmod +x manage.sh

echo ""
echo "════════════════════════════════════════════════════════════"
echo "✅ Setup Complete!"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "Next steps:"
echo "  1. Activate venv: source .venv/bin/activate"
echo "  2. Initialize a client: ./init_client.sh"
echo "  3. See all commands: ./manage.sh help"
echo ""
