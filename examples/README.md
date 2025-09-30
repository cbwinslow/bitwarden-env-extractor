# Examples for Bitwarden Environment Extractor

This directory contains examples of how to use the Bitwarden Environment Extractor in various scenarios.

## Basic Usage

### Example 1: Simple Extraction
```bash
# Extract all secrets to the default location
bwenv

# Check the generated file
cat ~/bitwarden.env
```

### Example 2: Custom Output Location
```bash
# Extract secrets to a project-specific location
bw_env_extract ~/myproject/.env

# Load the secrets into the current session
load_bw_env ~/myproject/.env
```

## Project-Specific Examples

### Example 3: Django Project Setup
```bash
# Extract secrets for a Django project
bwenv

# Use with Django (add to your Django settings or run configuration)
export $(grep -v '^#' ~/bitwarden.env | xargs)
python manage.py runserver
```

### Example 4: Node.js Project Setup
```bash
# Create a script for Node.js projects
bwenv
source ~/bitwarden.env
npm start
```

### Example 5: Docker Environment Setup
```bash
# Extract and use with Docker
bwenv

# Create a docker-compose override
docker-compose --env-file ~/bitwarden.env up
```

## Shell Integration Examples

### Example 6: Using Functions Directly
```bash
# Use the function with a custom path
bw_env_extract /tmp/mysecrets.env

# Load custom environment file
load_bw_env /tmp/mysecrets.env

# Verify variables are loaded
printenv | grep YOUR_API_KEY
```

## Advanced Examples

### Example 7: Selective Secret Usage
```bash
# After extraction, you can use specific variables:
source ~/bitwarden.env
echo "Using GitHub API at $(date)" > /tmp/github_log.txt
curl -H "Authorization: token $GITHUB_API_TOKEN" https://api.github.com/user
```

### Example 8: CI/CD Integration
```bash
#!/bin/bash
# Example CI/CD script using the extractor

# In CI environment, BW_SESSION should already be set
bwenv

# Source the environment in the same script
set -a  # automatically export all variables
source ~/bitwarden.env
set +a

# Run your deployment or test commands
npm test
```

### Example 9: Security-Aware Usage
```bash
#!/bin/bash
# Secure usage example with cleanup

# Extract secrets
bw_env_extract /tmp/secrets.env

# Set restrictive permissions
chmod 600 /tmp/secrets.env

# Source the environment
source /tmp/secrets.env

# Run sensitive operations
./sensitive_script.sh

# Clean up immediately
rm /tmp/secrets.env
unset SENSITIVE_VARIABLE  # if needed for additional security
```

## Troubleshooting Examples

### Example 10: Debugging Extraction Issues
```bash
# Check if Bitwarden CLI is working
bw list items --pretty | head -5

# Verify the function is loaded
type bw_env_extract

# Run extraction with explicit path
python3 ~/simple_bw_extractor.py

# Check the generated file
ls -la ~/bitwarden.env
head ~/bitwarden.env
```

## Integration with Other Tools

### Example 11: Using with direnv
```bash
# In your project .envrc file:
export $(grep -v '^#' ~/bitwarden.env | xargs)
```

### Example 12: Using with Ansible
```bash
# For Ansible playbooks
export ANSIBLE_VARS_ENABLED=env_vars
bwenv
ansible-playbook -e "@~/bitwarden.env" myplaybook.yml
```

These examples demonstrate various ways to use the Bitwarden Environment Extractor in different contexts. Remember to follow security best practices when using these examples in real-world scenarios.