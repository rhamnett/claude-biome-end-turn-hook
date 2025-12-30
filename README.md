# Claude Code Hooks

This directory contains hooks that execute at specific points in Claude Code's workflow to enforce quality gates and automated checks.

## Hook Types

### End-of-Turn Hook (`end-of-turn.sh`)

Executes **after** Claude generates code changes but **before** the response is shown to the user.

**Purpose**: Enforce code quality standards using Biome linter/formatter

**What it checks**:
- Formatting issues (indentation, spacing, line endings)
- Linting errors (unused variables, type issues, etc.)
- Import sorting and organization

**Behavior**:
- ✅ If checks pass: Hook exits silently, response is shown to user
- ❌ If checks fail: Hook displays errors with fix suggestions, blocks response

## Usage

Hooks run automatically - no manual invocation needed. Claude Code will:

1. Generate code changes (Edit, Write tools)
2. Run `end-of-turn.sh` hook
3. If hook passes → Show response to user
4. If hook fails → Display error message with fix commands

## Testing the Hook

Test manually from project root:

```bash
# Make a change to a file
echo "// test" >> components/portal/sidebar.tsx

# Run the hook
.claude/hooks/end-of-turn.sh

# Clean up test change
git checkout components/portal/sidebar.tsx
```

## Fixing Quality Issues

If the hook fails, you'll see suggestions like:

```bash
❌ Quality checks failed!

To fix formatting issues, run:
  bunx biome check --write components/portal/sidebar.tsx

Or fix all issues in the project:
  bun run lint --write
```

## Hook Configuration

The hook checks only files modified in the current working directory:
- **Included**: `.ts`, `.tsx`, `.js`, `.jsx`, `.json`, `.jsonc` files
- **Excluded**: Files not tracked by git, unmodified files

## Disabling Hooks

If you need to temporarily disable hooks (not recommended):

1. Rename the hook: `mv end-of-turn.sh end-of-turn.sh.disabled`
2. Make your changes
3. Re-enable: `mv end-of-turn.sh.disabled end-of-turn.sh`

## Reference

Based on: [Claude Code: Use Hooks to Enforce End-of-Turn Quality Gates](https://jpcaparas.medium.com/claude-code-use-hooks-to-enforce-end-of-turn-quality-gates-5bed84e89a0d)

## Troubleshooting

**Hook doesn't run**:
- Ensure file is executable: `chmod +x .claude/hooks/end-of-turn.sh`
- Check file is in correct location: `.claude/hooks/end-of-turn.sh`

**False positives**:
- Run `bunx biome check --write .` to fix all auto-fixable issues
- Check `biome.json` configuration if issues persist

**Hook runs too slowly**:
- Hook only checks modified files (not entire codebase)
- Typical execution time: <2 seconds for 1-5 files
