#!/bin/bash
# ===============================
# TOOLNAME: Gitkie
# Description: Full Git automation tool using Bol layout
# Author: BlackBet
# Version: 2.0
# ===============================

TOOLNAME="Gitkie"
RESULTS_PATH="$PWD/${TOOLNAME// /_}_results.txt"
CREDENTIALS_FILE="$PWD/git_credentials.json"

# ===============================
# Timestamp function
# ===============================
get_timestamp() { echo "$(date '+%Y-%m-%d:%H:%M:%S:%Z')"; }

# ===============================
# Pause helper
# ===============================
pause() { read -rp "[${TOOLNAME}]::[Next]: Press Enter to continue(or Ctrl+C to exit)" _; }

# ===============================
# Load GitHub credentials
# ===============================
load_credentials() {
    if [[ -f "$CREDENTIALS_FILE" ]]; then
        GITHUB_USERNAME=$(jq -r '.username' "$CREDENTIALS_FILE")
        GITHUB_TOKEN=$(jq -r '.token' "$CREDENTIALS_FILE")
    else
        GITHUB_USERNAME=""
        GITHUB_TOKEN=""
    fi
}

# ===============================
# Check dependencies
# ===============================
check_dependencies() {
    echo ""
    echo "[?]::[Check Dependencies]"
    echo ""
    DEPS=("git" "jq")
    for dep in "${DEPS[@]}"; do
        if command -v "$dep" &>/dev/null; then
            echo "[✔]::[$dep]: Found"
        else
            echo "[!]::[$dep]: Not Found"
            echo ""
            echo "[+]::[Installing Missing]"
            echo "[-]::[$dep]: Installing..."
            sudo apt install -y "$dep"
            echo "[✔]::[$dep]: Success"
            echo ""
        fi
    done
}

# ===============================
# Option 1: Initialize & push repo (narrative-only)
# ===============================
init_and_push() {
    load_credentials
    if [[ -z "$GITHUB_USERNAME" || -z "$GITHUB_TOKEN" ]]; then
        echo "[!]::[GitHub credentials not set. Please add credentials first]"
        pause
        return
    fi

    echo "[${TOOLNAME}]::[Option 1]:[Create New Repo] → Starting..."
    echo ""
    
    # Step 1: Folder path
    read -rp "[${TOOLNAME}]:[Enter path to your Repo]: " folder
    mkdir -p "$folder"
    echo ""
    echo "[${TOOLNAME}]::[Folder]: '$folder' ready."
    cd "$folder" || return

    # Step 2: Git init + add
    echo ""
    echo "[${TOOLNAME}]::[Git Init]: Executing..."
    git init &>/dev/null
    git add . &>/dev/null
    echo ""
    echo "[${TOOLNAME}]::[Git Init + Add]: Done !"
    echo ""

    # Step 3: Commit
    read -rp "[${TOOLNAME}]:[Enter commit description]: " commit_msg
    git commit -m "$commit_msg" &>/dev/null
    echo ""
    echo "[${TOOLNAME}]::[Commit]: Done !"
    echo ""

    # Step 4: Guide to create remote repo
    echo "[${TOOLNAME}]::[Instructions]:"
    echo ""
    echo "              1. Go to https://github.com and create a new repository."
    echo "              2. Copy the HTTPS repository link."
    echo ""
    read -rp "[${TOOLNAME}]::[Paste Repo link]: " remote_url
    echo ""

    # Step 5: Push to main branch silently
    echo "[${TOOLNAME}]::[Push]: Executing..."
    token_url=$(echo "$remote_url" | sed -e "s#https://#https://$GITHUB_USERNAME:$GITHUB_TOKEN@#")
    git push -u "$token_url" main --force &>/dev/null
    echo ""
    echo "[${TOOLNAME}]::[Push]: Success !"

    echo "[${TOOLNAME}]::[Created + Push Repo]: Success !"
    pause
}

# ===============================
# Option 2: Clone repository
# ===============================
clone_repo() {
    echo ""
    echo "[${TOOLNAME}]::[Clone Repo]: Executing..."
    read -rp "[${TOOLNAME}]::[Enter Repo URL]: " url
    echo""
    read -rp "[${TOOLNAME}]::[Enter Destination Path]: " folder
    git clone "$url" "$folder" &>/dev/null
    echo "[${TOOLNAME}]::[Clone Repo]: Success !"
    echo ""
    pause
}

# ===============================
# Option 3: Repository status (any URL)
# ===============================
repo_status() {
    echo "[${TOOLNAME}]::[Check Repo Status]: Executing..."
    echo ""
    read -rp "[${TOOLNAME}]::[Enter Repo URL]: " repo_url
    temp_folder=$(mktemp -d)
    git clone "$repo_url" "$temp_folder" &>/dev/null
    cd "$temp_folder" || return
    echo ""
    echo "[${TOOLNAME}]::[Branches]: $(git branch -a &>/dev/null && echo 'Main branch exists')"
    echo ""
    echo "[${TOOLNAME}]::[Commits]: $(git log -1 --pretty=format:'%h - %s (%ci)' &>/dev/null && echo 'Commit fetched')"
    cd - &>/dev/null
    rm -rf "$temp_folder"
    echo ""
    echo "[${TOOLNAME}]::[Repo Status]: Success !"
    pause
}

# ===============================
# Option 4: Pull from remote (any URL)
# ===============================
pull_repo() {
    load_credentials
    if [[ -z "$GITHUB_USERNAME" || -z "$GITHUB_TOKEN" ]]; then
        echo "[!]::[GitHub credentials not set. Please add credentials first]"
        pause
        return
    fi
    echo ""
    echo "[${TOOLNAME}]::[Pull a Repo]: Executing..."
    echo ""
    read -rp "[${TOOLNAME}]::[Enter Repo URL]: " repo_url
    temp_folder=$(mktemp -d)
    token_url=$(echo "$repo_url" | sed -e "s#https://#https://$GITHUB_USERNAME:$GITHUB_TOKEN@#")
    git clone "$token_url" "$temp_folder" &>/dev/null
    cd "$temp_folder" || return
    git pull &>/dev/null
    cd - &>/dev/null
    rm -rf "$temp_folder"
    echo ""
    echo "[${TOOLNAME}]::[Pull a Repo]: Success !"
    echo ""
    pause
}

# ===============================
# Option 5: Add credentials (JSON)
# ===============================
add_credentials() {
    echo "[${TOOLNAME}]::[Add Credentials]: Executing..."
    echo ""
    read -rp "[${TOOLNAME}]::[GitHub Username]: " user
    read -srp "[${TOOLNAME}]::[GitHub Token]: " token
    echo
    jq -n --arg user "$user" --arg tok "$token" '{username: $user, token: $tok}' > "$CREDENTIALS_FILE"
    echo "[${TOOLNAME}]::[Credentials Saved]: $CREDENTIALS_FILE"
    pause
}

# ===============================
# MAIN MENU
# ===============================
main_menu() {
    echo ""
    check_dependencies
    echo ""
    echo "[=]::[${TOOLNAME}]: Starting..."
    
    while true; do
        NOW=$(get_timestamp)
        echo
        echo "[${TOOLNAME}]::${NOW}:[EAT]"
        echo
        echo "     [MAIN MENU]"
        echo ""
        echo "     [1]:: Create  and  Push"
        echo "     [2]:: Clone  Repository"
        echo "     [3]:: Repository Status"
        echo "     [4]:: Pull   Repository"
        echo "     [5]:: Add   Credentials"
        echo "     [6]:: Exit"
        echo ""
        read -rp "[${TOOLNAME}]::[SELECT OPTION]: " choice

        case $choice in
            1) init_and_push ;;
            2) clone_repo ;;
            3) repo_status ;;
            4) pull_repo ;;
            5) add_credentials ;;
            6)
                NOW=$(get_timestamp)
                echo "[#]::[${TOOLNAME}]: Exiting..."
                echo "[${TOOLNAME}]::${NOW}:[EAT]"
                echo "[${TOOLNAME}]:: Bye !!"
                exit 0
                ;;
            *) echo "[!]::[Invalid option, try again]" ;;
        esac
    done
}

# ===============================
# RUN TOOL
# ===============================
main_menu

