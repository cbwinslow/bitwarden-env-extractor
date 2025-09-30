# Bitwarden Environment Extractor Configuration Template

# This file provides configuration options for the Bitwarden Environment Extractor
# Copy this file to ~/.bitwarden_env_config and modify as needed

# Output file location (default: ~/bitwarden.env)
export BW_ENV_OUTPUT_FILE="$HOME/bitwarden.env"

# Additional Bitwarden CLI options (if needed)
export BW_ENV_BW_OPTIONS=""

# Whether to include header with security warnings (default: true)
export BW_ENV_INCLUDE_HEADER="true"

# File permissions for generated files (default: 600)
export BW_ENV_FILE_PERMISSIONS="600"

# Whether to sync before extracting (default: true)
export BW_ENV_AUTO_SYNC="true"

# Filters (set to comma-separated values or empty for all)
# Item types: 1=login, 2=secure note, 3=card, 4=identity
export BW_ENV_INCLUDE_TYPES=""  # All types if empty

# Optional: specific item IDs to extract (if empty, extracts all)
export BW_ENV_ITEM_IDS=""

# Optional: search term to filter items
export BW_ENV_SEARCH_TERM=""

# Log level for extraction process (DEBUG, INFO, WARN, ERROR)
export BW_ENV_LOG_LEVEL="INFO"