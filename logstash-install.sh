#!/bin/bash

################################################################################
#                                                                              #
#                  🎯 LOGSTASH OFFICIAL INSTALLER SCRIPT 🎯                   #
#                                                                              #
#  Automatic detection, installation, and startup of Logstash (Elastic Stack) #
#  Based on official Elastic documentation                                    #
#  Supported: Ubuntu, Debian, CentOS, RHEL, Fedora                            #
#                                                                              #
################################################################################

set -e
set -o pipefail

# ============================================================================
#                              COLOR DEFINITIONS
# ============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
GRAY='\033[0;90m'
NC='\033[0m'

BOLD='\033[1m'
SUCCESS='✅'
ERROR='❌'
WARNING='⚠️ '
INFO='ℹ️ '
ROCKET='🚀'
HEART='❤️ '

# ============================================================================
#                           UTILITY FUNCTIONS
# ============================================================================

print_header() {
    clear
    echo -e "${CYAN}${BOLD}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                                                                ║"
    echo "║             ${ROCKET} LOGSTASH OFFICIAL INSTALLER ${ROCKET}               ║"
    echo "║                                                                ║"
    echo "║        Elastic Stack Data Pipeline - v9.x (Latest)             ║"
    echo "║                                                                ║"
    echo "║              Made with ${HEART} for DevOps Engineers               ║"
    echo "║                                                                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}\n"
}

print_success() {
    echo -e "${GREEN}${BOLD}${SUCCESS}  $1${NC}"
}

print_error() {
    echo -e "${RED}${BOLD}${ERROR}  $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}${BOLD}${WARNING} $1${NC}"
}

print_info() {
    echo -e "${CYAN}${BOLD}${INFO} $1${NC}"
}

print_divider() {
    echo -e "${GRAY}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_box() {
    local text="$1"
    local width=${#text}
    echo -e "${BLUE}┌$(printf '─%.0s' {1..$((width+2))})┐${NC}"
    echo -e "${BLUE}│${NC} ${BOLD}$text${NC} ${BLUE}│${NC}"
    echo -e "${BLUE}└$(printf '─%.0s' {1..$((width+2))})┘${NC}"
}

handle_error() {
    local line_no=$1
    echo ""
    print_divider
    print_error "Installation failed at line $line_no"
    print_info "Please check the error messages above"
    echo ""
    print_divider
    exit 1
}

trap 'handle_error $LINENO' ERR

# ============================================================================
#                            DETECTION FUNCTIONS
# ============================================================================

detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if [ -f /etc/os-release ]; then
            . /etc/os-release
            OS=$ID
            OS_VERSION=$VERSION_ID
            OS_NAME=$PRETTY_NAME
            VERSION_CODENAME=${VERSION_CODENAME:-unknown}
        elif [ -f /etc/lsb-release ]; then
            . /etc/lsb-release
            OS=$(echo $DISTRIB_ID | tr '[:upper:]' '[:lower:]')
            OS_VERSION=$DISTRIB_RELEASE
            OS_NAME="$DISTRIB_ID $DISTRIB_RELEASE"
            VERSION_CODENAME=$(lsb_release -cs 2>/dev/null)
        else
            OS="linux"
            OS_VERSION="unknown"
            OS_NAME="Linux (Unknown)"
            VERSION_CODENAME="unknown"
        fi
    else
        OS="unsupported"
        OS_VERSION="unknown"
        OS_NAME="$OSTYPE"
        VERSION_CODENAME=""
    fi
}

# ============================================================================
#                          INSTALLATION FUNCTIONS
# ============================================================================

install_ubuntu_debian() {
    print_divider
    print_box "Installing Logstash on Ubuntu/Debian"
    print_divider
    echo ""
    
    print_info "Detected: $OS $OS_VERSION ($VERSION_CODENAME)"
    echo ""
    
    print_info "Step 1/6: Installing dependencies..."
    echo ""
    
    sudo apt-get update -qq
    
    DEPS="apt-transport-https curl wget gnupg"
    sudo apt-get install -y $DEPS
    print_success "Dependencies installed"
    
    echo ""
    print_info "Step 2/6: Adding Elasticsearch GPG key..."
    
    # Add GPG key with proper signed keyring
    wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | sudo gpg --dearmor -o /usr/share/keyrings/elastic-keyring.gpg
    print_success "Elasticsearch GPG key added"
    
    echo ""
    print_info "Step 3/6: Adding Elastic repository..."
    
    # Add CORRECT Elastic repository for Logstash (NOT Treasure Data)
    REPO_FILE="/etc/apt/sources.list.d/elastic-9.x.list"
    echo "deb [signed-by=/usr/share/keyrings/elastic-keyring.gpg] https://artifacts.elastic.co/packages/9.x/apt stable main" | sudo tee $REPO_FILE > /dev/null
    print_success "Elastic repository added"
    
    echo ""
    print_info "Step 4/6: Updating package manager..."
    
    sudo apt-get update -qq
    print_success "Package manager updated"
    
    echo ""
    print_info "Step 5/6: Installing Java..."
    
    if command -v java &> /dev/null; then
        print_success "Java already installed"
    else
        print_info "Installing OpenJDK..."
        sudo apt-get install -y default-jre
        print_success "OpenJDK installed"
    fi
    
    echo ""
    print_info "Step 6/6: Installing Logstash..."
    
    sudo apt-get install -y logstash
    print_success "Logstash installed successfully"
    
    echo ""
}

install_centos_rhel() {
    print_divider
    print_box "Installing Logstash on CentOS/RHEL/Fedora"
    print_divider
    echo ""
    
    print_info "Detected: $OS $OS_VERSION"
    echo ""
    
    print_info "Step 1/6: Installing dependencies..."
    echo ""
    
    DEPS="curl wget gnupg"
    sudo yum install -y $DEPS
    print_success "Dependencies installed"
    
    echo ""
    print_info "Step 2/6: Adding Elasticsearch GPG key..."
    
    sudo rpm --import https://artifacts.elastic.co/GPG-KEY-elasticsearch
    print_success "Elasticsearch GPG key imported"
    
    echo ""
    print_info "Step 3/6: Adding Elastic repository..."
    
    REPO_FILE="/etc/yum.repos.d/logstash-9.x.repo"
    
    sudo tee $REPO_FILE > /dev/null <<'EOF'
[logstash-9.x]
name=Elastic repository for 9.x packages
baseurl=https://artifacts.elastic.co/packages/9.x/yum
gpgcheck=1
gpgkey=https://artifacts.elastic.co/GPG-KEY-elasticsearch
enabled=1
autorefresh=1
type=rpm-md
EOF
    
    print_success "Elastic repository added"
    
    echo ""
    print_info "Step 4/6: Updating package manager..."
    
    sudo yum makecache
    print_success "Package cache updated"
    
    echo ""
    print_info "Step 5/6: Installing Java..."
    
    if command -v java &> /dev/null; then
        print_success "Java already installed"
    else
        print_info "Installing OpenJDK..."
        sudo yum install -y java-17-openjdk
        print_success "OpenJDK installed"
    fi
    
    echo ""
    print_info "Step 6/6: Installing Logstash..."
    
    sudo yum install -y logstash
    print_success "Logstash installed successfully"
    
    echo ""
}

install_unsupported() {
    print_divider
    print_box "Unsupported Operating System"
    print_divider
    echo ""
    
    print_error "$OS_NAME is not officially supported"
    echo ""
    echo -e "${CYAN}${BOLD}Supported Operating Systems:${NC}"
    echo "  • Ubuntu (18.04, 20.04, 22.04, 24.04)"
    echo "  • Debian (10, 11, 12)"
    echo "  • CentOS (7, 8)"
    echo "  • RHEL (7, 8, 9)"
    echo "  • Fedora (38, 39, 40)"
    echo ""
    exit 1
}

# ============================================================================
#                           SERVICE MANAGEMENT
# ============================================================================

start_service() {
    print_divider
    print_box "Starting Logstash Service"
    print_divider
    echo ""
    
    if command -v systemctl &> /dev/null; then
        print_info "Enabling Logstash on boot..."
        sudo systemctl enable logstash
        print_success "Logstash enabled on boot"
        
        echo ""
        print_info "Starting Logstash service..."
        sudo systemctl start logstash
        print_success "Logstash service started"
        
        sleep 3
    else
        print_error "systemctl not found"
        exit 1
    fi
    
    echo ""
}

# ============================================================================
#                           STATUS & VERIFICATION
# ============================================================================

check_status() {
    print_divider
    print_box "Service Status & Verification"
    print_divider
    echo ""
    
    if command -v systemctl &> /dev/null; then
        print_info "Checking Logstash service status..."
        echo ""
        
        if sudo systemctl is-active --quiet logstash; then
            print_success "Logstash service is RUNNING ✓"
            echo ""
            
            echo -e "${CYAN}${BOLD}Service Details:${NC}"
            sudo systemctl status logstash --no-pager 2>/dev/null | grep -E "Loaded|Active|Main PID" | sed 's/^/  /'
        else
            print_warning "Logstash service may need time to start"
            echo ""
            sudo systemctl status logstash --no-pager 2>/dev/null | tail -3 | sed 's/^/  /'
        fi
    fi
    
    echo ""
    print_info "Checking Logstash version..."
    echo ""
    
    if [ -f /usr/share/logstash/bin/logstash ]; then
        echo -e "${CYAN}Version:${NC}"
        /usr/share/logstash/bin/logstash --version 2>/dev/null | sed 's/^/  /'
    else
        print_warning "logstash binary not found"
    fi
    
    echo ""
    
    print_info "Checking Java installation..."
    echo ""
    
    if command -v java &> /dev/null; then
        echo -e "${CYAN}Java Version:${NC}"
        java -version 2>&1 | head -3 | sed 's/^/  /'
    else
        print_error "Java not found"
    fi
    
    echo ""
}

# ============================================================================
#                        CONFIGURATION INFO
# ============================================================================

show_config_info() {
    print_divider
    print_box "Configuration & Setup"
    print_divider
    echo ""
    
    echo -e "${CYAN}${BOLD}Configuration Files:${NC}"
    echo "  Main config: /etc/logstash/logstash.yml"
    echo "  Pipeline configs: /etc/logstash/conf.d/*.conf"
    echo ""
    
    echo -e "${CYAN}${BOLD}Log Files:${NC}"
    echo "  Main log: /var/log/logstash/logstash-plain.log"
    echo "  Slow log: /var/log/logstash/logstash-slowlog-plain.log"
    echo ""
    
    echo -e "${CYAN}${BOLD}Useful Commands:${NC}"
    echo "  View logs:           sudo tail -f /var/log/logstash/logstash-plain.log"
    echo "  Service status:      sudo systemctl status logstash"
    echo "  Restart service:     sudo systemctl restart logstash"
    echo "  Stop service:        sudo systemctl stop logstash"
    echo "  Edit main config:    sudo nano /etc/logstash/logstash.yml"
    echo "  Create pipeline:     sudo nano /etc/logstash/conf.d/pipeline.conf"
    echo "  Test config:         sudo -u logstash /usr/share/logstash/bin/logstash -f /etc/logstash/conf.d/pipeline.conf --dry-run"
    echo ""
}

# ============================================================================
#                              MAIN LOGIC
# ============================================================================

check_privileges() {
    if [[ $EUID -ne 0 ]]; then
        print_header
        print_error "This script requires elevated privileges (sudo)"
        echo ""
        print_info "Run: sudo $0"
        echo ""
        exit 1
    fi
}

main() {
    print_header
    
    print_info "Detecting OS and version..."
    sleep 1
    detect_os
    
    echo ""
    print_success "Detected: ${BOLD}${OS_NAME}${NC}"
    sleep 2
    echo ""
    
    case "$OS" in
        ubuntu|debian)
            install_ubuntu_debian
            start_service
            check_status
            ;;
        centos|rhel|fedora)
            install_centos_rhel
            start_service
            check_status
            ;;
        *)
            install_unsupported
            ;;
    esac
    
    show_config_info
    
    echo ""
    print_divider
    echo -e "${GREEN}${BOLD}${ROCKET} INSTALLATION COMPLETED SUCCESSFULLY! ${ROCKET}${NC}"
    print_divider
    echo ""
    echo -e "${MAGENTA}${BOLD}Next Steps:${NC}"
    echo ""
    echo "  1️⃣  Create your first pipeline:"
    echo "     sudo nano /etc/logstash/conf.d/pipeline.conf"
    echo ""
    echo "  2️⃣  Restart Logstash:"
    echo "     sudo systemctl restart logstash"
    echo ""
    echo "  3️⃣  Monitor logs:"
    echo "     sudo tail -f /var/log/logstash/logstash-plain.log"
    echo ""
    echo "  4️⃣  Documentation:"
    echo "     https://www.elastic.co/guide/en/logstash/current/"
    echo ""
    print_divider
    echo ""
}

# ============================================================================
#                            SCRIPT EXECUTION
# ============================================================================

check_privileges
main

