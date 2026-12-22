FROM crashvb/base:26.04-202612190305@sha256:707ed0ade2286d561a20053070b8271796f2c1994c810c8d0cfef9fefa31b27e AS parent

FROM jenkins/agent:alpine-jdk25@sha256:8203845546bd32ea861cb7908e7473d5103a5868efe8688c9b9e564bd4fd3dd6
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:8203845546bd32ea861cb7908e7473d5103a5868efe8688c9b9e564bd4fd3dd6" \
	org.opencontainers.image.base.name="jenkins/agent:alpine-jdk25" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="The 'Official Jenkins Agent Base Docker image' with the docker-cli package." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/jenkins-agent-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/jenkins-agent-docker" \
	org.opencontainers.image.url="https://github.com/crashvb/jenkins-agent-docker"

# hadolint ignore=DL3002
USER root

# Install packages, download files ...
COPY --from=parent /sbin/healthcheck /sbin/
COPY --from=parent /usr/local/lib/entrypoint.sh /usr/local/lib/
# hadolint ignore=DL3018
RUN apk add --no-cache docker-cli docker-cli-buildx

# Configure: entrypoint
ENV EP_RUN=/var/local/container_initialized
# hadolint ignore=SC2174
RUN echo "Container initialized during build" > "${EP_RUN}" && \
	mkdir --mode=0755 --parents /etc/healthcheck.d/

# Configure: healthcheck
COPY healthcheck.jshell /etc/healthcheck.d/jshell

HEALTHCHECK CMD /sbin/healthcheck

ARG user=jenkins
USER ${user}
