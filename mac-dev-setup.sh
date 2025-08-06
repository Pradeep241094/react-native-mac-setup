#!/bin/bash

# ------------------------------
# 🚀 Mac Dev + React Native Setup Script (Apple Silicon M1/M2/M3/M4)
# ------------------------------
# 
# Usage:
#   ./mac-dev-setup.sh                    # Interactive mode (default)
#   INTERACTIVE=false ./mac-dev-setup.sh  # Non-interactive mode (uses defaults)
#
# This script will:
# ✅ Install Homebrew and essential packages
# ✅ Set up Java, Node.js (with version choice), and Python
# ✅ Configure Android SDK paths for React Native
# ✅ Create a React Native starter project
# ✅ Configure Gradle to work with your Node.js installation
#

set -e  # exit on any error

function print_step() {
  echo -e "\n\033[1;34m==> $1\033[0m"
}

function prompt_user() {
  local prompt="$1"
  local default="$2"
  
  if [ "${INTERACTIVE:-true}" = "false" ]; then
    echo "Non-interactive mode: Using default option $default" >&2
    echo $default
    return 0
  else
    while true; do
      read -p "$prompt" choice
      case $choice in
        1|2) 
          echo $choice
          return 0
          ;;
        "") 
          echo $default
          return 0
          ;;
        *) 
          echo "Please enter 1 or 2" >&2
          ;;
      esac
    done
  fi
}

function check_and_install() {
  local cmd=$1
  local pkg=$2
  if command -v $cmd &>/dev/null; then
    echo "✅ $pkg already installed: $($cmd --version 2>/dev/null | head -n 1)"
  else
    echo "📦 Installing $pkg..."
    brew install $pkg
  fi
}

# Check for Rosetta
print_step "Checking for Rosetta 2"
if ! /usr/bin/pgrep oahd >/dev/null 2>&1; then
  softwareupdate --install-rosetta --agree-to-license || true
fi

# Install Homebrew
print_step "Installing Homebrew (if not present)"
if ! command -v brew &>/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  echo "✅ Homebrew installed: $(brew --version | head -n 1)"
  brew update
fi

# Install dependencies with checks
BREW_PACKAGES=(git zsh openjdk@17 nvm python@3.9 ruby cocoapods watchman yarn)
print_step "Installing core packages"
for pkg in "${BREW_PACKAGES[@]}"; do
  check_and_install $pkg $pkg
done

# Verify NVM installation specifically
print_step "Verifying NVM installation"
if [ -s "/opt/homebrew/opt/nvm/nvm.sh" ]; then
  echo "✅ NVM installed via Homebrew at /opt/homebrew/opt/nvm/"
else
  echo "⚠️  NVM not found at expected Homebrew location"
fi

# Echo versions of installed dependencies
print_step "🔍 Version Checks"
echo "🧪 Java: $(java -version 2>&1 | head -n 1)"
echo "🧪 JAVA_HOME: $(/usr/libexec/java_home -v17 2>/dev/null)"
echo "🧪 Python: $(python3 --version)"
echo "🧪 Python Path: $(which python3)"
echo "🧪 Ruby: $(ruby --version)"
echo "🧪 CocoaPods: $(pod --version)"
echo "🧪 Yarn: $(yarn --version)"
echo "🧪 NVM: $(nvm --version 2>/dev/null || echo 'not available in current session')"
echo "🧪 Brew: $(brew --version | head -n 1)"

# Android Studio (manual install)
print_step "Checking Android Studio"
if [ ! -d "/Applications/Android Studio.app" ]; then
  echo "⚠️  Android Studio not found."
  echo "📱 Please download and install Android Studio: https://developer.android.com/studio"
  echo "💡 After installation, open Android Studio and follow the setup wizard."
else
  echo "✅ Android Studio found at /Applications/Android Studio.app"
  
  # Check for Android SDK
  if [ -d "$HOME/Library/Android/sdk" ]; then
    echo "✅ Android SDK found at $HOME/Library/Android/sdk"
    
    # Check for platform-tools (adb)
    if [ -f "$HOME/Library/Android/sdk/platform-tools/adb" ]; then
      echo "✅ Android Platform Tools (adb) found"
    else
      echo "⚠️  Android Platform Tools not found. Install them via Android Studio SDK Manager."
    fi
  else
    echo "⚠️  Android SDK not found at $HOME/Library/Android/sdk"
    echo "💡 Open Android Studio and install SDK via Tools > SDK Manager"
  fi
fi

# Xcode (App Store required)
print_step "Checking for Xcode"
if ! xcode-select -p &>/dev/null; then
  echo "🔧 Please install Xcode from the App Store manually."
else
  echo "✅ Xcode CLI tools already installed"
  xcode-select --install || true
fi

# Shell config
ZSHRC="$HOME/.zshrc"
ZPROFILE="$HOME/.zprofile"

# Remove broken Powerlevel10k prompt line
sed -i '' '/p10k-instant-prompt/d' $ZSHRC

# JAVA_HOME setup
if ! grep -q 'JAVA_HOME' $ZSHRC; then
  echo 'export JAVA_HOME=$(/usr/libexec/java_home -v17 2>/dev/null)' >> $ZSHRC
fi

if ! grep -q 'JAVA_HOME' $ZPROFILE; then
  cat <<EOF >> $ZPROFILE
# Java setup (quiet)
if command -v /usr/libexec/java_home &>/dev/null; then
  export JAVA_HOME=\$(/usr/libexec/java_home -v17 2>/dev/null)
  export PATH="/opt/homebrew/opt/openjdk@17/bin:\$JAVA_HOME/bin:\$PATH"
  export CPPFLAGS="-I/opt/homebrew/opt/openjdk@17/include"
fi
EOF
fi

# NVM setup
print_step "Setting up NVM"
mkdir -p ~/.nvm

# Setup NVM paths for Homebrew installation
if ! grep -q 'NVM_DIR' $ZSHRC; then
  cat <<EOF >> $ZSHRC
# NVM Setup
export NVM_DIR="\$HOME/.nvm"
# Handle PREFIX conflict with Homebrew
if [ -n "\$PREFIX" ]; then
  _TEMP_PREFIX="\$PREFIX"
  unset PREFIX
fi
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
# Restore PREFIX after NVM load
if [ -n "\$_TEMP_PREFIX" ]; then
  export PREFIX="\$_TEMP_PREFIX"
  unset _TEMP_PREFIX
fi
EOF
fi

if ! grep -q 'NVM_DIR' $ZPROFILE; then
  cat <<EOF >> $ZPROFILE
# NVM Setup
export NVM_DIR="\$HOME/.nvm"
# Handle PREFIX conflict with Homebrew
if [ -n "\$PREFIX" ]; then
  _TEMP_PREFIX="\$PREFIX"
  unset PREFIX
fi
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
# Restore PREFIX after NVM load
if [ -n "\$_TEMP_PREFIX" ]; then
  export PREFIX="\$_TEMP_PREFIX"
  unset _TEMP_PREFIX
fi
EOF
fi

# Check existing Node.js installation
print_step "Checking Node.js installation"
export NVM_DIR="$HOME/.nvm"

# Handle PREFIX conflict with NVM (common on Apple Silicon with Homebrew)
if [ -n "$PREFIX" ]; then
  echo "🔧 Temporarily unsetting PREFIX environment variable for NVM compatibility"
  echo "   Original PREFIX: $PREFIX"
  ORIGINAL_PREFIX="$PREFIX"
  unset PREFIX
fi

# Try to load NVM from Homebrew location
if [ -s "/opt/homebrew/opt/nvm/nvm.sh" ]; then
  source "/opt/homebrew/opt/nvm/nvm.sh"
elif [ -s "$NVM_DIR/nvm.sh" ]; then
  source "$NVM_DIR/nvm.sh"
else
  echo "⚠️  NVM not found, will install Node.js directly via Homebrew"
fi

if command -v node &>/dev/null; then
  CURRENT_NODE_VERSION=$(node --version)
  echo "✅ Node.js is already installed: $CURRENT_NODE_VERSION"
  echo ""
  echo "Options:"
  echo "1. Continue with current version ($CURRENT_NODE_VERSION) [default]"
  echo "2. Install latest LTS version"
  echo ""
  
  choice=$(prompt_user "Choose option [1/2]: " 1)
  
  case $choice in
    1)
      echo "✅ Continuing with Node.js $CURRENT_NODE_VERSION"
      ;;
    2)
      echo "📦 Installing latest LTS Node.js version..."
      if command -v nvm &>/dev/null; then
        nvm install --lts
        nvm use --lts
        echo "✅ Updated to Node.js $(node --version)"
      else
        echo "⚠️  NVM not available, installing Node.js via Homebrew..."
        brew install node
        echo "✅ Installed Node.js $(node --version)"
      fi
      ;;
  esac
else
  echo "📦 Node.js not found. Installing latest LTS version..."
  if command -v nvm &>/dev/null; then
    nvm install --lts
    nvm use --lts
    nvm alias default node
    echo "✅ Installed Node.js $(node --version) via NVM"
  else
    echo "⚠️  NVM not available, installing Node.js via Homebrew..."
    brew install node
    echo "✅ Installed Node.js $(node --version) via Homebrew"
  fi
fi

# Restore PREFIX if it was temporarily unset
if [ -n "$ORIGINAL_PREFIX" ]; then
  echo "🔧 Restoring PREFIX environment variable"
  export PREFIX="$ORIGINAL_PREFIX"
fi

# Python PATH
if ! grep -q 'Library/Python/3.9' $ZSHRC; then
  echo 'export PATH="$HOME/Library/Python/3.9/bin:\$PATH"' >> $ZSHRC
fi

# Android SDK setup
print_step "Setting up Android SDK"
if ! grep -q 'ANDROID_HOME' $ZSHRC; then
  cat <<EOF >> $ZSHRC
# Android SDK
export ANDROID_HOME="\$HOME/Library/Android/sdk"
export ANDROID_SDK_ROOT="\$ANDROID_HOME"
export PATH="\$ANDROID_HOME/emulator:\$ANDROID_HOME/tools:\$ANDROID_HOME/tools/bin:\$ANDROID_HOME/platform-tools:\$PATH"
EOF
fi

if ! grep -q 'ANDROID_HOME' $ZPROFILE; then
  cat <<EOF >> $ZPROFILE
# Android SDK setup
export ANDROID_HOME="\$HOME/Library/Android/sdk"
export ANDROID_SDK_ROOT="\$ANDROID_HOME"
export PATH="\$ANDROID_HOME/emulator:\$ANDROID_HOME/tools:\$ANDROID_HOME/tools/bin:\$ANDROID_HOME/platform-tools:\$PATH"
EOF
fi

# Create Node.js symlinks for system-wide access
print_step "Creating Node.js system symlinks"
if command -v node &>/dev/null; then
  NODE_PATH=$(which node)
  NPX_PATH=$(which npx 2>/dev/null || echo "")
  
  echo "📍 Node.js found at: $NODE_PATH"
  
  # Check if Node.js is installed via NVM or needs symlinks
  if [[ "$NODE_PATH" == *".nvm"* ]] || [[ "$NODE_PATH" == *"homebrew"* ]]; then
    echo "📦 Creating system symlinks for Node.js..."
    sudo mkdir -p /usr/local/bin
    sudo ln -sf "$NODE_PATH" /usr/local/bin/node || true
    
    if [ -n "$NPX_PATH" ]; then
      sudo ln -sf "$NPX_PATH" /usr/local/bin/npx || true
      echo "✅ Symlinks created: node -> $NODE_PATH, npx -> $NPX_PATH"
    else
      echo "✅ Node symlink created: node -> $NODE_PATH"
      echo "⚠️  npx not found, you may need to install it separately"
    fi
  else
    echo "✅ Node.js already available system-wide at: $NODE_PATH"
  fi
else
  echo "⚠️  Node.js not found, skipping symlink creation"
fi

# Oh-My-Zsh & Powerlevel10k
print_step "Installing Oh-My-Zsh and Powerlevel10k"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
if [ ! -d "$HOME/.oh-my-zsh/custom/themes/powerlevel10k" ]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
    "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
  sed -i '' 's/^ZSH_THEME=.*$/ZSH_THEME="powerlevel10k\/powerlevel10k"/' $ZSHRC
fi

# Install React Native CLI
print_step "Installing React Native CLI"
if ! yarn global list | grep -q react-native-cli; then
  yarn global add react-native-cli
else
  echo "✅ React Native CLI already installed: react-native-cli: $(react-native --version || echo n/a)"
fi

# Create a starter project
APP_NAME="ReactNativeStarterKit"
if [ ! -d "$HOME/$APP_NAME" ]; then
  print_step "Creating React Native app: $APP_NAME"
  cd $HOME
  npx @react-native-community/cli init $APP_NAME --version 0.80.2 --pm yarn
  cd $APP_NAME

  print_step "Installing CocoaPods"
  cd ios && pod install || echo "⚠️ You may need to run 'sudo arch -arm64 gem install cocoapods' if this fails."
  cd ..
  
  print_step "Configuring Android Gradle for Node.js"
  # Configure Gradle to use the correct Node.js path
  if command -v node &>/dev/null; then
    NODE_PATH=$(which node)
    NPX_PATH=$(which npx)
    echo "📦 Using Node.js at: $NODE_PATH"
    echo "📦 Using NPX at: $NPX_PATH"
  else
    echo "⚠️  Node.js not found, using default paths"
    NODE_PATH="node"
    NPX_PATH="npx"
  fi
  
  # Add Node.js configuration to gradle.properties
  cat <<EOF >> android/gradle.properties

# Node.js path for React Native CLI
react.nodeExecutableAndArgs=$NODE_PATH
react.cliPath=$NPX_PATH
EOF
  
  # Update app/build.gradle to use the correct Node.js path
  sed -i '' "s|// nodeExecutableAndArgs = \[\"node\"\]|nodeExecutableAndArgs = [\"$NODE_PATH\"]|" android/app/build.gradle
  
  print_step "Testing Android build configuration"
  cd android && ./gradlew clean || echo "⚠️ Gradle clean failed, but continuing..."
  cd ..
  
  print_step "Verifying package.json scripts"
  if grep -q "\"android\":" package.json; then
    echo "✅ Android script found in package.json"
  else
    echo "⚠️  Android script not found in package.json"
  fi
  
  if grep -q "\"ios\":" package.json; then
    echo "✅ iOS script found in package.json"
  else
    echo "⚠️  iOS script not found in package.json"
  fi
fi

# Check for running Android emulators
print_step "Checking Android emulator status"
if command -v adb &>/dev/null; then
  DEVICES=$(adb devices | grep -v "List of devices" | grep -c "device$" || echo "0")
  if [ "$DEVICES" -gt 0 ]; then
    echo "✅ Found $DEVICES running Android device(s)/emulator(s)"
    adb devices
  else
    echo "⚠️  No Android emulators running."
    echo "💡 Start an emulator from Android Studio or use: emulator -avd <AVD_NAME>"
  fi
else
  echo "⚠️  adb not found in PATH. Android SDK may not be properly installed."
fi

# Final reload
print_step "Reloading shell"
# Note: Shell configs will be available in new terminal sessions
echo "🔄 Shell configuration updated. Please restart your terminal or run:"
echo "  source ~/.zprofile && source ~/.zshrc"

# Summary
print_step "✅ React Native dev setup is complete!"
echo ""
echo "📱 To run your React Native app:"
echo "  cd ~/$APP_NAME"
echo "  yarn run ios                 # iOS (requires Xcode)"
echo "  yarn run android             # Android (requires Android Studio + emulator)"
echo ""
echo "🔧 Next steps:"
echo "1. Install Android Studio: https://developer.android.com/studio"
echo "2. Open Android Studio and install Android SDK components:"
echo "   - Open Settings > Appearance & Behavior > System Settings > Android SDK"
echo "   - Install Android 13 (API level 33) or latest"
echo "   - Go to SDK Tools tab and install Android SDK Build-Tools, Platform-Tools, and Emulator"
echo "3. Create an Android Virtual Device (AVD) in Android Studio"
echo "4. Start the emulator from Android Studio or command line"
echo "5. Run: cd ~/$APP_NAME && yarn run android"
echo ""
echo "📱 For iOS development:"
echo "1. Install Xcode from the App Store"
echo "2. Open Xcode and install additional components when prompted"
echo "3. Run: cd ~/$APP_NAME && yarn run ios"
echo ""
echo "🚀 Pro tip: After setup, restart your terminal to ensure all environment variables are loaded!"
