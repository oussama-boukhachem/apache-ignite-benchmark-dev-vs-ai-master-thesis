#!/bin/bash

# Server environment setup script for Ubuntu 24.04
# Installs Java 8, Maven 3.6.x, and prepares system for benchmarking

set -e

echo "=========================================="
echo "Setting up Benchmark Server Environment"
echo "=========================================="
echo ""

# Update system
echo "Step 1: Updating system packages..."
sudo apt update
sudo apt upgrade -y

# Install Java 8
echo ""
echo "Step 2: Installing OpenJDK 8..."
sudo apt install -y openjdk-8-jdk openjdk-8-jdk-headless

# Set Java 8 as default
echo ""
echo "Step 3: Setting Java 8 as default..."
sudo update-alternatives --set java /usr/lib/jvm/java-8-openjdk-amd64/jre/bin/java
sudo update-alternatives --set javac /usr/lib/jvm/java-8-openjdk-amd64/bin/javac

# Install Maven
echo ""
echo "Step 4: Installing Maven 3.6.x..."
sudo apt install -y maven

# Install Git (if not already installed)
echo ""
echo "Step 5: Installing Git..."
sudo apt install -y git

# Install useful tools
echo ""
echo "Step 6: Installing development tools..."
sudo apt install -y build-essential htop tree curl wget

# Verify installations
echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "Verifying installations:"
java -version
echo ""
javac -version
echo ""
mvn -version
echo ""
git --version
echo ""

# Display system info
echo "=========================================="
echo "System Information:"
echo "=========================================="
echo "CPU:"
lscpu | grep "Model name"
echo ""
echo "RAM:"
free -h
echo ""
echo "Disk:"
df -h / | tail -1
echo ""

echo "=========================================="
echo "Server is ready for benchmarking!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "  1. Clone your repository"
echo "  2. Run: ./run_all_regression_tests.sh"
echo "  3. Run: ./run_all_no_regression_tests.sh"
