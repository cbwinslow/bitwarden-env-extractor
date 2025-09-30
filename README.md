# Bitwarden to Environment Variables Extractor

A Python script that extracts secrets from your Bitwarden vault and creates a `.env` file for use in development projects and automation scripts.

## Table of Contents
- [Overview](#overview)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Examples](#examples)
- [Security Considerations](#security-considerations)
- [Shell Integration](#shell-integration)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## Overview

The Bitwarden to Environment Variables Extractor is a Python script that connects to your Bitwarden vault and extracts stored secrets into a properly formatted `.env` file. This allows you to easily use your Bitwarden secrets in development environments, CI/CD pipelines, or any other system that requires environment variables.

The script handles various types of Bitwarden items:
- Login credentials (username/password)
- Secure notes with custom fields
- Card and identity items with custom fields

## Features

- **Multi-Item Support**: Extracts secrets from various Bitwarden item types
- **Smart Naming**: Automatically creates environment variable names from item titles
- **Field Detection**: Recognizes pre-defined field names (like `GITHUB_API_KEY`) or creates names from item titles
- **Safe Value Escaping**: Properly escapes special characters in secrets
- **Customizable Output**: Creates a standardized `.env` file with proper header documentation
- **Cross-Shell Compatible**: Functions and aliases work in both bash and zsh

## Prerequisites

- Python 3.6+
- Bitwarden CLI (`bw`) installed and authenticated
- At least one item in your Bitwarden vault

## Installation

1. **Install Bitwarden CLI**:
   ```bash
   # For Linux, macOS, or Windows
   # Visit https://github.com/bitwarden/cli for installation instructions
   ```

2. **Authenticate with Bitwarden**:
   ```bash
   bw login
   # Or if using session tokens:
   export BW_SESSION="your_session_token"
   ```

3. **Clone or download the script**:
   This script should be in your home directory as `simple_bw_extractor.py`.

## Usage

### Basic Usage

```bash
python3 ~/simple_bw_extractor.py
```

This will create a `~/bitwarden.env` file containing your secrets.

### Shell Functions

After setting up shell integration (see below), you can use:

```bash
bwenv                    # Extract secrets to ~/bitwarden.env
load_bw_env              # Load variables from ~/bitwarden.env to current session
```

### Manual Command

```bash
# Extract secrets from Bitwarden to a custom location
python3 ~/simple_bw_extractor.py
```

## Examples

### Example 1: Extracting GitHub Credentials

If you have a Bitwarden item named "GitHub Account" with a field named "API_TOKEN", the script will create:
```
GITHUB_ACCOUNT_API_TOKEN="your_actual_token_here"
GITHUB_ACCOUNT_USERNAME="your_username"
GITHUB_ACCOUNT_PASSWORD="your_password"
```

### Example 2: Using with a project

```bash
# Extract secrets
python3 ~/simple_bw_extractor.py

# Load into current session
source ~/bitwarden.env

# Use in your application
export $(grep -v '^#' ~/bitwarden.env | xargs)  # Alternative method
```

### Example 3: In a CI/CD Pipeline

```bash
# Assuming BW_SESSION is set in your CI environment
python3 ~/simple_bw_extractor.py
source ~/bitwarden.env
# Run your application with the secrets loaded
```

## Security Considerations

⚠️ **CRITICAL SECURITY NOTICE**:
- Never commit the generated `.env` files to version control systems
- The script adds a header to warn about this, but you must still exercise caution
- Be mindful of where the generated files are stored and who has access
- Consider the security implications of loading secrets into shell environments
- The script stores secrets in plain text format in the `.env` file - ensure this file has appropriate permissions

### Recommended Security Practices

1. **File Permissions**: Ensure the `.env` file has restrictive permissions:
   ```bash
   chmod 600 ~/bitwarden.env
   ```

2. **Use in Scripts**: When using the file in scripts, consider passing secrets as arguments rather than environment variables when possible.

3. **Clean Up**: Remove `.env` files after use if they're temporary:
   ```bash
   # Use the secrets...
   # Then remove the file
   rm ~/bitwarden.env
   ```

## Shell Integration

The script has been integrated into your shell environment with the following components:

### Bash Integration

The script is integrated via:
- `~/.bash_functions`: Contains the `bw_env_extract()` function
- `~/.bash_aliases`: Contains the `bwenv` alias

### Zsh Integration

The same functions and aliases are available in zsh through the integration with bash configuration files.

### Available Commands

- `bwenv` - Extracts secrets to `~/bitwarden.env`
- `bw_env_extract [output_file]` - The full function allowing custom output path
- `load_bw_env [env_file]` - Loads an environment file into the current session

## Troubleshooting

### Common Issues

1. **"Not logged into Bitwarden" Error**:
   - Ensure you have run `bw login` or set the `BW_SESSION` environment variable
   - Verify Bitwarden CLI is working with `bw list items`

2. **"No items found in Bitwarden vault"**:
   - Verify your vault has items
   - Run `bw sync` to ensure your local vault is up-to-date

3. **Python Dependencies**:
   - The script uses only standard Python libraries
   - Ensure Python 3.6+ is installed

4. **File Permissions**:
   - Ensure the script has execute permissions: `chmod +x simple_bw_extractor.py`

### Debug Steps

1. Test Bitwarden CLI directly:
   ```bash
   bw list items --pretty | head -10
   ```

2. Run the script with verbose output (modify the script to add more print statements if needed)

3. Check file permissions:
   ```bash
   ls -la ~/bitwarden.env
   ```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the terms specified in the LICENSE file (to be added separately).

## Support

For support, please create an issue in the repository or contact the project maintainers.