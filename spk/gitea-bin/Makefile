# spksrc recipes use bash-only syntax (process substitution).
# /bin/sh is dash on Debian/WSL. Set SHELL here only — exporting or
# passing on cmdline causes inner makes to receive "/bin/bash -e" as
# the SHELL token (env + cmdline + .SHELLFLAGS collision).
SHELL := /bin/bash

SPK_NAME = gitea-bin
SPK_VERS = 1.22.3
SPK_REV = 1
SPK_ICON = src/gitea.png

DEPENDS =
# No SPK_DEPENDS: "git>=2" refers to SynoCommunity git, but Synology's
# official Git Server package (id "Git") satisfies the runtime requirement.
# service-setup.sh extends PATH to find git from either source.
SPK_DEPENDS =

MAINTAINER = chattersley
DESCRIPTION = Gitea is a community managed lightweight code hosting solution. This package ships the official upstream prebuilt binary (no compilation required).
DISPLAY_NAME = Gitea Binary
CHANGELOG = "Initial release. Upstream Gitea $(SPK_VERS) prebuilt binary."

HOMEPAGE = https://gitea.io
LICENSE  = MIT
HELPURL  = https://docs.gitea.com

SUPPORTED_ARCHS = x64 aarch64 armv7

STARTABLE          = yes
SERVICE_USER       = auto
SERVICE_SETUP      = src/service-setup.sh
SERVICE_PORT       = 3000
SERVICE_PORT_TITLE = $(DISPLAY_NAME) (HTTP)
ADMIN_PORT         = $(SERVICE_PORT)

WIZARDS_DIR              = src/wizard/
SERVICE_WIZARD_SHARENAME = wizard_shared_folder_name

PRE_COPY_TARGET = gitea_bin_install

include ../../mk/spksrc.common.mk

# Map spksrc ARCH -> Gitea release asset suffix
ifeq ($(findstring $(ARCH),$(x64_ARCHS)),$(ARCH))
GITEA_ARCH = linux-amd64
endif
ifeq ($(findstring $(ARCH),$(ARMv8_ARCHS)),$(ARCH))
GITEA_ARCH = linux-arm64
endif
ifeq ($(findstring $(ARCH),$(ARMv7_ARCHS)),$(ARCH))
GITEA_ARCH = linux-arm-6
endif
ifeq ($(strip $(GITEA_ARCH)),)
$(error Arch $(ARCH) not supported by upstream Gitea binaries)
endif

GITEA_URL = https://dl.gitea.com/gitea/$(SPK_VERS)/gitea-$(SPK_VERS)-$(GITEA_ARCH)
GITEA_CACHE = $(HOME)/.cache/gitea-bin/gitea-$(SPK_VERS)-$(GITEA_ARCH)

include ../../mk/spksrc.spk.mk

.PHONY: gitea_bin_install
gitea_bin_install:
	@mkdir -p $(STAGING_INSTALL_PREFIX)/bin $(STAGING_INSTALL_PREFIX_VAR) $(dir $(GITEA_CACHE))
	@if [ ! -s $(GITEA_CACHE) ]; then \
		echo "Fetching $(GITEA_URL)"; \
		wget -q -O $(GITEA_CACHE).tmp $(GITEA_URL) && mv $(GITEA_CACHE).tmp $(GITEA_CACHE); \
	fi
	@install -m 755 $(GITEA_CACHE) $(STAGING_INSTALL_PREFIX)/bin/gitea
	@install -m 644 src/conf.ini $(STAGING_INSTALL_PREFIX_VAR)/conf.ini
