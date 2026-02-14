#!/bin/bash

# ==========================================
# BUSINESS OBSERVER: Management CLI
# Central command for all operations
# ==========================================

# Ensure venv is activated
if [ -z "$VIRTUAL_ENV" ]; then
    echo "⚠️  Virtual environment not activated"
    echo "Run: source .venv/bin/activate"
    exit 1
fi

CLIENT_DIR="./clients"

# ==========================================
# COMMANDS
# ==========================================

cmd_list() {
    echo "📋 Existing Clients:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    if [ -d "$CLIENT_DIR" ] && [ "$(ls -A $CLIENT_DIR 2>/dev/null)" ]; then
        for client in "$CLIENT_DIR"/*; do
            if [ -d "$client" ]; then
                slug=$(basename "$client")
                if [ -f "$client/context/client_profile.yaml" ]; then
                    industry=$(grep "industry:" "$client/context/client_profile.yaml" | cut -d':' -f2 | xargs)
                    echo "  • $slug ($industry)"
                else
                    echo "  • $slug"
                fi
            fi
        done
    else
        echo "  (no clients yet)"
    fi
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

cmd_process() {
    if [ -z "$1" ]; then
        echo "❌ Usage: ./manage.sh process <client_slug>"
        exit 1
    fi
    
    CLIENT="$CLIENT_DIR/$1"
    
    if [ ! -d "$CLIENT" ]; then
        echo "❌ Client '$1' not found"
        exit 1
    fi
    
    echo "🔍 Processing data for: $1"
    cd "$CLIENT"
    
    # Detect data source and run appropriate processor
    if [ -f "data/raw/posts_performance.csv" ]; then
        echo "📊 Detected: Meta Business Suite export"
        python3 ../../core_processors/meta_processor.py
    else
        echo "⚠️  No recognized data files in data/raw/"
        echo "Expected: posts_performance.csv"
        exit 1
    fi
    
    cd - > /dev/null
    echo "✅ Processing complete"
}

cmd_refresh() {
    if [ -z "$1" ]; then
        echo "❌ Usage: ./manage.sh refresh <client_slug>"
        exit 1
    fi
    
    CLIENT="$CLIENT_DIR/$1"
    
    if [ ! -d "$CLIENT" ]; then
        echo "❌ Client '$1' not found"
        exit 1
    fi
    
    echo "♻️  Refreshing data for: $1"
    echo ""
    echo "This will:"
    echo "  1. Archive old processed data"
    echo "  2. Clear analysis outputs"
    echo "  3. Ready for new data upload"
    echo ""
    read -p "Continue? [y/N] " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Cancelled"
        exit 0
    fi
    
    # Create archive
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    ARCHIVE_DIR="$CLIENT/data/archive/$TIMESTAMP"
    mkdir -p "$ARCHIVE_DIR"
    
    # Move processed data to archive
    if [ -d "$CLIENT/data/processed" ]; then
        mv "$CLIENT/data/processed" "$ARCHIVE_DIR/"
        mkdir -p "$CLIENT/data/processed"
        echo "✅ Archived processed data"
    fi
    
    # Clear analysis outputs
    if [ -d "$CLIENT/analysis/insights" ]; then
        mv "$CLIENT/analysis/insights" "$ARCHIVE_DIR/"
        mkdir -p "$CLIENT/analysis/insights"
        echo "✅ Archived analysis insights"
    fi
    
    echo ""
    echo "✅ Client '$1' refreshed"
    echo "📁 Old data archived to: data/archive/$TIMESTAMP/"
    echo ""
    echo "Next: Upload new data to data/raw/ and run:"
    echo "  ./manage.sh process $1"
}

cmd_clean() {
    if [ -z "$1" ]; then
        echo "❌ Usage: ./manage.sh clean <client_slug>"
        exit 1
    fi
    
    CLIENT="$CLIENT_DIR/$1"
    
    if [ ! -d "$CLIENT" ]; then
        echo "❌ Client '$1' not found"
        exit 1
    fi
    
    echo "🗑️  DANGER: Delete client '$1'?"
    echo ""
    echo "This will permanently remove:"
    echo "  • All data (raw, processed, archived)"
    echo "  • All analysis outputs"
    echo "  • Client configuration"
    echo ""
    read -p "Type client slug to confirm: " CONFIRM
    
    if [ "$CONFIRM" != "$1" ]; then
        echo "Cancelled (slug didn't match)"
        exit 0
    fi
    
    rm -rf "$CLIENT"
    echo "✅ Client '$1' deleted"
}

cmd_archive() {
    echo "📦 Archived Clients:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    if [ -d "$CLIENT_DIR/_archive" ] && [ "$(ls -A $CLIENT_DIR/_archive 2>/dev/null)" ]; then
        for client in "$CLIENT_DIR/_archive"/*; do
            if [ -d "$client" ]; then
                slug=$(basename "$client")
                echo "  • $slug"
            fi
        done
    else
        echo "  (no archived clients)"
    fi
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

cmd_help() {
    cat << 'EOF'
╔══════════════════════════════════════════════════════════╗
║          BUSINESS OBSERVER - Management CLI             ║
╚══════════════════════════════════════════════════════════╝

USAGE: ./manage.sh <command> [options]

COMMANDS:

  list                  List all clients
  
  process <slug>        Process uploaded data for a client
                        Auto-detects data source type
  
  refresh <slug>        Archive old data and prepare for new upload
                        Preserves data history in archive/
  
  clean <slug>          Permanently delete a client
                        (requires confirmation)
  
  archive               List archived clients
  
  help                  Show this help message

EXAMPLES:

  # See all clients
  ./manage.sh list
  
  # Process new data
  ./manage.sh process noboavash
  
  # Start fresh analysis (keeps old data archived)
  ./manage.sh refresh noboavash
  
  # Delete a client entirely
  ./manage.sh clean old-client

DATA VERSIONING:

  Each time you run 'refresh', old data is archived with timestamp:
    clients/<slug>/data/archive/20260215_001234/

  This allows you to:
    - Track changes over time
    - Revert if needed
    - Compare before/after

EOF
}

# ==========================================
# MAIN
# ==========================================

COMMAND="${1:-help}"

case "$COMMAND" in
    list)
        cmd_list
        ;;
    process)
        cmd_process "$2"
        ;;
    refresh)
        cmd_refresh "$2"
        ;;
    clean)
        cmd_clean "$2"
        ;;
    archive)
        cmd_archive
        ;;
    help|--help|-h)
        cmd_help
        ;;
    *)
        echo "❌ Unknown command: $COMMAND"
        echo "Run: ./manage.sh help"
        exit 1
        ;;
esac
