#######################################
# Ubuntu 26.04 LTS (GNOME), arm64 and amd64
#
#######################################


#######################################
# REMOVE FIREFOX
#######################################

sudo snap remove firefox; sudo apt purge -y firefox


#######################################
# REMOVE UBUNTU INSIGHTS + UBUNTU REPORT
#######################################

sudo apt purge -y ubuntu-insights ubuntu-report


#######################################
# SYSTEM UPDATE
#######################################

sudo apt update \
  && sudo apt upgrade -y


#######################################
# CURL, UNZIP, ZIP, GNUPG
#######################################

sudo apt install -y curl unzip zip gnupg


#######################################
# MEDIA CODECS + MS FONTS
#######################################

echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | sudo debconf-set-selections \
  && sudo apt install -y ubuntu-restricted-extras


#######################################
# VIDEO ACCELERATION
# Intel only, not for virtual machines
#######################################

sudo apt install -y intel-media-va-driver i965-va-driver


#######################################
# FIREWALL
#######################################

sudo apt install -y ufw \
  && sudo ufw default deny incoming \
  && sudo ufw default allow outgoing \
  && sudo ufw --force enable \
  && sudo ufw status verbose


#######################################
# redis-cli
#######################################

sudo apt install -y redis-tools


#######################################
# NVM + NODE
#######################################

NVM_VERSION=$(curl -sIL -o /dev/null -w '%{url_effective}' https://github.com/nvm-sh/nvm/releases/latest | sed 's#.*/##') \
  && curl -f -o- "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash \
  && { source ~/.nvm/nvm.sh; nvm install 'lts/*' && nvm alias default 'lts/*'; }


#######################################
# SDKMAN + OPENJDK
#######################################

curl -fs https://get.sdkman.io | bash \
  && { source ~/.sdkman/bin/sdkman-init.sh; sdk install java 25.0.2.0+10-open && sdk default java 25.0.2.0+10-open; }


#######################################
# DOCKER
#######################################

curl -fsSL https://get.docker.com | sh \
  && sudo usermod -aG docker "$USER"

# published ports on loopback only
sudo tee /etc/docker/daemon.json <<'EOF' \
  && sudo systemctl restart docker
{
  "ip": "127.0.0.1",
  "default-network-opts": {
    "bridge": {
      "com.docker.network.bridge.host_binding_ipv4": "127.0.0.1"
    }
  }
}
EOF


#######################################
# KUBECTL
#######################################

KUBECTL_URL="https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/$(dpkg --print-architecture)/kubectl" \
  && curl -fLO "$KUBECTL_URL" \
  && echo "$(curl -fsSL "${KUBECTL_URL}.sha256")  kubectl" | sha256sum --check - \
  && sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl; \
  rm -f kubectl


#######################################
# HELM
#######################################

curl -f https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 | bash


#######################################
# AWS CLI
#######################################

curl -f "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m).zip" -o awscliv2.zip \
  && unzip -q awscliv2.zip \
  && sudo ./aws/install --update; \
  rm -rf aws awscliv2.zip


#######################################
# TERRAFORM
#######################################

curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/hashicorp.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/hashicorp.list \
  && sudo apt update \
  && sudo apt install -y terraform


#######################################
# GOOGLE CLOUD SDK
#######################################

curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/google-cloud.gpg \
  && echo "deb [signed-by=/etc/apt/keyrings/google-cloud.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee /etc/apt/sources.list.d/google-cloud-sdk.list \
  && sudo apt update \
  && sudo apt install -y google-cloud-cli


#######################################
# CLAUDE CODE
#######################################

curl -fsSL https://claude.ai/install.sh | bash


#######################################
# NONO
#######################################

NONO_VERSION=$(curl -sIL -o /dev/null -w '%{url_effective}' https://github.com/nolabs-ai/nono/releases/latest | sed 's#.*/v##') \
  && NONO_DEB="nono-cli_${NONO_VERSION}_$(dpkg --print-architecture).deb" \
  && curl -fLO "https://github.com/nolabs-ai/nono/releases/download/v${NONO_VERSION}/${NONO_DEB}" \
  && curl -fsSL "https://github.com/nolabs-ai/nono/releases/download/v${NONO_VERSION}/SHA256SUMS.txt" | sha256sum --check --ignore-missing - \
  && sudo apt install -y "./${NONO_DEB}"; \
  rm -f "$NONO_DEB"


#######################################
# BRAVE BROWSER
#######################################

sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg \
  && echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" | sudo tee /etc/apt/sources.list.d/brave-browser-release.list \
  && sudo apt update \
  && sudo apt install -y brave-browser \
  && xdg-settings set default-web-browser brave-browser.desktop


#######################################
# JETBRAINS TOOLBOX
#######################################

sudo apt install -y libxi6 libxrender1 libxtst6 mesa-utils libfontconfig libgtk-3-bin dbus-user-session libxcb-keysyms1 \
  && TOOLBOX_URL=$(curl -fsSL "https://data.services.jetbrains.com/products/releases?code=TBA&latest=true&type=release" | grep -o "https://download\.jetbrains\.com/toolbox/jetbrains-toolbox-[0-9.]*$(uname -m | sed 's/x86_64//;s/aarch64/-arm64/')\.tar\.gz" | head -1) \
  && curl -fLO "$TOOLBOX_URL" \
  && sudo mkdir -p /opt/jetbrains-toolbox \
  && curl -fsSL "${TOOLBOX_URL}.sha256" | sha256sum --check - \
  && sudo tar -xzf "$(basename "$TOOLBOX_URL")" -C /opt/jetbrains-toolbox --strip-components=1 \
  && sudo ln -sf /opt/jetbrains-toolbox/bin/jetbrains-toolbox /usr/local/bin/jetbrains-toolbox; \
  rm -f "$(basename "$TOOLBOX_URL")"


#######################################
# SUBLIME TEXT
#######################################

curl -fsSL https://download.sublimetext.com/sublimehq-pub.gpg | sudo gpg --dearmor --yes -o /usr/share/keyrings/sublimehq-pub.gpg \
  && echo "deb [signed-by=/usr/share/keyrings/sublimehq-pub.gpg] https://download.sublimetext.com/ apt/stable/" | sudo tee /etc/apt/sources.list.d/sublime-text.list \
  && sudo apt update \
  && sudo apt install -y sublime-text


#######################################
# SLACK
# amd64 only
#######################################

curl -fsSL https://packagecloud.io/slacktechnologies/slack/gpgkey | sudo gpg --dearmor --yes -o /usr/share/keyrings/slack-archive-keyring.gpg \
  && echo "deb [signed-by=/usr/share/keyrings/slack-archive-keyring.gpg] https://packagecloud.io/slacktechnologies/slack/debian/ jessie main" | sudo tee /etc/apt/sources.list.d/slack.list \
  && sudo apt update \
  && sudo apt install -y slack-desktop


#######################################
# LENS
# amd64 only
#######################################

curl -fsSL https://downloads.k8slens.dev/keys/gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/lens.gpg \
  && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/lens.gpg] https://downloads.k8slens.dev/apt/debian stable main" | sudo tee /etc/apt/sources.list.d/lens.list \
  && sudo apt update \
  && sudo apt install -y lens


#######################################
# MONGODB COMPASS
# amd64 only
#######################################

COMPASS_URL=$(curl -s https://s3.amazonaws.com/info-mongodb-com/com-download-center/compass.json | grep -o 'https://downloads\.mongodb\.com/compass/mongodb-compass_[0-9.]*_amd64\.deb' | head -1) \
  && curl -fLO "$COMPASS_URL" \
  && sudo apt install -y "./$(basename "$COMPASS_URL")"; \
  rm -f "$(basename "$COMPASS_URL")"


#######################################
# INSOMNIA
# amd64 only
#######################################

curl -fsSL https://packages.konghq.com/public/insomnia/gpg.474B9148D779222B.key | sudo gpg --dearmor --yes -o /usr/share/keyrings/kong-insomnia-archive-keyring.gpg \
  && echo "deb [signed-by=/usr/share/keyrings/kong-insomnia-archive-keyring.gpg] https://packages.konghq.com/public/insomnia/deb/ubuntu focal main" | sudo tee /etc/apt/sources.list.d/insomnia.list \
  && sudo apt update \
  && sudo apt install -y insomnia


#######################################
# DELUGE
#######################################

sudo apt install -y deluge


#######################################
# VLC
#######################################

sudo apt install -y vlc


#######################################
# PROTON VPN
#######################################

PROTONVPN_DEB=protonvpn-stable-release_1.0.10_all.deb \
  && curl -fLO "https://repo.protonvpn.com/debian/dists/stable/main/binary-all/${PROTONVPN_DEB}" \
  && echo "c8a9fffb4ebdd63db08ce7f11c9b0ac394064ae6a210feb9ab63a0f7d8d060a7  ${PROTONVPN_DEB}" | sha256sum --check - \
  && sudo dpkg -i "./${PROTONVPN_DEB}" \
  && sudo apt update \
  && sudo apt install -y proton-vpn-gnome-desktop \
  && sudo apt install -y gnome-shell-extension-appindicator gnome-shell-extension-prefs; \
  rm -f "$PROTONVPN_DEB"
