#!/bin/bash
#
# Xman Memory System Migration Script
# Version: 2.0.0
#
# Usage:
#   ./migrate.sh check                    - Check current version and available updates
#   ./migrate.sh upgrade                  - Upgrade to latest version
#   ./migrate.sh backup                   - Create backup only
#   ./migrate.sh rollback --backup-dir PATH - Rollback from backup
#   ./migrate.sh history                  - Show migration history
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Version constants
CURRENT_VERSION="2.0.0"
MIN_COMPATIBLE_VERSION="1.0.0"
VERSION_FILE=".memory-version"
BACKUP_BASE_DIR=".memory-backup"
HISTORY_FILE=".memory-history.log"

# Default options
BACKUP_DIR=""
DRY_RUN=false
FORCE=false

# Print functions
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Show help
show_help() {
    cat << EOF
Xman Memory System Migration Script v${CURRENT_VERSION}

Usage: $0 <command> [options]

Commands:
    check                   Check current version and available updates
    upgrade                 Upgrade to latest version (with automatic backup)
    backup                  Create backup without upgrading
    rollback                Rollback from a previous backup
    history                 Show migration history

Options:
    --backup-dir PATH       Specify backup directory
    --dry-run               Show what would be done without making changes
    --force                 Skip confirmation prompts
    -h, --help              Show this help message

Examples:
    $0 check
    $0 upgrade --backup-dir ./my-backup
    $0 rollback --backup-dir .memory-backup/20240101_120000
    $0 history
EOF
}

# Parse version string to comparable number
# Format: major.minor.patch -> MMmmpp (e.g., 2.1.3 -> 20103)
version_to_number() {
    local version=$1
    local major minor patch
    IFS='.' read -r major minor patch <<< "$version"
    printf "%02d%02d%02d" "$major" "$minor" "$patch"
}

# Compare two versions
# Returns: 0 if equal, 1 if first > second, 2 if first < second
compare_versions() {
    local v1=$(version_to_number "$1")
    local v2=$(version_to_number "$2")

    if [ "$v1" -eq "$v2" ]; then
        echo "equal"
    elif [ "$v1" -gt "$v2" ]; then
        echo "greater"
    else
        echo "less"
    fi
}

# Get current installed version
get_current_version() {
    if [ -f "$VERSION_FILE" ]; then
        cat "$VERSION_FILE"
    elif [ -f "CLAUDE.md" ] || [ -f "MEMORY.md" ] || [ -d "memory" ]; then
        # Legacy system without version file
        echo "1.0.0-legacy"
    else
        echo "none"
    fi
}

# Detect template tier
detect_tier() {
    local tier="unknown"

    if [ -d ".context" ]; then
        if [ -f ".context/environment.md" ] || [ -d ".context/archive" ]; then
            tier="enterprise"
        else
            tier="standard"
        fi
    elif [ -f "CLAUDE.md" ] || [ -f "MEMORY.md" ]; then
        tier="lightweight"
    fi

    echo "$tier"
}

# Create backup
create_backup() {
    local backup_name=$(date +%Y%m%d_%H%M%S)
    local target_dir="${BACKUP_DIR:-$BACKUP_BASE_DIR/$backup_name}"

    log_info "Creating backup at: $target_dir"

    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY RUN] Would create backup directory: $target_dir"
        return 0
    fi

    mkdir -p "$target_dir"

    # Backup files with existence check
    local files_backed_up=()

    [ -f "$VERSION_FILE" ] && cp "$VERSION_FILE" "$target_dir/" && files_backed_up+=("$VERSION_FILE")
    [ -f "CLAUDE.md" ] && cp "CLAUDE.md" "$target_dir/" && files_backed_up+=("CLAUDE.md")
    [ -f "AGENT.md" ] && cp "AGENT.md" "$target_dir/" && files_backed_up+=("AGENT.md")
    [ -f "MEMORY.md" ] && cp "MEMORY.md" "$target_dir/" && files_backed_up+=("MEMORY.md")
    [ -d "memory" ] && cp -r "memory" "$target_dir/" && files_backed_up+=("memory/")
    [ -d ".context" ] && cp -r ".context" "$target_dir/" && files_backed_up+=(".context/")

    # Create backup manifest
    cat > "$target_dir/BACKUP_MANIFEST.md" << EOF
# Memory System Backup

**Backup Time**: $(date)
**Original Version**: $(get_current_version)
**Template Tier**: $(detect_tier)

## Backed Up Files
$(printf '- %s\n' "${files_backed_up[@]}")

## Restoration
To restore this backup:
\`\`\`bash
./scripts/migrate.sh rollback --backup-dir $target_dir
\`\`\`
EOF

    log_success "Backup created successfully"
    echo "$target_dir"
}

# Check command
do_check() {
    local current_version=$(get_current_version)
    local tier=$(detect_tier)

    echo ""
    echo "================================"
    echo "  Xman Memory System Status"
    echo "================================"
    echo ""
    echo "Current Version:    $current_version"
    echo "Latest Version:     $CURRENT_VERSION"
    echo "Template Tier:      $tier"
    echo ""

    if [ "$current_version" = "none" ]; then
        log_info "No memory system detected. Run '/Xman-memory-init' to initialize."
    elif [ "$current_version" = "$CURRENT_VERSION" ]; then
        log_success "Memory system is up to date."
    else
        local cmp=$(compare_versions "$current_version" "$CURRENT_VERSION")
        if [ "$cmp" = "less" ]; then
            log_warning "Update available! Current: $current_version → Latest: $CURRENT_VERSION"
            echo ""
            echo "Run './scripts/migrate.sh upgrade' to update."
        elif [ "$cmp" = "greater" ]; then
            log_warning "Installed version ($current_version) is newer than expected ($CURRENT_VERSION)"
        fi
    fi

    # Show existing files
    echo ""
    echo "Existing Files:"
    [ -f "CLAUDE.md" ] && echo "  ✓ CLAUDE.md"
    [ -f "AGENT.md" ] && echo "  ✓ AGENT.md"
    [ -f "MEMORY.md" ] && echo "  ✓ MEMORY.md"
    [ -f "$VERSION_FILE" ] && echo "  ✓ $VERSION_FILE"
    [ -d "memory" ] && echo "  ✓ memory/"
    [ -d ".context" ] && echo "  ✓ .context/"
    echo ""
}

# Upgrade command
do_upgrade() {
    local current_version=$(get_current_version)

    if [ "$current_version" = "none" ]; then
        log_error "No memory system found. Use '/Xman-memory-init' to initialize a new system."
        exit 1
    fi

    if [ "$current_version" = "$CURRENT_VERSION" ]; then
        log_success "Already at latest version ($CURRENT_VERSION)"
        exit 0
    fi

    # Analyze migration
    echo ""
    echo "================================"
    echo "  Migration Analysis"
    echo "================================"
    echo ""
    echo "Current Version: $current_version"
    echo "Target Version:  $CURRENT_VERSION"
    echo ""

    # Determine migration type
    local migration_type="incremental"
    local risk_level="low"

    if [[ "$current_version" == *"legacy"* ]]; then
        migration_type="legacy"
        risk_level="medium"
        log_warning "Migrating from legacy system (no version file)"
    fi

    # Show what will change
    echo "Migration Type: $migration_type"
    echo "Risk Level:     $risk_level"
    echo ""

    # Confirmation
    if [ "$FORCE" != true ] && [ "$DRY_RUN" != true ]; then
        read -p "Continue with migration? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "Migration cancelled."
            exit 0
        fi
    fi

    # Create backup first
    local backup_path=$(create_backup)
    log_info "Backup saved to: $backup_path"

    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY RUN] Would perform migration from $current_version to $CURRENT_VERSION"
        exit 0
    fi

    # Perform migration
    log_info "Performing migration..."

    # Update version file
    echo "$CURRENT_VERSION" > "$VERSION_FILE"

    # Log to history
    echo "$(date): Migrated from $current_version to $CURRENT_VERSION (backup: $backup_path)" >> "$HISTORY_FILE"

    log_success "Migration completed successfully!"
    log_info "Backup location: $backup_path"
    log_info "To rollback: ./scripts/migrate.sh rollback --backup-dir $backup_path"
}

# Rollback command
do_rollback() {
    if [ -z "$BACKUP_DIR" ]; then
        log_error "No backup directory specified. Use --backup-dir option."
        exit 1
    fi

    if [ ! -d "$BACKUP_DIR" ]; then
        log_error "Backup directory not found: $BACKUP_DIR"
        exit 1
    fi

    if [ ! -f "$BACKUP_DIR/BACKUP_MANIFEST.md" ]; then
        log_error "Invalid backup directory (missing manifest)"
        exit 1
    fi

    echo ""
    echo "================================"
    echo "  Rollback Preview"
    echo "================================"
    echo ""
    cat "$BACKUP_DIR/BACKUP_MANIFEST.md"
    echo ""

    if [ "$FORCE" != true ]; then
        read -p "Proceed with rollback? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "Rollback cancelled."
            exit 0
        fi
    fi

    log_info "Restoring from backup: $BACKUP_DIR"

    # Restore files
    [ -f "$BACKUP_DIR/$VERSION_FILE" ] && cp "$BACKUP_DIR/$VERSION_FILE" ./
    [ -f "$BACKUP_DIR/CLAUDE.md" ] && cp "$BACKUP_DIR/CLAUDE.md" ./
    [ -f "$BACKUP_DIR/AGENT.md" ] && cp "$BACKUP_DIR/AGENT.md" ./
    [ -f "$BACKUP_DIR/MEMORY.md" ] && cp "$BACKUP_DIR/MEMORY.md" ./
    [ -d "$BACKUP_DIR/memory" ] && rm -rf memory && cp -r "$BACKUP_DIR/memory" ./
    [ -d "$BACKUP_DIR/.context" ] && rm -rf .context && cp -r "$BACKUP_DIR/.context" ./

    # Log to history
    echo "$(date): Rolled back from backup: $BACKUP_DIR" >> "$HISTORY_FILE"

    log_success "Rollback completed successfully!"
}

# History command
do_history() {
    echo ""
    echo "================================"
    echo "  Migration History"
    echo "================================"
    echo ""

    if [ -f "$HISTORY_FILE" ]; then
        cat "$HISTORY_FILE"
    else
        log_info "No migration history found."
    fi
    echo ""
}

# Main script
main() {
    if [ $# -eq 0 ]; then
        show_help
        exit 1
    fi

    # Parse command
    local command=$1
    shift

    # Parse options
    while [[ $# -gt 0 ]]; do
        case $1 in
            --backup-dir)
                BACKUP_DIR="$2"
                shift 2
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --force)
                FORCE=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done

    # Execute command
    case $command in
        check)
            do_check
            ;;
        upgrade)
            do_upgrade
            ;;
        backup)
            create_backup
            ;;
        rollback)
            do_rollback
            ;;
        history)
            do_history
            ;;
        -h|--help)
            show_help
            ;;
        *)
            log_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

main "$@"