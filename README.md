![banner](banner.png)

# 🧠 Gitx — Automated GitOps CLI

**Version:** 2.1  
**Author:** Funbinet  
**License:** MIT  
**Language:** Bash  
**Dependencies:** `git`, `jq`  
**Platform:** Linux (tested on Kali, Ubuntu, Debian-based systems)

---

## 🔥 Overview

**Gitx** is a **command-line Git automation suite** that brings speed, precision, and polish to GitHub repository management.  
It eliminates repetitive manual steps by providing a **fully interactive interface** for initializing, cloning, pushing, pulling, and inspecting GitHub repositories — all while maintaining a local credential store for secure token usage.

Built for developers, pentesters, and automation geeks who want **maximum control with zero friction**.

---

## ✨ Features

| Feature | Description |
|----------|-------------|
| 🧩 **Smart Credential Store** | Securely saves GitHub username and tokens using JSON. |
| 🚀 **One-Line Repo Creation** | Initialize, commit, and push in a single guided flow. |
| 🔄 **Automated Repo Pulls** | Fetch and update repositories with credentials automatically. |
| 📦 **Clone Management** | Clone any repo to a specified directory in seconds. |
| 📊 **Status Inspection** | View branches, last commit, and metadata of remote repositories. |
| 🧰 **Dependency Auto-Installer** | Automatically checks and installs required dependencies. |
| 💾 **Timestamped Actions** | All actions are time-stamped for audit and clarity. |
| 🎨 **Colorized CLI Output** | Beautiful, easy-to-read terminal output. |

---

## ⚙️ Installation

```bash
git clone https://github.com/funbinet/Gitx.git
cd Gitx
chmod +x gitx.sh
```

### Optional: Add as Global Command
To make it system-wide:

```bash
sudo mv gitx.sh /usr/local/bin/gitx
sudo chmod +x /usr/local/bin/gitx
```

Now you can invoke Gitx from anywhere:

```bash
gitx
```

---

## 🚦 Usage

### 1. Launch Gitx
```bash
bash gitx.sh
```

### 2. Main Menu
You’ll see:
```
[1] Create + Push Repo
[2] Clone Repository
[3] Repository Status
[4] Pull Repository
[5] Add Credentials
[6] Exit
```

### 3. Add Credentials (First-Time Only)
Store your GitHub username and token:
```
[Gitx]::[Add Credentials]
GitHub Username: your_username
GitHub Token: your_token
```
Credentials are saved in:
```
~/Gitx/git_credentials.json
```

---

## 🧩 Commands Breakdown

### 🏗️ Create & Push Repo
```bash
# Interactive flow:
# 1. Specify repo path
# 2. Add commit message
# 3. Provide GitHub repo link
```
Automatically configures remote, rebases, and pushes using stored credentials.

---

### 🧬 Clone Repository
```bash
# Quickly clone any repo to your desired folder
gitx → Option 2
```

---

### 📊 Check Repository Status
Displays:
- Available branches  
- Latest commit hash, message, date, and author

---

### 🔁 Pull Repository
Pulls latest changes securely using stored credentials.

---

## 🧠 Example Workflow

```bash
bash gitx.sh
# → Add credentials
# → Create new repo
# → Initialize + Push
# → Check status
# → Pull when needed
```

Everything happens **without typing a single git command manually**.

---

## 🧰 Dependencies

Gitx automatically checks and installs these tools if missing:
- `git`
- `jq`

Manual install (if preferred):
```bash
sudo apt update && sudo apt install git jq -y
```

---

## 🔒 Security

- Tokens are stored **locally only** (`git_credentials.json`).
- Credentials never leave your machine unless you explicitly push them.
- Recommended to use **fine-grained personal access tokens** with repo-level permissions only.

**GitHub Token Creation:**  
🔗 [https://github.com/settings/tokens](https://github.com/settings/tokens)

---

## 🧾 License

MIT License © 2025 **Funbinet**

---

## 💬 Credits

Crafted with ⚙️ precision, 💻 discipline, and 🧠 obsession by **Funbinet**  
_"Automation is not luxury — it’s survival."_

---


## 🧠 Repo Badge Template

```markdown
![Gitx](https://img.shields.io/badge/Gitx-Bash_Automation-blue?style=for-the-badge&logo=gnu-bash)
![Version](https://img.shields.io/badge/Version-2.1-yellow?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)
```
 [Instagram] [whatsapp] [facebook] [twitter] [Telegram] [DONATE] [Bitcoin] 
