#!/usr/bin/env python3
"""
Business Observer: Data Processing Pipeline
Dynamically processes different data sources based on client context.
"""

import os
import sys
import yaml
import pandas as pd
from pathlib import Path

# Load client context
context_path = Path(__file__).parent / "context" / "client_profile.yaml"
with open(context_path) as f:
    client_config = yaml.safe_load(f)

print(f"🔍 Processing data for: {client_config['client']['slug']}")
print(f"📊 Channels: {', '.join(client_config['digital_presence']['channels'])}")

# Detect available data files
data_dir = Path(__file__).parent / "data" / "raw"
data_files = list(data_dir.glob("*.csv")) + list(data_dir.glob("*.json"))

if not data_files:
    print("⚠️  No data files found in data/raw/")
    print("💡 Expected formats:")
    print("   - Social media exports: posts.csv, comments.json")
    print("   - Sales data: sales.csv")
    print("   - Ad data: ads_manager_export.csv")
    sys.exit(1)

print(f"\n📁 Found {len(data_files)} data files:")
for f in data_files:
    print(f"   - {f.name}")

# Processing logic will be added based on active modules
print("\n⏳ Processing pipeline ready. Implement analysis logic based on active modules.")
