# Java & Jenkins Installation Automation

A Bash-based Linux automation project that automates the installation and initial configuration of Java, Git, Maven, Docker and Jenkins on Fedora Linux.

Developed and tested in Fedora Linux 44 running under WSL2 with systemd enabled.

## Project Overview

This project contains an installation script:

`JavaAppShellScript.sh`

The script automates several Linux administration and DevOps setup tasks.

### Features

**1. System validation**
- Checks whether the script is running with root privileges.
- Verifies that systemd is available before performing service operations.
- Provides instructions for enabling systemd in WSL when unavailable.

**2. System package updates**
- Updates Fedora packages using DNF.

**3. Java and development tools**
- Installs Java OpenJDK 25 development tools.
- Installs Git, curl and fontconfig.
- Verifies Java and Git versions.

**4. Maven installation**
- Attempts to install `maven-openjdk21`.
- Falls back to the standard `maven` package when the first package is unavailable.
- Displays the installed Maven version.

**5. Docker setup**
- Attempts to install Docker using the Fedora `moby-engine` package if Docker is not already available.
- Attempts to enable and start the Docker service.

**6. Jenkins installation**
- Adds the official Jenkins stable RPM repository.
- Imports the Jenkins 2026 signing key.
- Installs Jenkins through DNF.
- Reloads systemd and enables and starts the Jenkins service.

**7. Optional Jenkins Docker integration**

By default, Jenkins is not added to the Docker group.

Docker group membership can be explicitly enabled using:

```bash
sudo env ENABLE_JENKINS_DOCKER=true bash JavaAppShellScript.sh
```

Warning: Docker group membership grants highly privileged access to the Linux host. Enable this feature only when required by trusted Jenkins jobs.

**8. Optional firewall configuration**

By default, the installer does not modify firewall rules.

To explicitly allow TCP port 8080 through firewalld:

```bash
sudo env OPEN_JENKINS_FIREWALL_PORT=true bash JavaAppShellScript.sh
```

This creates a permanent firewall rule in the default zone when firewalld is active. It does not restrict access to localhost.

**9. Jenkins initial administrator setup**

- Waits for the initial administrator password file.
- Checks whether the file exists and is non-empty.
- Does not automatically print the password.
- Provides a command to retrieve it locally.

Password retrieval:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Keep this password private.

## Requirements

- Fedora Linux 44 or a compatible Fedora installation.
- Bash.
- Root privileges or sudo access.
- DNF package manager.
- systemd enabled and running.
- Internet connectivity.
- Optional: firewalld and Docker support.

## Installation and Usage

Clone the repository and enter the project directory.

Make the script executable:

```bash
chmod +x JavaAppShellScript.sh
```

Check Bash syntax:

```bash
bash -n JavaAppShellScript.sh
```

Analyze the script with ShellCheck:

```bash
shellcheck JavaAppShellScript.sh
```

Run the installer with default security settings:

```bash
sudo bash JavaAppShellScript.sh
```

After installation, Jenkins is intended to be accessible locally at:

```text
http://localhost:8080
```

Check the Jenkins service:

```bash
sudo systemctl status jenkins --no-pager
```

Check the installed tools:

```bash
java --version
git --version
mvn --version
```

## Security Considerations

- The installer requires root privileges and makes system-wide changes.
- Review the script before running it on another computer.
- Jenkins should not be exposed publicly without appropriate security controls.
- Docker group membership can effectively grant root-level host access.
- Port 8080 should only be opened when required.
- Never publish Jenkins administrator passwords, private keys or access tokens.
- Use trusted Jenkins jobs and secure administrative credentials.

## Environment and Limitations

This project was developed and tested in Fedora Linux 44 under WSL2 with systemd enabled.

WSL2 differs from a full Linux server environment. Docker daemon availability, service management and networking may depend on the WSL configuration.

A full Linux virtual machine or dedicated Linux server is recommended for additional deployment testing.

## Learning Outcomes

This project demonstrates practical experience with:

- Bash scripting and automation.
- Linux root privileges and system validation.
- Fedora package management using DNF.
- Java and Maven installation.
- Git configuration and version control.
- Docker installation and permission management.
- Jenkins installation and service management.
- systemd operations.
- Firewalld configuration.
- Basic DevOps and CI/CD environment preparation.

## Project Purpose

This project was developed as a hands-on Linux and shell scripting learning exercise, demonstrating how repetitive development environment setup tasks can be automated using Bash.
