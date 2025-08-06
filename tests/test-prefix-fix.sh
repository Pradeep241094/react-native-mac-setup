#!/bin/bash

# Quick test for PREFIX handling
echo "==> Testing PREFIX conflict resolution"

# Simulate the PREFIX issue
export PREFIX="/opt/homebrew"
echo "🧪 Set PREFIX to: $PREFIX"

# Test the fix logic
if [ -n "$PREFIX" ]; then
  echo "🔧 Temporarily unsetting PREFIX environment variable for NVM compatibility"
  echo "   Original PREFIX: $PREFIX"
  ORIGINAL_PREFIX="$PREFIX"
  unset PREFIX
fi

echo "✅ PREFIX is now: ${PREFIX:-'(unset)'}"

# Try to load NVM (this should work now)
export NVM_DIR="$HOME/.nvm"
if [ -s "/opt/homebrew/opt/nvm/nvm.sh" ]; then
  echo "📦 Found NVM at Homebrew location, loading..."
  source "/opt/homebrew/opt/nvm/nvm.sh"
  if command -v nvm &>/dev/null; then
    echo "✅ NVM loaded successfully!"
    echo "   NVM version: $(nvm --version)"
  else
    echo "❌ NVM failed to load"
  fi
else
  echo "⚠️  NVM not found at /opt/homebrew/opt/nvm/nvm.sh"
fi

# Restore PREFIX
if [ -n "$ORIGINAL_PREFIX" ]; then
  echo "🔧 Restoring PREFIX environment variable"
  export PREFIX="$ORIGINAL_PREFIX"
  echo "✅ PREFIX restored to: $PREFIX"
fi

echo "�� Test completed!" 