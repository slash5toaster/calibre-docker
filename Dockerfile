FROM --platform=$BUILDPLATFORM debian:stable-slim AS base-build

ARG CALIBRE_VERSION

# Otherwise you will get an interactive setup session
ENV DEBIAN_FRONTEND=noninteractive

RUN rm -f /etc/apt/apt.conf.d/docker-clean; \
    echo 'Binary::apt::APT::Keep-Downloaded-Packages "true";' > /etc/apt/apt.conf.d/keep-cache

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update \
 && apt-get install -y -qq \
        apt-transport-https \
        ca-certificates \
        libegl1 \
        libfontconfig1 \
        libglx0 \
        libopengl0 \
        libxcb-cursor0 \
        libxcb-icccm4 \
        libxcb-image0 \
        libxcb-keysyms1 \
        libxcb-render-util0 \
        libxcb-xinerama0 \
        libxkbcommon-x11-0 \
        locales \
        python3 \
        python3-pip \
        qt6ct \
        vim-tiny \
        wget \
        xz-utils
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get install -qq -y --no-install-recommends \
        fonts-noto-cjk \
        kde-cli-tools \
        libcrypto++-utils \
        libnss3-dev \
        libxcomposite-dev \
        libxdamage-dev \
        libxi6 \
        libxkbfile-dev \
        libxrandr-dev \
        libxrender1 \
        libxtst6 \
        mupdf \
        xdg-desktop-portal-dev \
        xdg-desktop-portal-xapp \
        xdg-utils \
        xfonts-intl-arabic \
        xfonts-intl-asian \
        xfonts-intl-chinese \
        xfonts-intl-european \
        xfonts-intl-japanese \
        xfonts-intl-phonetic \
        xpdf \
 && apt-get autoclean \
 && apt-get clean

FROM base-build
RUN mkdir -vp /usr/share/desktop-directories/

# set the locale to en_US.UTF-8
RUN locale-gen && \
    /usr/sbin/update-locale LC_ALL=C.utf8

WORKDIR /tmp/build/
RUN --mount=type=cache,target=/tmp/build/,sharing=locked \
     wget -c -nv -O- https://download.calibre-ebook.com/linux-installer.sh | sh /dev/stdin version=${CALIBRE_VERSION} \
     || exit 1

# register for pdf
RUN xdg-mime default calibre-ebook-viewer.desktop application/x-mobipocket-ebook ;\
    xdg-mime default mupdf.desktop application/pdf


# test that calibre got installed properly
RUN type calibre || exit 1 \
 && calibre --version

COPY calibre_backups/calibre_backup.sh /usr/local/bin/calibre_backup.sh

WORKDIR /opt/Books

# Set `calibre` as the entrypoint for the image
# ENTRYPOINT ["calibre"]

# Mandatory Labels
LABEL org.opencontainers.image.vendor=slash5toaster \
      org.opencontainers.image.authors=slash5toaster@gmail.com \
      org.opencontainers.image.ref.name=calibre \
      org.opencontainers.image.version=9.21.0

#### End of File, if this is missing the file has been truncated
