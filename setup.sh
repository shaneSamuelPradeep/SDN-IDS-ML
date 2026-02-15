#!/bin/bash

# SDN-ML-Security Setup Script
# This script installs all required dependencies

set -e

echo "===================================="
echo "SDN-ML-Security Setup"
echo "===================================="
echo ""

# Check if running as root for system packages
if [ "$EUID" -ne 0 ]; then 
    echo "Please run with sudo for system package installation"
    echo "Usage: sudo ./setup.sh"
    exit 1
fi

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "Cannot detect OS. Please install dependencies manually."
    exit 1
fi

echo "Detected OS: $OS"
echo ""

# Update package lists
echo "[1/6] Updating package lists..."
if [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ] || [ "$OS" = "kali" ]; then
    apt-get update -qq
else
    echo "Unsupported OS. Please install dependencies manually."
    exit 1
fi

# Install system dependencies
echo "[2/6] Installing system dependencies..."
apt-get install -y \
    python3 \
    python3-pip \
    python3-dev \
    mininet \
    openvswitch-switch \
    openvswitch-common \
    suricata \
    git \
    curl \
    jq \
    > /dev/null 2>&1

echo "  ✓ System packages installed"

# Install Python dependencies
echo "[3/6] Installing Python dependencies..."
pip3 install -r requirements.txt --quiet
echo "  ✓ Core Python packages installed"

# Install ML dependencies
echo "[4/6] Installing ML dependencies..."
pip3 install -r ml/requirements.txt --quiet
echo "  ✓ ML packages installed"

# Create necessary directories
echo "[5/6] Creating required directories..."
mkdir -p /tmp/sdn-ml-security
mkdir -p ml/models/trained
mkdir -p ml/data/datasets
echo "  ✓ Directories created"

# Make scripts executable
echo "[6/6] Setting script permissions..."
chmod +x scripts/*.sh
echo "  ✓ Scripts are now executable"

echo ""
echo "===================================="
echo "Setup Complete!"
echo "===================================="
echo ""
echo "Next steps:"
echo "1. Review configuration in config/"
echo "2. Train ML models (optional):"
echo "   python3 ml/training/train_anomaly.py"
echo "   python3 ml/training/train_classifier.py"
echo "3. Start the system:"
echo "   Terminal 1: ./scripts/start_controller.sh"
echo "   Terminal 2: sudo ./scripts/start_topology.sh"
echo "   Terminal 3: ./scripts/start_suricata.sh"
echo "4. Test with: ./scripts/test_attacks.sh"
echo ""
echo "For more information, see README.md"
echo ""
