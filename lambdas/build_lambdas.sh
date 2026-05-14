#!/bin/bash
set -e
LAMBDAS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$LAMBDAS_DIR"

echo "Building Lambda functions..."
rm -f chat_handler.zip menu_generator.zip

cd chat_handler
pip install -r requirements.txt -t . --quiet 2>/dev/null || true
zip -r ../chat_handler.zip . > /dev/null 2>&1
cd ..

cd menu_generator
pip install -r requirements.txt -t . --quiet 2>/dev/null || true
zip -r ../menu_generator.zip . > /dev/null 2>&1
cd ..

echo "✅ Lambda builds complete!"
ls -lh *.zip 2>/dev/null || echo "Note: Run 'pip install' first"
