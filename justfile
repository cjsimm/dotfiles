ZSHRC_FILE := home_dir() + "/.zshrc"

import 'installation/macos.just'
import 'installation/debian.just'
import 'installation/shell.just'
import 'installation/misc.just'
import 'installation/python.just'
import 'installation/agents.just'
import 'misc/utils.just'
import 'misc/formatting.just'

[default]
_default:
    @just --list

# Placeholder backup task
backup:
    @echo 'Backup the installation'

# Setup a full developer environment from base for an automatically detected target platform
setup-dev:
    #!/usr/bin/env sh
    just divider "Initial Setup"
    echo "Enter hostname for the system:"
    read hostname
    just symlink-config -f
    just divider "Installing packages, toolchains, and applications"
    just installation
    just divider "System Setting Configuration"
    just change-hostname "$hostname"
    just install-alacritty-themes
    just divider "Agentic Workflow Setup"
    just setup-agent-workflows
    just divider "Setup Complete!"
    echo "call the `ssh-keygen` command to gen keys for ssh connections!" 

# Install packages, toolchains, and applications for development
installation: _install configure-zshrc-file install-globals install-codex-acp install-pypi
