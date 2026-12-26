#!/bin/bash

set -e

# Run with: sudo bash JavaAppShellScript.sh
if [ "$EUID" -ne 0 ]; then
  echo "Run this script with sudo"; exit 1
fi

# WSL needs systemd running for systemctl to work
if [ ! -d /run/systemd/system ]; then
  echo "systemd is not running in this WSL distro."
  echo "Add this to /etc/wsl.conf:"
  echo "    [boot]"
  echo "    systemd=true"
  echo "Then run 'wsl --shutdown' in Windows PowerShell and reopen Fedora."
  exit 1
fi

echo "===== Updating system packages ====="
dnf update -y

echo "===== Installing Java , Git ====="
dnf install -y curl fontconfig git java-25-openjdk-devel

echo "===== Verifying Java installation ===="
java --version

echo "===== Installing Maven ===="
dnf install -y maven-openjdk21 || dnf install -y maven

echo "===== Installing Docker ( Skipped if already available ) ====="
if ! command -v docker >/dev/null 2>&1; then
  dnf install -y moby-engine || echo "WARNING: could not install Docker; install it manually if you need it."
  systemctl enable --now docker || true
fi


echo "===== Adding jenkins repository ====="
curl -fsSL -o /etc/yum.repos.d/jenkins.repo \
https://pkg.jenkins.io/rpm-stable/jenkins.repo


echo "===== Importing Jenkins GPG key ====="
rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key


echo "===== Installing jenkins ====="
dnf install -y jenkins
systemctl daemon-reload

echo "===== Configuring Jenkins Docker access ====="

if [[ "${ENABLE_JENKINS_DOCKER:-false}" == "true" ]]; then
    if ! command -v docker >/dev/null 2>&1; then
        echo "ERROR: Docker is not installed."
        exit 1
    fi

    getent group docker >/dev/null || groupadd docker
    usermod -aG docker jenkins

    echo "Jenkins added to the Docker group."
    echo "WARNING: Docker group membership provides powerful privileges."
else
    echo "Skipping automatic Docker group membership."
    echo "Enable it only if trusted Jenkins jobs require Docker."
fi

echo "===== Enabling and starting jenkins service ====="
systemctl  enable jenkins
systemctl start jenkins

echo "===== Jenkins firewall configuration ====="

if [[ "${OPEN_JENKINS_FIREWALL_PORT:-false}" == "true" ]]; then
    if command -v firewall-cmd >/dev/null 2>&1 && systemctl is-active --quiet firewalld; then
        firewall-cmd --permanent --add-port=8080/tcp
        firewall-cmd --reload
        echo "Jenkins port 8080 allowed through firewalld."
    else
        echo "WARNING: firewalld is unavailable or inactive."
    fi
else
    echo "Skipping automatic firewall modification."
    echo "Jenkins is intended for local testing."
fi

echo "===== Verifying installed tools ====="
java --version || true
git --version || true
mvn --version || true

echo "===== Checking Jenkins initial admin setup ====="

PASSWORD_FILE="/var/lib/jenkins/secrets/initialAdminPassword"

for _ in {1..40}; do
    if [[ -s "$PASSWORD_FILE" ]]; then
        break
    fi
    sleep 3
done

if [[ -s "$PASSWORD_FILE" ]]; then
    echo "Jenkins initial admin password file is ready."
    echo "To retrieve it locally, run:"
    echo "sudo cat $PASSWORD_FILE"
else
    echo "ERROR: Jenkins initial admin password file was not created."
    echo "Check Jenkins logs: sudo journalctl -u jenkins -e"
    exit 1
fi



echo "===== Installation Complete ====="
echo " Access jenkins at:"
echo "        http://localhost:8080"
