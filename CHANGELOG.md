# Changelog

All notable changes to the Bitwarden Environment Extractor project will be documented in this file.

## [Unreleased]

## [1.0.0] - 2023-09-27
### Added
- Initial release of Bitwarden to Environment Variables Extractor
- Python script to extract Bitwarden secrets to .env format
- Support for Login, Secure Note, Card, and Identity items
- Automatic naming of environment variables from item titles
- Proper escaping of special characters in secrets
- Shell integration with bash and zsh
- `bwenv` alias for quick extraction
- `load_bw_env` function to load environment variables
- Comprehensive documentation

### Changed
- N/A

### Deprecated
- N/A

### Removed
- N/A

### Fixed
- N/A

### Security
- Added security warnings to generated .env files
- Proper file permission handling guidance