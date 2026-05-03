SPK_NAME = gitea
SPK_VERS = 1.22.3
SPK_REV = 1
SPK_ICON = icons/PACKAGE_ICON.PNG

DEPENDS =

MAINTAINER = chattersley
DESCRIPTION = Gitea - self-hosted Git service. Lightweight, fast, written in Go.
DISPLAY_NAME = Gitea
CHANGELOG = "Initial package."

HOMEPAGE = https://gitea.io
LICENSE  = MIT

SUPPORTED_ARCHS = x64 aarch64 armv8 armv7
SUPPORTED_DSM = 7.1 7.2

STARTABLE = yes
SERVICE_USER = auto
SERVICE_SETUP = src/service-setup

SERVICE_PORT = 3000
SERVICE_PORT_TITLE = Gitea HTTP

WIZARDS_DIR = WIZARD_UIFILES/

GITEA_VERSION = $(SPK_VERS)
GITEA_DOWNLOAD_BASE = https://dl.gitea.com/gitea/$(GITEA_VERSION)

# Map spksrc arch -> Gitea release asset suffix
GITEA_ARCH_x64     = linux-amd64
GITEA_ARCH_aarch64 = linux-arm64
GITEA_ARCH_armv8   = linux-arm64
GITEA_ARCH_armv7   = linux-arm-6

# When linked into spksrc/spk/gitea, this resolves to spksrc/mk/
include ../../mk/spksrc.spk.mk

# Override: download upstream binary instead of cross-compiling
.PHONY: gitea-download
gitea-download:
	@mkdir -p $(STAGING_DIR)/bin
	@asset=$(GITEA_ARCH_$(ARCH)); \
	url=$(GITEA_DOWNLOAD_BASE)/gitea-$(GITEA_VERSION)-$$asset; \
	echo "Fetching $$url"; \
	wget -q -O $(STAGING_DIR)/bin/gitea $$url; \
	chmod 755 $(STAGING_DIR)/bin/gitea

install_target: gitea-download
	@install -m 755 -d $(STAGING_DIR)/bin
	@install -m 644 src/app.ini.default $(STAGING_DIR)/app.ini.default
