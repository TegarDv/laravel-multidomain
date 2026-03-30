#!/bin/bash
#
# Setup a site directory with shared vendor/node_modules from root.
#
# Usage:
#   ./scripts/setup-site.sh <site_name>
#
# Example:
#   ./scripts/setup-site.sh site_1
#
# What it does:
#   1. Removes any existing vendor/ and node_modules/ real directories
#   2. Creates symlinks to the root project's vendor/ and node_modules/
#   3. Copies .env.example to .env if .env doesn't exist
#   4. Creates required storage subdirectories
#
# For cPanel (Linux):  Uses ln -s (symlinks)
# For Windows:         Use mklink /J (junctions) manually — see CPANEL.md
#

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SITE_NAME="$1"
SITE_DIR="$ROOT_DIR/sites/$SITE_NAME"

# --- Validation ---

if [ -z "$SITE_NAME" ]; then
    echo "Usage: $0 <site_name>"
    echo ""
    echo "Available sites:"
    ls -1 "$ROOT_DIR/sites/" 2>/dev/null || echo "  (none)"
    exit 1
fi

if [ ! -d "$SITE_DIR" ]; then
    echo "Error: sites/$SITE_NAME does not exist"
    exit 1
fi

if [ ! -d "$ROOT_DIR/vendor" ]; then
    echo "Error: root vendor/ directory not found. Run 'composer install' from root first."
    exit 1
fi

# --- Setup vendor symlink ---

cd "$SITE_DIR"

if [ -d "vendor" ] && [ ! -L "vendor" ]; then
    echo "  Removing existing vendor/ directory..."
    rm -rf vendor
fi

if [ ! -L "vendor" ]; then
    ln -s ../../vendor vendor
    echo "  ✓ vendor → ../../vendor (symlink)"
else
    echo "  ✓ vendor symlink already exists"
fi

# --- Setup node_modules symlink ---

if [ -d "node_modules" ] && [ ! -L "node_modules" ]; then
    echo "  Removing existing node_modules/ directory..."
    rm -rf node_modules
fi

if [ ! -L "node_modules" ]; then
    ln -s ../../node_modules node_modules
    echo "  ✓ node_modules → ../../node_modules (symlink)"
else
    echo "  ✓ node_modules symlink already exists"
fi

# --- Setup .env ---

if [ ! -f ".env" ] && [ -f ".env.example" ]; then
    cp .env.example .env
    echo "  ✓ .env created from .env.example"
elif [ -f ".env" ]; then
    echo "  ✓ .env already exists"
else
    echo "  ⚠ No .env or .env.example found"
fi

# --- Setup storage directories ---

mkdir -p storage/app/public
mkdir -p storage/framework/cache/data
mkdir -p storage/framework/sessions
mkdir -p storage/framework/testing
mkdir -p storage/framework/views
mkdir -p storage/logs
echo "  ✓ storage directories created"

# --- Done ---

echo ""
echo "✓ Site '$SITE_NAME' setup complete!"
echo ""
echo "Next steps:"
echo "  cd sites/$SITE_NAME"
echo "  php artisan key:generate    # If new site"
echo "  php artisan migrate         # Setup database"
echo "  php artisan storage:link    # Create public storage symlink"
echo "  npm run build               # Build frontend assets"
