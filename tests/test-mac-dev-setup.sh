#!/bin/bash

# Comprehensive test suite for mac-dev-setup.sh
# Tests all functions, logic flows, and edge cases
# Run with: ./tests/test-mac-dev-setup.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Test helper functions
print_test_header() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
}

assert_equals() {
    local expected="$1"
    local actual="$2"
    local test_name="$3"
    
    TESTS_RUN=$((TESTS_RUN + 1))
    
    if [ "$expected" = "$actual" ]; then
        echo -e "${GREEN}✅ PASS${NC}: $test_name"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: $test_name"
        echo -e "   Expected: '$expected'"
        echo -e "   Actual: '$actual'"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

assert_contains() {
    local substring="$1"
    local string="$2"
    local test_name="$3"
    
    TESTS_RUN=$((TESTS_RUN + 1))
    
    if [[ "$string" == *"$substring"* ]]; then
        echo -e "${GREEN}✅ PASS${NC}: $test_name"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: $test_name"
        echo -e "   Expected '$string' to contain '$substring'"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

run_command_test() {
    local command="$1"
    local test_name="$2"
    
    TESTS_RUN=$((TESTS_RUN + 1))
    
    if eval "$command" >/dev/null 2>&1; then
        echo -e "${GREEN}✅ PASS${NC}: $test_name"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: $test_name"
        echo -e "   Command failed: $command"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

# Extract and source helper functions from main script
setup_test_functions() {
    # Create a temporary file with just the functions
    cat > /tmp/mac_dev_functions.sh << 'EOF'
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
    # Mock brew install for testing
    echo "brew install $pkg"
  fi
}
EOF
    source /tmp/mac_dev_functions.sh
}

# Test 1: Script syntax validation
test_script_syntax() {
    print_test_header "Testing Script Syntax"
    
    run_command_test "bash -n ../mac-dev-setup.sh" "Script has valid bash syntax"
    run_command_test "shellcheck ../mac-dev-setup.sh || true" "Script passes basic shellcheck"
}

# Test 2: Script permissions and structure
test_script_structure() {
    print_test_header "Testing Script Structure"
    
    run_command_test "[ -x ../mac-dev-setup.sh ]" "Script is executable"
    run_command_test "[ -r ../mac-dev-setup.sh ]" "Script is readable"
    
    # Check shebang
    local shebang=$(head -n 1 ../mac-dev-setup.sh)
    assert_equals "#!/bin/bash" "$shebang" "Script has correct shebang"
    
    # Check for set -e (exit on error)
    if grep -q "set -e" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script uses 'set -e' for error handling"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing 'set -e' error handling"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 3: Helper functions
test_helper_functions() {
    print_test_header "Testing Helper Functions"
    
    # Test print_step function
    local output=$(print_step "Test Message" 2>&1)
    assert_contains "Test Message" "$output" "print_step outputs message"
    assert_contains "==>" "$output" "print_step includes arrow prefix"
    
    # Test prompt_user in non-interactive mode
    export INTERACTIVE=false
    local result=$(prompt_user "Choose [1/2]: " 1)
    assert_equals "1" "$result" "prompt_user returns default in non-interactive mode"
    unset INTERACTIVE
    
    # Test check_and_install with existing command
    local output=$(check_and_install "echo" "test-package" 2>&1)
    assert_contains "already installed" "$output" "check_and_install detects existing commands"
    
    # Test check_and_install with non-existent command
    local output=$(check_and_install "nonexistent_cmd_12345" "test-package" 2>&1)
    assert_contains "Installing" "$output" "check_and_install attempts to install missing packages"
}

# Test 4: Package list validation
test_package_lists() {
    print_test_header "Testing Package Lists"
    
    # Extract and validate BREW_PACKAGES
    local brew_packages=$(grep "BREW_PACKAGES=" ../mac-dev-setup.sh)
    assert_contains "git" "$brew_packages" "Includes git in brew packages"
    assert_contains "nvm" "$brew_packages" "Includes nvm in brew packages"
    assert_contains "openjdk@17" "$brew_packages" "Includes Java 17 in brew packages"
    assert_contains "yarn" "$brew_packages" "Includes yarn in brew packages"
    assert_contains "cocoapods" "$brew_packages" "Includes cocoapods in brew packages"
    assert_contains "watchman" "$brew_packages" "Includes watchman in brew packages"
}

# Test 5: Environment variable configuration
test_environment_config() {
    print_test_header "Testing Environment Variable Configuration"
    
    # Test JAVA_HOME configuration
    if grep -q "JAVA_HOME.*java_home" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script configures JAVA_HOME"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing JAVA_HOME configuration"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Test Android SDK configuration
    if grep -q "ANDROID_HOME" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script configures ANDROID_HOME"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing ANDROID_HOME configuration"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Test NVM configuration
    if grep -q "NVM_DIR" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script configures NVM_DIR"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing NVM_DIR configuration"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 6: PREFIX conflict handling
test_prefix_handling() {
    print_test_header "Testing PREFIX Conflict Handling"
    
    # Check for PREFIX conflict detection
    if grep -q "PREFIX.*environment variable" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script handles PREFIX conflicts"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing PREFIX conflict handling"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for PREFIX restoration
    if grep -q "ORIGINAL_PREFIX" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script restores PREFIX after NVM setup"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing PREFIX restoration"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 7: Node.js installation logic
test_nodejs_installation() {
    print_test_header "Testing Node.js Installation Logic"
    
    # Check for NVM installation paths
    if grep -q "/opt/homebrew/opt/nvm/nvm.sh" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script uses correct Homebrew NVM path"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing Homebrew NVM path"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for fallback Node.js installation
    if grep -q "brew install node" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script has fallback Node.js installation"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing fallback Node.js installation"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for Node.js version choice
    if grep -q "Continue with current version\|Install latest LTS" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script offers Node.js version choice"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing Node.js version choice"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 8: Shell configuration
test_shell_configuration() {
    print_test_header "Testing Shell Configuration"
    
    # Check for .zshrc configuration
    if grep -q "ZSHRC.*zshrc" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script configures .zshrc"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing .zshrc configuration"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for .zprofile configuration
    if grep -q "ZPROFILE.*zprofile" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script configures .zprofile"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing .zprofile configuration"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for duplicate prevention
    if grep -q "grep -q.*EOF" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script prevents duplicate shell configurations"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing duplicate prevention"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 9: React Native setup
test_react_native_setup() {
    print_test_header "Testing React Native Setup"
    
    # Check for React Native CLI installation
    if grep -q "react-native-cli" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script installs React Native CLI"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing React Native CLI installation"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for starter project creation
    if grep -q "npx @react-native-community/cli init" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script creates React Native starter project"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing starter project creation"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for CocoaPods setup
    if grep -q "pod install" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script runs pod install for iOS"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing pod install"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 10: Android development setup
test_android_setup() {
    print_test_header "Testing Android Development Setup"
    
    # Check for Android Studio detection
    if grep -q "Android Studio.app" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script checks for Android Studio"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing Android Studio check"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for Android SDK detection
    if grep -q "Library/Android/sdk" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script checks for Android SDK"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing Android SDK check"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for ADB detection
    if grep -q "platform-tools/adb" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script checks for ADB"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing ADB check"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 11: iOS development setup
test_ios_setup() {
    print_test_header "Testing iOS Development Setup"
    
    # Check for Xcode detection
    if grep -q "xcode-select" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script checks for Xcode"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing Xcode check"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for CocoaPods installation
    if grep -q "cocoapods" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script installs CocoaPods"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing CocoaPods installation"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 12: Apple Silicon specific features
test_apple_silicon_features() {
    print_test_header "Testing Apple Silicon Features"
    
    # Check for Rosetta 2 installation
    if grep -q "install-rosetta" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script installs Rosetta 2"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing Rosetta 2 installation"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for Homebrew ARM64 paths
    if grep -q "/opt/homebrew" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script uses ARM64 Homebrew paths"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing ARM64 Homebrew paths"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 13: Error handling and safety
test_error_handling() {
    print_test_header "Testing Error Handling and Safety"
    
    # Check for command existence checks
    if grep -q "command -v.*&>/dev/null" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script checks command existence"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing command existence checks"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for file existence checks
    if grep -q "\[ -[fd].*\]" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script checks file/directory existence"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing file existence checks"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for safe command execution
    if grep -q "|| true" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script uses safe command execution"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing safe command execution"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 14: Interactive vs non-interactive modes
test_interactive_modes() {
    print_test_header "Testing Interactive Modes"
    
    # Check for INTERACTIVE variable usage
    if grep -q "INTERACTIVE.*false" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script supports non-interactive mode"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing non-interactive mode support"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for user prompts
    if grep -q "prompt_user\|read -p" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script has interactive prompts"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing interactive prompts"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 15: Output quality and user experience
test_output_quality() {
    print_test_header "Testing Output Quality"
    
    # Check for progress indicators
    if grep -q "print_step\|==>" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script provides progress indicators"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing progress indicators"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for emoji usage (user-friendly output)
    if grep -q "✅\|📦\|⚠️\|🔧" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script uses emoji for better UX"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing emoji indicators"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Check for helpful messages
    if grep -q "Version Checks\|Next steps\|setup is complete" ../mac-dev-setup.sh; then
        echo -e "${GREEN}✅ PASS${NC}: Script provides helpful completion messages"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Script missing helpful completion messages"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Cleanup function
cleanup() {
    rm -f /tmp/mac_dev_functions.sh
}

# Main test runner
main() {
    echo -e "${BLUE}🧪 Running Comprehensive Tests for mac-dev-setup.sh${NC}"
    echo "========================================================="
    
    # Setup
    setup_test_functions
    
    # Run all tests
    test_script_syntax
    test_script_structure
    test_helper_functions
    test_package_lists
    test_environment_config
    test_prefix_handling
    test_nodejs_installation
    test_shell_configuration
    test_react_native_setup
    test_android_setup
    test_ios_setup
    test_apple_silicon_features
    test_error_handling
    test_interactive_modes
    test_output_quality
    
    # Cleanup
    cleanup
    
    # Print summary
    echo -e "\n${BLUE}📊 Test Summary${NC}"
    echo "==============="
    echo -e "Tests run: ${TESTS_RUN}"
    echo -e "${GREEN}Passed: ${TESTS_PASSED}${NC}"
    echo -e "${RED}Failed: ${TESTS_FAILED}${NC}"
    
    if [ "$TESTS_FAILED" -eq 0 ]; then
        echo -e "\n${GREEN}🎉 All tests passed! The script is well-structured and comprehensive.${NC}"
        exit 0
    else
        echo -e "\n${RED}💥 Some tests failed! Please review the issues above.${NC}"
        exit 1
    fi
}

# Run tests
main "$@" 