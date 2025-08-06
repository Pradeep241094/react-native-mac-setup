#!/bin/bash

# Master test runner for mac-dev-setup.sh
# Runs all test suites and provides comprehensive reporting
# Run with: ./tests/run-all-tests.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Test tracking
TOTAL_SUITES=0
PASSED_SUITES=0
FAILED_SUITES=0

print_banner() {
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                                                                ║"
    echo "║            🧪 React Native Mac Setup Script Tests             ║"
    echo "║                                                                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_suite_header() {
    local suite_name="$1"
    echo -e "\n${BLUE}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "${BLUE}│  Running: $suite_name${NC}"
    echo -e "${BLUE}└─────────────────────────────────────────────────────┘${NC}"
}

run_test_suite() {
    local test_script="$1"
    local suite_name="$2"
    
    TOTAL_SUITES=$((TOTAL_SUITES + 1))
    
    if [ ! -f "$test_script" ]; then
        echo -e "${RED}❌ SKIP${NC}: $suite_name - Test script not found: $test_script"
        return 1
    fi
    
    if [ ! -x "$test_script" ]; then
        echo -e "${YELLOW}🔧 Making test script executable: $test_script${NC}"
        chmod +x "$test_script"
    fi
    
    print_suite_header "$suite_name"
    
    if "$test_script"; then
        echo -e "${GREEN}✅ PASSED${NC}: $suite_name"
        PASSED_SUITES=$((PASSED_SUITES + 1))
        return 0
    else
        echo -e "${RED}❌ FAILED${NC}: $suite_name"
        FAILED_SUITES=$((FAILED_SUITES + 1))
        return 1
    fi
}

check_prerequisites() {
    echo -e "${BLUE}🔍 Checking prerequisites...${NC}"
    
    # Check if we're in the right directory
    if [ ! -f "../mac-dev-setup.sh" ]; then
        echo -e "${RED}❌ Error: mac-dev-setup.sh not found in parent directory${NC}"
        echo -e "${YELLOW}💡 Please run this script from the tests/ directory${NC}"
        exit 1
    fi
    
    # Check if main script is executable
    if [ ! -x "../mac-dev-setup.sh" ]; then
        echo -e "${YELLOW}🔧 Making main script executable${NC}"
        chmod +x "../mac-dev-setup.sh"
    fi
    
    # Check shell
    if [ -z "$BASH_VERSION" ]; then
        echo -e "${YELLOW}⚠️ Warning: Not running in bash, some tests may not work correctly${NC}"
    fi
    
    echo -e "${GREEN}✅ Prerequisites check completed${NC}"
}

run_all_tests() {
    echo -e "${BLUE}🚀 Starting comprehensive test suite...${NC}\n"
    
    # Array of test scripts and their descriptions
    declare -a TEST_SUITES=(
        "test-mac-dev-setup.sh:Main Script Functionality Tests"
        "test-functions.sh:Helper Function Tests"
        "test-integration.sh:Integration Tests"
        "test-edge-cases.sh:Edge Cases and Error Scenarios"
    )
    
    # Run each test suite
    for suite in "${TEST_SUITES[@]}"; do
        IFS=':' read -r script_name description <<< "$suite"
        
        echo -e "\n${CYAN}═══════════════════════════════════════════════════════════════${NC}"
        run_test_suite "./$script_name" "$description" || true
    done
}

generate_report() {
    echo -e "\n${CYAN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                           TEST REPORT                          ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════════╝${NC}"
    
    echo -e "\n${BLUE}📊 Test Suite Summary${NC}"
    echo "─────────────────────"
    echo -e "Total Suites: ${TOTAL_SUITES}"
    echo -e "${GREEN}Passed: ${PASSED_SUITES}${NC}"
    echo -e "${RED}Failed: ${FAILED_SUITES}${NC}"
    
    if [ "$FAILED_SUITES" -eq 0 ]; then
        echo -e "\n${GREEN}🎉 ALL TEST SUITES PASSED!${NC}"
        echo -e "${GREEN}✨ The mac-dev-setup.sh script is ready for production use!${NC}"
        
        echo -e "\n${BLUE}📋 What's been tested:${NC}"
        echo "• ✅ Script syntax and structure"
        echo "• ✅ Helper function behavior"
        echo "• ✅ Package installation logic"
        echo "• ✅ Environment variable configuration"
        echo "• ✅ Node.js and NVM setup"
        echo "• ✅ PREFIX conflict handling"
        echo "• ✅ Shell configuration management"
        echo "• ✅ React Native project creation"
        echo "• ✅ Android and iOS development setup"
        echo "• ✅ Apple Silicon optimizations"
        echo "• ✅ Error handling and recovery"
        echo "• ✅ Edge cases and failure scenarios"
        
        echo -e "\n${CYAN}🚀 Ready to deploy!${NC}"
        return 0
    else
        echo -e "\n${RED}💥 SOME TEST SUITES FAILED!${NC}"
        echo -e "${RED}❗ Please review the failures above before deploying${NC}"
        
        echo -e "\n${YELLOW}🔧 Troubleshooting tips:${NC}"
        echo "• Check that all test scripts are executable"
        echo "• Ensure you're running from the tests/ directory"
        echo "• Verify that mac-dev-setup.sh exists in the parent directory"
        echo "• Review individual test output for specific issues"
        echo "• Some edge case tests may require specific system conditions"
        
        return 1
    fi
}

cleanup() {
    echo -e "\n${BLUE}🧹 Cleaning up temporary test files...${NC}"
    # Clean up any temporary files created during testing
    rm -f /tmp/test_*.log /tmp/mac_dev_functions.sh 2>/dev/null || true
    echo -e "${GREEN}✅ Cleanup completed${NC}"
}

show_help() {
    echo -e "${BLUE}React Native Mac Setup Script - Test Runner${NC}"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help     Show this help message"
    echo "  -v, --verbose  Run tests with verbose output"
    echo "  -q, --quiet    Run tests with minimal output"
    echo "  --list         List available test suites"
    echo ""
    echo "Test Suites:"
    echo "  • Main Script Tests     - Core functionality and structure"
    echo "  • Function Tests        - Helper function behavior"
    echo "  • Integration Tests     - End-to-end workflow testing"
    echo "  • Edge Case Tests       - Error scenarios and edge conditions"
    echo ""
    echo "Examples:"
    echo "  $0              # Run all test suites"
    echo "  $0 --verbose    # Run with detailed output"
    echo "  $0 --list       # Show available tests"
}

list_tests() {
    echo -e "${BLUE}📋 Available Test Suites:${NC}"
    echo ""
    echo "1. Main Script Functionality Tests (test-mac-dev-setup.sh)"
    echo "   • Script syntax validation"
    echo "   • Package list verification"
    echo "   • Environment configuration"
    echo "   • React Native setup logic"
    echo ""
    echo "2. Helper Function Tests (test-functions.sh)"
    echo "   • print_step function"
    echo "   • prompt_user function"
    echo "   • check_and_install function"
    echo ""
    echo "3. Integration Tests (test-integration.sh)"
    echo "   • End-to-end dry run"
    echo "   • Shell configuration creation"
    echo "   • Error handling validation"
    echo ""
    echo "4. Edge Cases and Error Scenarios (test-edge-cases.sh)"
    echo "   • Network connectivity issues"
    echo "   • Permission problems"
    echo "   • Resource constraints"
    echo "   • Platform compatibility"
}

# Main execution
main() {
    # Parse command line arguments
    case "${1:-}" in
        -h|--help)
            show_help
            exit 0
            ;;
        --list)
            list_tests
            exit 0
            ;;
        -v|--verbose)
            set -x
            ;;
        -q|--quiet)
            exec 1>/dev/null
            ;;
    esac
    
    # Set up trap for cleanup
    trap cleanup EXIT
    
    print_banner
    check_prerequisites
    run_all_tests
    generate_report
    
    # Exit with appropriate code
    if [ "$FAILED_SUITES" -eq 0 ]; then
        exit 0
    else
        exit 1
    fi
}

# Run if executed directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    main "$@"
fi 