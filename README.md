# 🚀 Mac Dev + React Native Setup Script

## What is this script?

This is an automated development environment setup script specifically designed for **Apple Silicon Macs (M1/M2/M3/M4)** that configures everything you need to start developing React Native applications. Instead of spending hours manually installing and configuring various tools, this script does it all for you in one go.

## 🎯 What does this script do?

This comprehensive setup script automatically:

### Core Development Tools
- ✅ **Installs Homebrew** - The package manager for macOS
- ✅ **Sets up Rosetta 2** - For compatibility with Intel-based tools
- ✅ **Installs essential packages**: Git, Zsh, Java (OpenJDK 17), Python 3.9, Ruby, and more
- ✅ **Configures Node.js** - With NVM for version management (gives you choice of current vs latest LTS)
- ✅ **Installs Yarn** - Alternative package manager for faster builds

### React Native Specific Setup
- ✅ **Installs React Native CLI** - Command-line tools for RN development
- ✅ **Configures Android SDK paths** - Sets up environment variables for Android development
- ✅ **Installs CocoaPods** - iOS dependency manager
- ✅ **Installs Watchman** - File watching service for faster builds
- ✅ **Creates a starter React Native project** - Ready-to-run sample app

### Development Environment Enhancement
- ✅ **Installs Oh-My-Zsh + Powerlevel10k** - Enhanced terminal experience
- ✅ **Configures shell environment** - Sets up `.zshrc` and `.zprofile` with all necessary paths
- ✅ **Creates Node.js system symlinks** - Ensures Node.js works across different contexts
- ✅ **Validates installations** - Checks versions and provides troubleshooting info

### Smart Configuration
- ✅ **Gradle optimization** - Configures Android builds to use correct Node.js paths
- ✅ **Environment variables** - Sets up `JAVA_HOME`, `ANDROID_HOME`, `ANDROID_SDK_ROOT`
- ✅ **Path configuration** - Adds all necessary tools to your system PATH

## 🏆 Key Advantages

### ⏰ **Massive Time Savings**
- **Manual setup**: 4-6 hours of research, downloading, and configuration
- **With this script**: 15-30 minutes of automated setup
- **ROI**: Saves 80-90% of setup time

### 🎯 **Zero Configuration Headaches**
- No need to research compatibility issues between tools
- No manual path configuration
- No environment variable setup
- No dependency resolution problems

### 🔧 **Apple Silicon Optimized**
- Specifically designed for M1/M2/M3/M4 Macs
- Handles Rosetta 2 installation automatically
- Uses ARM64-optimized Homebrew paths
- Resolves common Apple Silicon compatibility issues

### 🚀 **Production-Ready Setup**
- Industry-standard tool versions
- Proper Java (OpenJDK 17) for Android development
- Latest LTS Node.js for stability
- Optimized Gradle configuration

### 🛡️ **Error Prevention**
- Checks for existing installations before proceeding
- Validates each step
- Provides clear error messages and next steps
- Handles edge cases and common failure points

### 🔄 **Flexible Usage**
- **Interactive mode**: Prompts for user choices
- **Non-interactive mode**: Uses sensible defaults for CI/automation
- **Idempotent**: Safe to run multiple times

## 📋 Step-by-Step Documentation

### Prerequisites
- **macOS** (preferably on Apple Silicon M1/M2/M3/M4)
- **Terminal access**
- **Internet connection**
- **Admin privileges** (for some installations)

### Step 1: Download the Script
```bash
# Clone the repository
git clone <repository-url>
cd RNSetupScript

# Or download the script directly
curl -O <direct-script-url>/mac-dev-setup.sh
```

### Step 2: Make the Script Executable
```bash
chmod +x mac-dev-setup.sh
```

### Step 3: Run the Script

#### Option A: Interactive Mode (Recommended for first-time users)
```bash
./mac-dev-setup.sh
```
- The script will prompt you for choices (e.g., Node.js version)
- You can press Enter to use default options
- Perfect for understanding what's being installed

#### Option B: Non-Interactive Mode (For automation)
```bash
INTERACTIVE=false ./mac-dev-setup.sh
```
- Uses default options for everything
- Perfect for CI/CD or when you want zero interaction
- Faster execution

### Step 4: Manual Steps (Post-Script)

The script will guide you through these remaining manual steps:

1. **Install Android Studio**
   - Download from: https://developer.android.com/studio
   - Follow the setup wizard
   - Install Android SDK components

2. **Install Xcode** (for iOS development)
   - Download from the App Store
   - Install additional components when prompted

3. **Create Android Virtual Device (AVD)**
   - Open Android Studio
   - Use AVD Manager to create an emulator

### Step 5: Test Your Setup
```bash
# Navigate to the created project
cd ~/ReactNativeStarterKit

# Test Android (requires Android Studio + emulator running)
yarn run android

# Test iOS (requires Xcode)
yarn run ios
```

## 🎯 How This Saves Developer Effort

### Before This Script:
1. **Research phase** (1-2 hours): Finding the right tools and versions
2. **Download phase** (30-60 minutes): Individual tool downloads
3. **Installation phase** (2-3 hours): Installing each tool separately
4. **Configuration phase** (2-4 hours): Setting up paths, environment variables
5. **Troubleshooting phase** (1-3 hours): Fixing compatibility issues
6. **Project creation** (30 minutes): Setting up first RN project
7. **Testing and validation** (1 hour): Ensuring everything works

**Total time: 7-13 hours** 😰

### With This Script:
1. **Script execution** (15-30 minutes): Automated installation and configuration
2. **Manual steps** (30-45 minutes): Android Studio and Xcode installation
3. **Testing** (15 minutes): Verify everything works

**Total time: 1-1.5 hours** 🎉

### Developer Benefits:

#### 🚀 **Instant Productivity**
- Get coding immediately instead of spending days on setup
- Focus on learning React Native, not fighting with configuration
- Consistent development environment across team members

#### 🎯 **Reduced Frustration**
- No more "it works on my machine" problems
- Eliminates common beginner setup mistakes
- Standardized environment reduces debugging time

#### 💰 **Cost Effective**
- For teams: Onboard new developers in minutes, not days
- For freelancers: Start new projects immediately
- For students: Focus on learning, not setup

#### 🔄 **Maintainable**
- Easy to update development environment
- Can be version controlled with your projects
- Reproducible across different machines

## 🛠️ What Gets Installed

| Tool | Purpose | Version |
|------|---------|---------|
| **Homebrew** | Package manager | Latest |
| **Git** | Version control | Latest |
| **Java (OpenJDK 17)** | Android development | 17.x |
| **Node.js** | JavaScript runtime | LTS or current |
| **NVM** | Node version manager | Latest |
| **Yarn** | Package manager | Latest |
| **Python 3.9** | Scripting/tools | 3.9.x |
| **Ruby** | iOS dependency management | System default |
| **CocoaPods** | iOS package manager | Latest |
| **Watchman** | File watcher | Latest |
| **React Native CLI** | RN development tools | Latest |
| **Oh-My-Zsh** | Enhanced shell | Latest |
| **Powerlevel10k** | Terminal theme | Latest |

## 🚨 Important Notes

### System Requirements
- **macOS 10.15+** (preferably macOS 12+ for best Apple Silicon support)
- **Apple Silicon Mac** (M1/M2/M3/M4) - optimized for these chips
- **8GB+ RAM** recommended for Android emulator
- **50GB+ free disk space** for all tools and SDKs

### What This Script Doesn't Do
- Install Android Studio (requires manual download)
- Install Xcode (requires App Store)
- Create Android Virtual Devices (done in Android Studio)
- Configure specific IDE settings

### Troubleshooting
If you encounter issues:
1. **Check the output** - The script provides detailed error messages
2. **Restart terminal** - Some changes require a new terminal session
3. **Run again** - The script is safe to re-run
4. **Check versions** - Use the version check commands provided

## 🎉 Success Indicators

After running the script successfully, you should see:
- ✅ All tools installed with version numbers displayed
- ✅ A new React Native project created at `~/ReactNativeStarterKit`
- ✅ Terminal configured with Oh-My-Zsh and Powerlevel10k
- ✅ All environment variables properly set

## 🚀 Next Steps After Setup

1. **Learn React Native** - You're ready to start coding!
2. **Customize your project** - Modify the starter project
3. **Set up version control** - Initialize git in your project
4. **Configure IDE** - Set up VS Code or your preferred editor
5. **Start building** - Create your first app!

---

**Happy coding! 🎉**

This script eliminates the painful setup process and gets you coding React Native apps in record time. No more excuses - start building amazing mobile apps today! 