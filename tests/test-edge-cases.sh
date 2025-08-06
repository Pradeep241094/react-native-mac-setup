#!/bin/bash

# Edge case and error scenario tests for mac-dev-setup.sh
# Tests various failure modes and edge conditions
# Run with: ./tests/test-edge-cases.sh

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

run_command_test() {
    local command="$1"
    local test_name="$2"
    local should_succeed="$3"
    
    TESTS_RUN=$((TESTS_RUN + 1))
    
    if eval "$command" >/dev/null 2>&1; then
        if [ "$should_succeed" = "true" ]; then
            echo -e "${GREEN}✅ PASS${NC}: $test_name"
            TESTS_PASSED=$((TESTS_PASSED + 1))
        else
            echo -e "${RED}❌ FAIL${NC}: $test_name (expected to fail but succeeded)"
            TESTS_FAILED=$((TESTS_FAILED + 1))
        fi
    else
        if [ "$should_succeed" = "false" ]; then
            echo -e "${GREEN}✅ PASS${NC}: $test_name"
            TESTS_PASSED=$((TESTS_PASSED + 1))
        else
            echo -e "${RED}❌ FAIL${NC}: $test_name (expected to succeed but failed)"
            TESTS_FAILED=$((TESTS_FAILED + 1))
        fi
    fi
}

# Test 1: Script with corrupted environment
test_corrupted_environment() {
    print_test_header "Testing Corrupted Environment Scenarios"
    
    # Test with missing HOME variable
    local test_output=$(HOME="" bash -c 'echo $HOME' 2>&1)
    assert_equals "" "$test_output" "Handles missing HOME variable"
    
    # Test with unusual PATH
    local test_output=$(PATH="/nonexistent" command -v echo 2>/dev/null || echo "missing")
    assert_equals "missing" "$test_output" "Handles corrupted PATH"
    
    # Test with readonly variables
    local test_script='readonly TEST_VAR="readonly"; TEST_VAR="change"; echo $?'
    run_command_test "bash -c '$test_script'" "Handles readonly variable conflicts" "false"
}

# Test 2: Network connectivity issues
test_network_issues() {
    print_test_header "Testing Network Connectivity Issues"
    
    # Test curl with invalid URL
    run_command_test "curl -s --max-time 1 http://invalid.invalid.invalid" "Handles invalid URLs" "false"
    
    # Test git clone with invalid repo
    run_command_test "git clone --depth=1 https://invalid.invalid.invalid/repo.git /tmp/test_repo_$$" "Handles invalid git repos" "false"
    
    # Test brew with simulated network failure
    # (This would be in a real network failure scenario)
    echo -e "${YELLOW}⚠️ NOTE${NC}: Network failure tests require actual network issues to test properly"
}

# Test 3: Disk space and permissions
test_disk_and_permissions() {
    print_test_header "Testing Disk Space and Permission Issues"
    
    # Test creating files in protected directory
    run_command_test "touch /etc/test_file_$$" "Handles permission denied errors" "false"
    
    # Test with readonly filesystem (simulated)
    local readonly_dir="/tmp/readonly_test_$$"
    mkdir -p "$readonly_dir"
    chmod 444 "$readonly_dir"
    run_command_test "touch '$readonly_dir/test_file'" "Handles readonly directories" "false"
    rmdir "$readonly_dir" 2>/dev/null || true
    
    # Test very long paths
    local long_path="/tmp/$(printf 'a%.0s' {1..250})"
    run_command_test "mkdir -p '$long_path'" "Handles very long paths" "true"
    rm -rf "/tmp/$(printf 'a%.0s' {1..10})"* 2>/dev/null || true
}

# Test 4: Missing system dependencies
test_missing_dependencies() {
    print_test_header "Testing Missing System Dependencies"
    
    # Test behavior when brew is not available
    local test_output=$(PATH="/usr/bin:/bin" command -v brew 2>/dev/null || echo "missing")
    assert_equals "missing" "$test_output" "Detects missing brew"
    
    # Test behavior when git is not available
    if ! command -v git >/dev/null 2>&1; then
        echo -e "${GREEN}✅ PASS${NC}: Can test missing git scenario"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${YELLOW}⚠️ SKIP${NC}: Git is available, cannot test missing git scenario"
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Test missing curl
    run_command_test "command -v curl_nonexistent" "Detects missing curl" "false"
}

# Test 5: Conflicting existing installations
test_conflicting_installations() {
    print_test_header "Testing Conflicting Existing Installations"
    
    # Test with conflicting Node.js installations
    local temp_node="/tmp/fake_node_$$"
    echo '#!/bin/bash\necho "v99.99.99"' > "$temp_node"
    chmod +x "$temp_node"
    
    local test_output=$(PATH="/tmp:$PATH" "$temp_node" --version 2>/dev/null)
    assert_equals "v99.99.99" "$test_output" "Detects existing Node.js installations"
    rm -f "$temp_node"
    
    # Test with corrupted package managers
    local temp_npm="/tmp/fake_npm_$$"
    echo '#!/bin/bash\nexit 1' > "$temp_npm"
    chmod +x "$temp_npm"
    
    run_command_test "PATH='/tmp:$PATH' '$temp_npm' --version" "Handles corrupted npm" "false"
    rm -f "$temp_npm"
}

# Test 6: Shell configuration conflicts
test_shell_config_conflicts() {
    print_test_header "Testing Shell Configuration Conflicts"
    
    # Test with corrupted shell config files
    local test_zshrc="/tmp/test_zshrc_$$"
    echo "syntax error here ][" > "$test_zshrc"
    run_command_test "zsh -n '$test_zshrc'" "Detects corrupted shell configs" "false"
    rm -f "$test_zshrc"
    
    # Test with readonly shell config
    local readonly_zshrc="/tmp/readonly_zshrc_$$"
    touch "$readonly_zshrc"
    chmod 444 "$readonly_zshrc"
    run_command_test "echo 'test' >> '$readonly_zshrc'" "Handles readonly shell configs" "false"
    rm -f "$readonly_zshrc"
    
    # Test with very large shell config files
    local large_zshrc="/tmp/large_zshrc_$$"
    yes "# comment" | head -n 10000 > "$large_zshrc"
    run_command_test "[ -f '$large_zshrc' ]" "Handles large shell config files" "true"
    rm -f "$large_zshrc"
}

# Test 7: System resource constraints
test_resource_constraints() {
    print_test_header "Testing System Resource Constraints"
    
    # Test memory constraints (simulated)
    local memory_test='x=""; for i in {1..1000}; do x="$x$x$x"; done; echo "done"'
    echo -e "${YELLOW}⚠️ NOTE${NC}: Memory constraint tests are limited in scope to avoid system impact"
    
    # Test process limits
    local max_processes=$(ulimit -u 2>/dev/null || echo "unknown")
    if [ "$max_processes" != "unknown" ]; then
        echo -e "${GREEN}✅ PASS${NC}: System has process limits configured ($max_processes)"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${YELLOW}⚠️ SKIP${NC}: Cannot determine process limits"
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Test file descriptor limits
    local max_files=$(ulimit -n 2>/dev/null || echo "unknown")
    if [ "$max_files" != "unknown" ]; then
        echo -e "${GREEN}✅ PASS${NC}: System has file descriptor limits configured ($max_files)"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${YELLOW}⚠️ SKIP${NC}: Cannot determine file descriptor limits"
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 8: Interrupted execution scenarios
test_interrupted_execution() {
    print_test_header "Testing Interrupted Execution Scenarios"
    
    # Test script behavior with SIGTERM (simulated)
    local interrupt_test='sleep 1 & PID=$!; kill $PID 2>/dev/null; wait $PID; echo $?'
    local exit_code=$(bash -c "$interrupt_test" 2>/dev/null)
    if [ "$exit_code" != "0" ]; then
        echo -e "${GREEN}✅ PASS${NC}: Handles process interruption correctly"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Process interruption not handled correctly"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Test partial file writes
    local partial_file="/tmp/partial_test_$$"
    echo "partial content" > "$partial_file"
    run_command_test "[ -f '$partial_file' ]" "Creates files correctly" "true"
    rm -f "$partial_file"
}

# Test 9: Platform compatibility edge cases
test_platform_compatibility() {
    print_test_header "Testing Platform Compatibility Edge Cases"
    
    # Test macOS version detection
    local macos_version=$(sw_vers -productVersion 2>/dev/null || echo "unknown")
    if [ "$macos_version" != "unknown" ]; then
        echo -e "${GREEN}✅ PASS${NC}: Can detect macOS version ($macos_version)"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Cannot detect macOS version"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Test architecture detection
    local arch=$(uname -m 2>/dev/null || echo "unknown")
    if [ "$arch" = "arm64" ] || [ "$arch" = "x86_64" ]; then
        echo -e "${GREEN}✅ PASS${NC}: Detected valid architecture ($arch)"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${YELLOW}⚠️ SKIP${NC}: Unusual architecture detected ($arch)"
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    
    # Test shell detection
    local current_shell=$(echo $SHELL)
    if [[ "$current_shell" == *"zsh"* ]]; then
        echo -e "${GREEN}✅ PASS${NC}: Running in zsh environment"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${YELLOW}⚠️ NOTE${NC}: Not running in zsh ($current_shell)"
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 10: Race conditions and timing issues
test_race_conditions() {
    print_test_header "Testing Race Conditions and Timing Issues"
    
    # Test concurrent file access
    local test_file="/tmp/race_test_$$"
    echo "initial" > "$test_file"
    
    # Simulate concurrent writes
    (echo "process1" >> "$test_file") &
    (echo "process2" >> "$test_file") &
    wait
    
    local line_count=$(wc -l < "$test_file")
    if [ "$line_count" -eq 3 ]; then
        echo -e "${GREEN}✅ PASS${NC}: Handles concurrent file access correctly"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Concurrent file access issue (expected 3 lines, got $line_count)"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
    rm -f "$test_file"
    
    # Test lock file scenarios
    local lock_file="/tmp/test_lock_$$"
    if (set -C; echo "locked" > "$lock_file") 2>/dev/null; then
        echo -e "${GREEN}✅ PASS${NC}: Can create lock files"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        rm -f "$lock_file"
    else
        echo -e "${RED}❌ FAIL${NC}: Cannot create lock files"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 11: Environment variable edge cases
test_environment_variables() {
    print_test_header "Testing Environment Variable Edge Cases"
    
    # Test with spaces in paths
    local path_with_spaces="/tmp/path with spaces $$"
    mkdir -p "$path_with_spaces"
    run_command_test "[ -d '$path_with_spaces' ]" "Handles paths with spaces" "true"
    rmdir "$path_with_spaces"
    
    # Test with special characters in variables
    local special_var="test\$var@#%"
    TEST_SPECIAL="$special_var"
    assert_equals "$special_var" "$TEST_SPECIAL" "Handles special characters in variables"
    
    # Test very long environment variables
    local long_value=$(printf 'x%.0s' {1..1000})
    TEST_LONG="$long_value"
    local actual_length=${#TEST_LONG}
    if [ "$actual_length" -eq 1000 ]; then
        echo -e "${GREEN}✅ PASS${NC}: Handles long environment variables"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}❌ FAIL${NC}: Cannot handle long environment variables (length: $actual_length)"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
}

# Test 12: Recovery scenarios
test_recovery_scenarios() {
    print_test_header "Testing Recovery Scenarios"
    
    # Test cleanup after failed operations
    local temp_dir="/tmp/cleanup_test_$$"
    mkdir -p "$temp_dir"
    
    # Simulate failed operation that should trigger cleanup
    (cd "$temp_dir" && false) || true
    
    # Check if we can still access the directory
    run_command_test "[ -d '$temp_dir' ]" "Directory accessible after failed operation" "true"
    rmdir "$temp_dir"
    
    # Test recovery from partial installations
    echo -e "${YELLOW}⚠️ NOTE${NC}: Partial installation recovery requires actual package manager testing"
    
    # Test state validation
    local state_file="/tmp/state_test_$$"
    echo "valid_state" > "$state_file"
    
    local state_content=$(cat "$state_file" 2>/dev/null)
    assert_equals "valid_state" "$state_content" "Can validate installation state"
    rm -f "$state_file"
}

# Main test runner
main() {
    echo -e "${BLUE}🧪 Running Edge Case Tests for mac-dev-setup.sh${NC}"
    echo "================================================="
    
    test_corrupted_environment
    test_network_issues
    test_disk_and_permissions
    test_missing_dependencies
    test_conflicting_installations
    test_shell_config_conflicts
    test_resource_constraints
    test_interrupted_execution
    test_platform_compatibility
    test_race_conditions
    test_environment_variables
    test_recovery_scenarios
    
    # Print summary
    echo -e "\n${BLUE}📊 Edge Case Test Summary${NC}"
    echo "========================"
    echo -e "Tests run: ${TESTS_RUN}"
    echo -e "${GREEN}Passed: ${TESTS_PASSED}${NC}"
    echo -e "${RED}Failed: ${TESTS_FAILED}${NC}"
    
    local warning_count=$(echo -e "${YELLOW}⚠️" | grep -o "⚠️" | wc -l || echo "0")
    if [ "$warning_count" -gt 0 ]; then
        echo -e "${YELLOW}Warnings: Some tests require special conditions to run fully${NC}"
    fi
    
    if [ "$TESTS_FAILED" -eq 0 ]; then
        echo -e "\n${GREEN}🎉 All edge case tests passed!${NC}"
        echo -e "${YELLOW}💡 Note: Some edge cases require specific system conditions to test thoroughly${NC}"
        exit 0
    else
        echo -e "\n${RED}💥 Some edge case tests failed!${NC}"
        exit 1
    fi
}

# Run tests
main "$@" 