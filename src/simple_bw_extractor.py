#!/usr/bin/env python3
import json
import os
import re
import subprocess
import sys

def run_bw_command(command):
    try:
        result = subprocess.run(command, capture_output=True, text=True, shell=True)
        if result.returncode != 0:
            print(f"Error executing command: {result.stderr}")
            return None
        return json.loads(result.stdout) if result.stdout.strip() else None
    except Exception as e:
        print(f"Exception while executing command: {e}")
        return None

def login_to_bitwarden():
    result = subprocess.run(['bw', 'login', '--check'], capture_output=True, text=True)
    if result.returncode != 0:
        print("Not logged into Bitwarden. Please log in first using: bw login")
        return False
    return True

def sync_bitwarden():
    print("Syncing Bitwarden vault...")
    result = subprocess.run(['bw', 'sync'], capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Failed to sync Bitwarden vault: {result.stderr}")
        return False
    print("Sync completed.")
    return True

def normalize_name(title):
    normalized = re.sub(r'[^w]', '_', title)
    normalized = re.sub(r'_+', '_', normalized)
    normalized = normalized.strip('_')
    return normalized

def is_valid_env_key(key):
    return re.match(r'^[A-Z_][A-Z0-9_]*$', key) is not None

def extract_env_vars_from_item(item):
    env_vars = {}
    
    if item.get('type') == 1:  # Login type
        title = item.get('name', '')
        normalized_title = normalize_name(title)
        
        if item.get('login') and item.get('login').get('username'):
            username_key = f"{normalized_title.upper()}_USERNAME"
            env_vars[username_key] = item['login']['username']
        
        if item.get('login') and item.get('login').get('password'):
            password_key = f"{normalized_title.upper()}_PASSWORD"
            env_vars[password_key] = item['login']['password']
        
        for field in item.get('fields', []):
            if field.get('name') and field.get('value'):
                field_name = field['name'].upper()
                if is_valid_env_key(field_name):
                    env_vars[field_name] = field['value']
                else:
                    env_vars[f"{normalized_title.upper()}_{field_name}"] = field['value']
    
    elif item.get('type') == 2:  # Secure note type
        title = item.get('name', '')
        normalized_title = normalize_name(title)
        
        for field in item.get('fields', []):
            if field.get('name') and field.get('value'):
                field_name = field['name'].upper()
                
                if is_valid_env_key(field_name):
                    env_vars[field_name] = field['value']
                else:
                    env_vars[f"{normalized_title.upper()}_{field_name}"] = field['value']
    
    elif item.get('type') in [3, 4]:  # Card or Identity types
        title = item.get('name', '')
        normalized_title = normalize_name(title)
        
        for field in item.get('fields', []):
            if field.get('name') and field.get('value'):
                field_name = field['name'].upper()
                
                if is_valid_env_key(field_name):
                    env_vars[field_name] = field['value']
                else:
                    combined_key = f"{normalized_title.upper()}_{field_name}"
                    env_vars[combined_key] = field['value']

    return env_vars

def extract_secrets_to_env():
    if not login_to_bitwarden():
        return
    
    if not sync_bitwarden():
        return
    
    print("Getting items from Bitwarden vault...")
    command = "bw list items --pretty"
    items = run_bw_command(command)
    
    if not items:
        print("No items found in Bitwarden vault.")
        # Still create the file even if no items are found
        env_file_path = "/home/foomanchu8008/bitwarden.env"
        with open(env_file_path, "w") as f:
            f.write("# Environment variables extracted from Bitwardenn")
            f.write("# This file contains sensitive information - DO NOT COMMIT TO VERSION CONTROLnn")
            f.write("# No secrets found in Bitwarden vaultn")
        print(f"Created {env_file_path} with instructions.")
        return
    
    all_env_vars = {}
    
    for item in items:
        env_vars = extract_env_vars_from_item(item)
        all_env_vars.update(env_vars)
    
    env_file_path = "/home/foomanchu8008/bitwarden.env"
    with open(env_file_path, "w") as f:
        f.write("# Environment variables extracted from Bitwardenn")
        f.write("# This file contains sensitive information - DO NOT COMMIT TO VERSION CONTROLnn")
        
        if all_env_vars:
            for key, value in sorted(all_env_vars.items()):
                escaped_value = json.dumps(value)[1:-1]
                f.write(f'{key}="{escaped_value}"n')
            print(f"Created {env_file_path} with {len(all_env_vars)} environment variables.")
        else:
            f.write("# No secrets found in Bitwarden vaultn")
            print(f"No secrets found in Bitwarden vault. Created {env_file_path} with instructions.")

if __name__ == "__main__":
    print("Starting Bitwarden to .env file extraction...")
    extract_secrets_to_env()
    print("Done! Check the .env file that was created.")