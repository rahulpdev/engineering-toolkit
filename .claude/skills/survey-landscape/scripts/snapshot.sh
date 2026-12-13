#!/usr/bin/env bash
# Prints the project snapshot that the surveyor sub-agent reads first.

echo "All files kept in git:"
git ls-files
echo

echo "Directory structure (3 levels deep):"
tree -L 3 -I 'node_modules|__pycache__|.git|dist|build|.venv|worktrees'
echo

echo "Recent development activity:"
git log -10 --oneline
echo

echo "Uncommitted changes:"
git status
