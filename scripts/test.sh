#!/bin/bash
# Test script for Bitwarden Environment Extractor

set -e  # Exit on any error

echo "Running Bitwarden Environment Extractor tests..."

# Test 1: Check if script is executable
echo "Test 1: Checking script executability..."
if [ -x "$HOME/simple_bw_extractor.py" ]; then
    echo "✓ Script is executable"
else
    echo "✗ Script is not executable"
    chmod +x "$HOME/simple_bw_extractor.py"
    echo "✓ Fixed permissions"
fi

# Test 2: Check if functions are available
echo "Test 2: Checking shell function availability..."
if type bw_env_extract &>/dev/null; then
    echo "✓ bw_env_extract function is available"
else
    echo "✗ bw_env_extract function is not available"
    source "$HOME/.bash_functions"
    if type bw_env_extract &>/dev/null; then
        echo "✓ Function available after sourcing"
    else
        echo "✗ Function still not available after sourcing"
    fi
fi

if type load_bw_env &>/dev/null; then
    echo "✓ load_bw_env function is available"
else
    echo "✗ load_bw_env function is not available"
    source "$HOME/.bash_functions"
    if type load_bw_env &>/dev/null; then
        echo "✓ Function available after sourcing"
    else
        echo "✗ Function still not available after sourcing"
    fi
fi

# Test 3: Check if alias is available
echo "Test 3: Checking alias availability..."
if alias bwenv &>/dev/null; then
    echo "✓ bwenv alias is available"
else
    echo "✗ bwenv alias is not available"
    source "$HOME/.bash_aliases"
    if alias bwenv &>/dev/null; then
        echo "✓ Alias available after sourcing"
    else
        echo "✗ Alias still not available after sourcing"
    fi
fi

# Test 4: Check if Bitwarden CLI is available
echo "Test 4: Checking Bitwarden CLI availability..."
if command -v bw &>/dev/null; then
    echo "✓ Bitwarden CLI is available"
else
    echo "✗ Bitwarden CLI is not available"
    echo "Please install Bitwarden CLI from https://github.com/bitwarden/cli"
    exit 1
fi

# Test 5: Try running the extraction (will create empty file if no items in vault)
echo "Test 5: Testing extraction functionality..."
if bw login --check &>/dev/null; then
    echo "✓ Bitwarden authentication verified"
    
    # Run the function (even if no items in vault, this tests basic functionality)
    # We'll redirect output to avoid too much noise
    if bw_env_extract "$HOME/bitwarden_test.env" &>/dev/null; then
        if [ -f "$HOME/bitwarden_test.env" ]; then
            echo "✓ Extraction completed successfully"
            echo "✓ Environment file created"
        else
            echo "✗ Environment file was not created"
        fi
    else
        echo "✗ Extraction failed"
    fi
    
    # Clean up test file
    if [ -f "$HOME/bitwarden_test.env" ]; then
        rm "$HOME/bitwarden_test.env"
        echo "✓ Test file cleaned up"
    fi
else
    echo "✗ Not logged into Bitwarden, skipping extraction test"
    echo "Please run 'bw login' to enable full functionality"
fi

echo "All tests completed!"