FROM ghcr.io/games-on-whales/lutris:fedora AS tray-proxy
RUN dnf install -y --setopt=install_weak_deps=False plasma-workspace \
    && dnf clean all

FROM ghcr.io/games-on-whales/lutris:fedora AS base

ARG LIGHTFORGE_VERSION=1.0.0-beta.15
ARG LIGHTFORGE_RPM=lightforge-1.0.0.beta.15-1.x86_64.rpm
ARG LIGHTFORGE_SHA256=6a3f62975c24edc858996c9db7794c6849d302905e774861a711db10d59d3243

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
