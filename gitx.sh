#!/bin/bash
# TOOLNAME: Gitx
# Author: BlackBet Ops
# Version: 2.1

# ────────────────────────────── COLORS ──────────────────────────────
RED="\e[31m"; GREEN="\e[32m"; YELLOW="\e[33m"; CYAN="\e[36m"; BLUE="\e[34m"; RESET="\e[0m"

banner() {
    art=(
"  ██████╗ ██╗████████╗██╗  ██╗ "
" ██╔════╝ ██║╚══██╔══╝╚██╗██╔╝ "
" ██║  ███╗██║   ██║    ╚███╔╝  "
" ██║   ██║██║   ██║    ██╔██╗  "
" ╚██████╔╝██║   ██║   ██╔╝ ██╗ "
"  ╚═════╝ ╚═╝   ╚═╝   ╚═╝  ╚═╝ "
    )


    max_length=0
    for line in "${art[@]}"; do
        (( ${#line} > max_length )) && max_length=${#line}
    done

    border_top="╔$(printf '═%.0s' $(seq 1 $max_length))╗"
    border_bottom="╚$(printf '═%.0s' $(seq 1 $max_length))╝"

    echo -e "${GREEN}"
    echo "$border_top"
    for line in "${art[@]}"; do
        printf "║%-${max_length}s║\n" "$line"
    done
    echo "$border_bottom"
    echo -e "${RESET}"
}


TOOLNAME="Gitx"
RESULTS_PATH="$PWD/${TOOLNAME// /_}_results.txt"
CREDENTIALS_FILE="$PWD/git_credentials.json"

# ────────────────────────────── FUNCTIONS ──────────────────────────────
get_timestamp() { echo -e "${YELLOW}$(date '+%Y-%m-%d:%H:%M:%S:%Z')${RESET}"; }

pause() { read -rp "$(printf "${GREEN}[${TOOLNAME}]::[Next]:${RESET} Press Enter to continue ${YELLOW}(or Ctrl+C to exit)${RESET}\n ")" _; }

load_credentials() {
    if [[ -f "$CREDENTIALS_FILE" ]]; then
        GITHUB_USERNAME=$(jq -r '.username' "$CREDENTIALS_FILE")
        GITHUB_TOKEN=$(jq -r '.token' "$CREDENTIALS_FILE")
    else
        GITHUB_USERNAME=""
        GITHUB_TOKEN=""
    fi
}

check_dependencies() {
    echo -e "\n${CYAN}[?]::[Checking Dependencies]${RESET}\n"
    DEPS=("git" "jq")
    for dep in "${DEPS[@]}"; do
        if ! command -v "$dep" &>/dev/null; then
            echo -e "${RED}[!]::[$dep] Not Found — Installing...${RESET}\n"
            sudo apt install -y "$dep" &>/dev/null && \
            echo -e "${GREEN}[✔]::[$dep] Installed${RESET}" || \
            echo -e "${RED}[✖]::[$dep] Installation Failed${RESET}"
        else
            echo -e "${GREEN}[✔]::[$dep] Found${RESET}\n"
        fi
    done
    echo ""
}

add_credentials() {
    echo -e "\n${YELLOW}[${TOOLNAME}]::[Add Credentials]${RESET}\n"
    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[GitHub Username]:${RESET} )" user
    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[GitHub Token]:${RESET} )" token
    jq -n --arg user "$user" --arg tok "$token" '{username: $user, token: $tok}' > "$CREDENTIALS_FILE"
    echo -e "${GREEN}[✔]::[Credentials Saved]:${RESET} ${CYAN}$CREDENTIALS_FILE${RESET}\n"
    pause
}

init_and_push() {
    load_credentials
    if [[ -z "$GITHUB_USERNAME" || -z "$GITHUB_TOKEN" ]]; then
        echo -e "${RED}[!]::[Missing GitHub credentials. Please add credentials first.]${RESET}\n"
        pause
        return
    fi

    echo -e "${YELLOW}[${TOOLNAME}]::[Create New Repo]${RESET}\n"
    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[Enter path to your Repo]:${RESET} )" folder
    mkdir -p "$folder"
    cd "$folder" || return

    echo -e "\n${YELLOW}[+]::[Initializing Repo]${RESET}\n"
    git init &>/dev/null
    git add . &>/dev/null

    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[Enter Commit Description]:${RESET} )\n" commit_msg
    git commit -m "$commit_msg" &>/dev/null

    echo -e "\n${CYAN}[Instructions]${RESET}\n"
    echo -e "${YELLOW}1. Go to https://github.com/new and create a new repository.${RESET}"
    echo -e "${YELLOW}2. Copy its HTTPS URL and paste it below.${RESET}\n"

    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[Paste Repo Link]:${RESET} )" remote_url
    token_url=$(echo "$remote_url" | sed "s#https://#https://$GITHUB_USERNAME:$GITHUB_TOKEN@#")

    echo -e "\n${YELLOW}[+]::[Configuring Remote + Pushing]${RESET}"
    git branch -M main &>/dev/null
    git remote add origin "$token_url" &>/dev/null
    git pull origin main --rebase &>/dev/null || true
    git push -u origin main --force &>/dev/null

    echo -e "\n${GREEN}[✔]::[Repository Created & Pushed Successfully]${RESET}\n"
    pause
}

clone_repo() {
    echo -e "\n${YELLOW}[${TOOLNAME}]::[Clone Repo]${RESET}\n"
    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[Enter Repo URL]:${RESET} )" url
    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[Destination Folder]:${RESET} )" folder
    git clone "$url" "$folder" &>/dev/null && \
    echo -e "${GREEN}[✔]::[Repo Cloned Successfully]${RESET}\n" || \
    echo -e "${RED}[✖]::[Clone Failed]${RESET}\n"
    pause
}

repo_status() {
    echo -e "\n${YELLOW}[${TOOLNAME}]::[Repo Status]${RESET}\n"
    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[Enter Repo URL]:${RESET} )" repo_url
    temp_folder=$(mktemp -d)
    git clone --quiet "$repo_url" "$temp_folder" &>/dev/null || {
        echo -e "\n${RED}[✖]::[Failed to Clone Repo for Status Check]${RESET}\n"
        pause
        return
    }

    cd "$temp_folder" || return
    echo -e "${CYAN}[Branches]${RESET}"
    git branch -a
    echo -e "\n${CYAN}[Latest Commit]${RESET}"
    git log -1 --pretty=format:"%h - %s (%ci) by %an"
    echo -e "\n${GREEN}[✔]::[Repo Status Retrieved Successfully]${RESET}\n"
    cd - &>/dev/null
    rm -rf "$temp_folder"
    pause
}

pull_repo() {
    load_credentials
    if [[ -z "$GITHUB_USERNAME" || -z "$GITHUB_TOKEN" ]]; then
        echo -e "\n${RED}[!]::[Missing GitHub credentials. Please add credentials first.]${RESET}\n"
        pause
        return
    fi

    echo -e "\n${YELLOW}[${TOOLNAME}]::[Pull Repo]${RESET}\n"
    read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[Enter Repo URL]:${RESET} )" repo_url
    temp_folder=$(mktemp -d)
    token_url=$(echo "$repo_url" | sed "s#https://#https://$GITHUB_USERNAME:$GITHUB_TOKEN@#")
    git clone --quiet "$token_url" "$temp_folder" &>/dev/null
    cd "$temp_folder" || return
    git pull &>/dev/null
    cd - &>/dev/null
    rm -rf "$temp_folder"
    echo -e "\n${GREEN}[✔]::[Repo Pulled Successfully]${RESET}\n"
    pause
}

main_menu() {
    check_dependencies
    clear
    banner
    echo -e "\n${CYAN}[=]::[${TOOLNAME} Started]${RESET}"

    while true; do
        NOW=$(get_timestamp)
        echo -e "\n${YELLOW}[${TOOLNAME}]::${NOW}:[EAT]${RESET}\n"
        echo -e "${BLUE}     [ MAIN MENU ]${RESET}\n"
        echo -e "${YELLOW}     [1] Create + Push Repo${RESET}"
        echo -e "${YELLOW}     [2] Clone   Repository${RESET}"
        echo -e "${YELLOW}     [3] Repository  Status${RESET}"
        echo -e "${YELLOW}     [4] Pull    Repository${RESET}"
        echo -e "${YELLOW}     [5] Add    Credentials${RESET}"
        echo -e "${YELLOW}     [6] Exit${RESET}\n"
        read -rp "$(echo -e ${BLUE}[${TOOLNAME}]::[SELECT OPTION]:${RESET} )" choice

        case $choice in
            1) init_and_push ;;
            2) clone_repo ;;
            3) repo_status ;;
            4) pull_repo ;;
            5) add_credentials ;;
            6)
                echo -e "\n${RED}[#]::[${TOOLNAME} Exiting...]${RESET}"
                echo -e "${YELLOW}[${TOOLNAME}]::${NOW}:[EAT]${RESET}"
                echo -e "${RED}[${TOOLNAME}]:: Bye !!${RESET}"
                exit 0 ;;
            *) echo -e "${RED}[!]::[Invalid Option]${RESET}" ;;
        esac
    done
}

main_menu
