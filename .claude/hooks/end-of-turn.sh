#!/usr/bin/env bash
# End-of-turn quality gate hook
# Runs Biome style checks on modified files before completing response
#
# This hook executes after Claude generates code changes and before the response
# is shown to the user. It ensures code quality standards are maintained.
#
# Reference: https://jpcaparas.medium.com/claude-code-use-hooks-to-enforce-end-of-turn-quality-gates-5bed84e89a0d

set -e  # Exit on error

echo "🔍 Running end-of-turn quality checks..."

# Get list of modified files (staged and unstaged) - disable color output
MODIFIED_FILES=$(git diff --no-color --name-only --diff-filter=ACMR HEAD 2>/dev/null || true)

if [ -z "$MODIFIED_FILES" ]; then
  echo "✅ No files modified - skipping quality checks"
  exit 0
fi

# Filter for files that Biome can check (TypeScript, JavaScript, JSON, etc.)
# Disable grep color output to avoid ANSI codes in filenames
CHECKABLE_FILES=$(echo "$MODIFIED_FILES" | grep --color=never -E '\.(ts|tsx|js|jsx|json|jsonc)$' || true)

if [ -z "$CHECKABLE_FILES" ]; then
  echo "✅ No checkable files modified - skipping quality checks"
  exit 0
fi

echo "📝 Checking modified files..."

# Convert newline-separated files to array for proper quoting
FILE_ARRAY=()
while IFS= read -r file; do
  [ -n "$file" ] && FILE_ARRAY+=("$file")
done <<< "$CHECKABLE_FILES"

# Run Biome check on modified files only
# --diagnostic-level=warn: Show warnings
# --no-errors-on-unmatched: Don't fail if some files can't be checked
if bunx biome check --diagnostic-level=warn --no-errors-on-unmatched "${FILE_ARRAY[@]}"; then
  echo "✅ All quality checks passed!"
  exit 0
else
  echo "❌ Quality checks failed!"
  echo ""
  echo "To fix formatting issues, run:"
  echo "  bunx biome check --write $CHECKABLE_FILES"
  echo ""
  echo "Or fix all issues in the project:"
  echo "  bun run lint --write"
  exit 1
fi
