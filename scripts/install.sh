#!/bin/bash
set -euo pipefail

# Loop Engineering — Hermes Agent Install
# Usage: curl -fsSL https://raw.githubusercontent.com/ctahok/LoopEngineering/main/scripts/install.sh | bash

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}=== Loop Engineering Installer ===${NC}"

# Detect Hermes home
HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
if [ ! -d "$HERMES_HOME" ]; then
  echo -e "${RED}ERROR: Hermes home not found at $HERMES_HOME${NC}"
  echo "Set HERMES_HOME or run Hermes at least once."
  exit 1
fi

# Determine repo path
REPO_DIR="${LOOP_REPO_DIR:-$HOME/LoopEngineering}"
if [ ! -d "$REPO_DIR" ]; then
  echo "Cloning LoopEngineering..."
  git clone https://github.com/ctahok/LoopEngineering.git "$REPO_DIR"
fi

cd "$REPO_DIR"

# Create directory structure
echo "Creating loop directories..."
mkdir -p "$HERMES_HOME/loops/state"
mkdir -p "$HERMES_HOME/loops/templates"

# Install skill
echo "Installing loop-engineering skill..."
mkdir -p "$HERMES_HOME/skills/loop-engineering/templates"
cp -r skills/loop-engineering/SKILL.md "$HERMES_HOME/skills/loop-engineering/"
cp -r skills/loop-engineering/templates/* "$HERMES_HOME/skills/loop-engineering/templates/" 2>/dev/null || true

# Install state templates
echo "Installing state templates..."
cp -r state-templates/* "$HERMES_HOME/loops/state-templates/" 2>/dev/null || {
  mkdir -p "$HERMES_HOME/loops/state-templates"
  cp -r state-templates/* "$HERMES_HOME/loops/state-templates/"
}

# Install YAML templates
echo "Installing YAML templates..."
cp -r loops/templates/* "$HERMES_HOME/loops/templates/" 2>/dev/null || true

# Install scripts
echo "Installing scripts..."
mkdir -p "$HERMES_HOME/scripts"
cp scripts/*.sh "$HERMES_HOME/scripts/" 2>/dev/null || true
chmod +x "$HERMES_HOME/scripts/"*.sh 2>/dev/null || true

# Copy patterns for reference
echo "Installing pattern docs..."
mkdir -p "$HERMES_HOME/loops/patterns"
cp patterns/*.md "$HERMES_HOME/loops/patterns/" 2>/dev/null || true

# Autoload the skill (append if not already present)
if ! grep -q "loop-engineering" "$HERMES_HOME/config.yaml" 2>/dev/null; then
  echo "Add 'loop-engineering' to skills.autoload in config.yaml for automatic loading."
  echo "  skills:"
  echo "    autoload:"
  echo "      - loop-engineering"
fi

echo ""
echo -e "${GREEN}=== Install Complete ===${NC}"
echo ""
echo "Next steps:"
echo "  1. Copy a state template:"
echo "     cp ~/.hermes/loops/state-templates/adversarial.json ~/.hermes/loops/state/my-first-loop.json"
echo ""
echo "  2. Edit the target and provider fields:"
echo "     vim ~/.hermes/loops/state/my-first-loop.json"
echo ""
echo "  3. Wire a cron job:"
echo "     hermes cron create \"*/15 * * * *\" \\"
echo "       --name \"my-first-loop\" \\"
echo "       --skills loop-engineering \\"
echo "       --prompt \"Run the adversarial loop 'my-first-loop'. State at ~/.hermes/loops/state/my-first-loop.json\""
echo ""
echo "See README.md for pattern documentation and GLOSSARY.md for architecture."
