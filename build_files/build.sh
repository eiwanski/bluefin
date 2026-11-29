#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
# cp -avf "/ctx/system_files"/. /
### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# this installs a package from fedora repos
dnf5 install -y \
    byobu \
    keychain \
    wireshark \
    wireshark-cli

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File
# systemctl enable podman.socket

# Install globalprotect-openconnect
curl -s -o /tmp/globalprotect-openconnect-latest.x86_64.rpm -L $(curl -s https://api.github.com/repos/yuezk/GlobalProtect-openconnect/releases/latest | jq -r '.assets[] | select(.name | contains ("x86_64.rpm")) | .browser_download_url' | head -n 1)
### WORKAROUND for unsigned local packages, revert after package install.
### Fedora 45 (rpm 6) enforces GPG signature verification for local RPMs by default (%_pkgverify_level all).
### see the following for more details
### https://fedoraproject.org/wiki/Changes/Enforcing_signature_checking_by_default
### https://github.com/rpm-software-management/dnf5/issues/3042
sed -i '$a localpkg_gpgcheck=0' /etc/dnf/dnf.conf
dnf5 install -y \
    /tmp/globalprotect-openconnect-latest.x86_64.rpm
rm -r -f /tmp/globalprotect-openconnect-latest.x86_64.rpm
### WORKAROUND remove allowing unsigned local packages
sed -i '/^localpkg_gpgcheck=/d' /etc/dnf/dnf.conf
