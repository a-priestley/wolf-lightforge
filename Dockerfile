FROM ghcr.io/games-on-whales/lutris:fedora AS tray-proxy
RUN dnf install -y --setopt=install_weak_deps=False plasma-workspace \
    && dnf clean all

FROM ghcr.io/games-on-whales/lutris:fedora AS base

ARG LIGHTFORGE_VERSION=1.0.0-beta.14
ARG LIGHTFORGE_RPM=lightforge-1.0.0.beta.14-1.x86_64.rpm
ARG LIGHTFORGE_SHA256=834806b4f3432b9c0d26cf20bce6dbf0eb9b9eda2806f72c28e6d8534a0eab31

RUN curl --fail --location --retry 3 \
      "https://github.com/LightforgeProject/lightforge/releases/download/v${LIGHTFORGE_VERSION}/${LIGHTFORGE_RPM}" \
      --output /tmp/lightforge.rpm \
    && echo "${LIGHTFORGE_SHA256}  /tmp/lightforge.rpm" | sha256sum --check \
    && dnf install -y /tmp/lightforge.rpm \
    && dnf clean all \
    && rm /tmp/lightforge.rpm

RUN dnf install -y firefox thunar \
    && printf '[Default Applications]\nx-scheme-handler/http=firefox.desktop\nx-scheme-handler/https=firefox.desktop\ntext/html=firefox.desktop\ninode/directory=thunar.desktop\n' \
      > /etc/xdg/mimeapps.list \
    && dnf clean all

RUN dnf install -y --setopt=install_weak_deps=False \
      kf6-kdbusaddons kf6-kwindowsystem kf6-kcrash kf6-kcoreaddons \
      qt6-qtbase-gui xcb-util-image xcb-util-wm libXtst \
    && dnf clean all

COPY --from=tray-proxy /usr/bin/xembedsniproxy /usr/bin/xembedsniproxy
COPY waybar.jsonc /cfg/waybar/config.jsonc
COPY sway-tray.conf /etc/sway/config.d/lightforge-tray.conf
COPY --chmod=755 startup.sh /opt/gow/startup-app.sh

# Keep the existing local build customized; use --target base for sharing.
FROM base AS personal

RUN curl --fail --location https://repo.librewolf.net/librewolf.repo \
      --output /etc/yum.repos.d/librewolf.repo \
    && curl --fail --location https://repo.librewolf.net/pubkey.gpg \
      --output /tmp/librewolf-key.gpg \
    && gpg --show-keys --with-colons /tmp/librewolf-key.gpg \
      | grep -q '^fpr:::::::::662E3CDD6FE329002D0CA5BB40339DD82B12EF16:' \
    && rpm --import /tmp/librewolf-key.gpg \
    && dnf install -y librewolf \
    && desktop="$(basename "$(rpm -ql librewolf | grep '^/usr/share/applications/.*\.desktop$')")" \
    && printf '[Default Applications]\nx-scheme-handler/http=%s\nx-scheme-handler/https=%s\ntext/html=%s\n' \
      "$desktop" "$desktop" "$desktop" > /etc/xdg/mimeapps.list \
    && dnf clean all \
    && rm /tmp/librewolf-key.gpg

RUN dnf install -y cosmic-files \
    && printf 'inode/directory=com.system76.CosmicFiles.desktop\n' >> /etc/xdg/mimeapps.list \
    && dnf clean all


ENV BROWSER=/usr/bin/librewolf

