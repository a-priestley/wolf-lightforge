# Lightforge for Wolf

A Fedora-based [Games on Whales](https://github.com/games-on-whales/gow) image running [Lightforge](https://github.com/LightforgeProject/lightforge) in Wolf. It includes Firefox for links, Thunar for folders, and an XEmbed-to-StatusNotifier tray proxy for Battle.net.

## Configure

The published image is `ghcr.io/a-priestley/wolf-lightforge:latest`. Alternatively, build locally with `docker build --target base -t wolf-lightforge:community .` and change the image name in the example configuration.

Add `wolf.config.toml` under the appropriate profile in your Wolf v7 configuration. To expose the app directly in Moonlight or within Wolf UI, add it to the corresponding profile; see [Wolf configuration](https://games-on-whales.github.io/wolf/stable/user/configuration.html). Restart Wolf as required to apply configuration changes. The example grants device access and elevated container capabilities; review them for your environment.

Wolf provides persistent application profile storage. For an existing game library, uncomment the example bind mount and change the host path; the container path is the path to select in Lightforge. A writable shared library can be modified by either host or container applications: avoid simultaneous updates. Prefixes and app settings are separate from the game library. Host-specific settings, such as MangoHud configuration, can be mounted separately if desired.

The default build target, `personal`, retains the original local LibreWolf and COSMIC Files setup. To customize a shared image, derive from `wolf-lightforge:community`, install your preferred applications and configure their XDG MIME handlers. Build the `base` target for redistribution.

## Updates and limitations

Lightforge is pinned to the release and SHA-256 in the Dockerfile. Update the version, RPM filename and verified checksum together, then rebuild and test. The upstream GOW base tag is mutable; rebuilding may also change its packages.

WoW mouse look was unreliable with Wine's native Wayland backend in one tested streaming setup; X11 worked better. Battle.net's XEmbed tray icon is proxied into Waybar, but its context menu may render incorrectly. Moonlight's text-paste shortcut may not work in Wine game password fields; a normal clipboard paste from another container application can work instead. Behavior can vary by client and environment.

Lightforge is independently developed and licensed under GPL-3.0; consult its project and included package licensing before redistributing images.
