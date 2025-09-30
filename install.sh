#!/bin/bash
# Bitwarden Environment Extractor - Installation Script
# This script installs and configures the Bitwarden Environment Extractor

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}Bitwarden Environment Extractor${NC}"
    echo -e "${BLUE}Installation Script${NC}"
    echo -e "${BLUE}================================${NC}"
    echo
}

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root (not needed for this script)
check_permissions() {
    if [[ $EUID -eq 0 ]]; then
        print_warning "This script does not require root privileges. Running as root is not recommended."
    fi
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Python 3 is available
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 is required but not installed."
        exit 1
    fi
    
    # Check if Bitwarden CLI is available
    if ! command -v bw &> /dev/null; then
        print_error "Bitwarden CLI (bw) is required but not installed."
        echo "Please install it from: https://github.com/bitwarden/cli"
        exit 1
    fi
    
    print_success "All prerequisites satisfied"
}

# Install the main script
install_script() {
    print_status "Installing Bitwarden Environment Extractor script..."
    
    SCRIPT_SRC="$HOME/bitwarden-env-extractor/src/simple_bw_extractor.py"
    SCRIPT_DEST="$HOME/simple_bw_extractor.py"
    
    if [ -f "$SCRIPT_SRC" ]; then
        cp "$SCRIPT_SRC" "$SCRIPT_DEST"
        chmod +x "$SCRIPT_DEST"
        print_success "Script installed to $SCRIPT_DEST"
    else
        print_error "Source script not found at $SCRIPT_SRC"
        exit 1
    fi
}

# Update bash functions with the new function
update_bash_functions() {
    print_status "Updating bash functions..."
    
    # Check if the function already exists
    if grep -q "bw_env_extract" "$HOME/.bash_functions"; then
        print_status "bw_env_extract function already exists in .bash_functions"
    else
        # Append the function to .bash_functions
        cat >> "$HOME/.bash_functions" << 'EOF'

# Function to extract Bitwarden secrets to .env file
bw_env_extract() {
    local output_file="${1:-$HOME/bitwarden.env}"
    local script_path="$HOME/simple_bw_extractor.py"
    
    # Check if the script exists
    if [[ ! -f "$script_path" ]]; then
        echo "Error: Bitwarden extractor script not found at $script_path"
        echo "Please make sure the script exists or run the setup again."
        return 1
    fi
    
    # Run the Python script to extract Bitwarden secrets
    echo "Extracting secrets from Bitwarden to $output_file..."
    python3 "$script_path"
    
    if [[ $? -eq 0 ]]; then
        echo "Successfully created $output_file"
        echo "To load these variables in your current session: source $output_file"
    else
        echo "Failed to extract secrets from Bitwarden"
        return 1
    fi
}

# Function to load Bitwarden .env file variables into current session
load_bw_env() {
    local env_file="${1:-$HOME/bitwarden.env}"
    
    if [[ ! -f "$env_file" ]]; then
        echo "Error: .env file not found at $env_file"
        return 1
    fi
    
    echo "Loading environment variables from $env_file..."
    export $(grep -v '^#' "$env_file" | xargs)
    echo "Environment variables loaded successfully."
}
EOF
        print_success "Function added to .bash_functions"
    fi
}

# Update bash aliases with the new alias
update_bash_aliases() {
    print_status "Updating bash aliases..."
    
    # Check if the alias already exists
    if grep -q "bwenv" "$HOME/.bash_aliases"; then
        print_status "bwenv alias already exists in .bash_aliases"
    else
        # Append the alias to .bash_aliases
        echo "" >> "$HOME/.bash_aliases"
        echo "# Bitwarden environment extraction alias" >> "$HOME/.bash_aliases"
        echo "alias bwenv='bw_env_extract'" >> "$HOME/.bash_aliases"
        print_success "Alias added to .bash_aliases"
    fi
}

# Ensure zsh configuration sources bash functions and aliases
update_zsh_config() {
    print_status "Updating zsh configuration..."
    
    # Check if the sourcing already exists in the zsh file
    if grep -q "bash_functions" "$HOME/.dotbins/shell/zsh.sh"; then
        print_status "Zsh configuration already includes bash functions and aliases"
    else
        # Append the sourcing commands to zsh.sh
        cat >> "$HOME/.dotbins/shell/zsh.sh" << 'EOF'

# Source bash functions and aliases for compatibility
if [ -f ~/.bash_functions ]; then
    source ~/.bash_functions
fi

if [ -f ~/.bash_aliases ]; then
    source ~/.bash_aliases
fi
EOF
        print_success "Zsh configuration updated"
    fi
}

# Set secure permissions
set_secure_permissions() {
    print_status "Setting secure permissions..."
    chmod 600 "$HOME/.bash_functions" "$HOME/.bash_aliases" 2>/dev/null || true
    chmod 600 "$HOME/simple_bw_extractor.py" 2>/dev/null || true
    print_success "Secure permissions set"
}

# Final verification
verify_installation() {
    print_status "Verifying installation..."
    
    # Check if the script exists
    if [ ! -f "$HOME/simple_bw_extractor.py" ]; then
        print_error "Installation failed: script not found"
        exit 1
    fi
    
    # Check if the function exists in .bash_functions
    if ! grep -q "bw_env_extract" "$HOME/.bash_functions"; then
        print_error "Installation failed: function not found in .bash_functions"
        exit 1
    fi
    
    # Check if the alias exists in .bash_aliases
    if ! grep -q "bwenv" "$HOME/.bash_aliases"; then
        print_error "Installation failed: alias not found in .bash_aliases"
        exit 1
    fi
    
    print_success "Installation verified successfully!"
    echo
    print_status "To use the tool immediately in the current session:"
    echo "  source ~/.bash_functions"
    echo "  source ~/.bash_aliases"
    echo
    print_status "Or start a new shell session."
    echo
    print_status "Usage examples:"
    echo "  bwenv                     # Extract secrets to ~/bitwarden.env"
    echo "  load_bw_env               # Load environment variables from ~/bitwarden.env"
    echo "  bw_env_extract [file]     # Extract to a custom file location"
}

# Main installation process
main() {
    print_header
    check_permissions
    check_prerequisites
    install_script
    update_bash_functions
    update_bash_aliases
    update_zsh_config
    set_secure_permissions
    verify_installation
    
    echo
    print_success "Installation completed successfully!"
    echo
    print_status "Note: You may need to restart your shell or run 'source ~/.bashrc'"
    print_status "to make the functions and aliases available in your current session."
}

# Run the main function
main "$@"