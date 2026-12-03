FROM ghcr.io/lavalink-devs/lavalink:4.2.2-alpine

USER root

# No baked youtube-plugin jar on purpose: the plugin is declared as a
# snapshot dependency in application.yml, so Lavalink downloads the
# fixed build (commit e41dd95, 13 Nov 2026) on boot instead of 1.18.2,
# whose TV client fails with "The page needs to be reloaded".

COPY application.yml /opt/Lavalink/application.yml

COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh

# mkdir -p first: without the baked jar ADD, /opt/Lavalink/plugins
# does not exist in the base image. It must also belong to the
# lavalink user, otherwise Lavalink (running as lavalink) cannot
# write the downloaded snapshot jar into it and crashes in
# PluginManager.downloadJar with a FileNotFoundException.
RUN mkdir -p /opt/Lavalink/plugins \
    && chown lavalink:lavalink /opt/Lavalink/plugins \
    && chmod 0755 /opt/Lavalink/plugins \
    && chmod 0644 /opt/Lavalink/application.yml \
    && chmod 0755 /usr/local/bin/railway-entrypoint.sh

USER lavalink

WORKDIR /opt/Lavalink

ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
