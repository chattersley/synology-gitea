SPK := gitea-bin
SPKSRC := spksrc

# Prepend tools/ so the Pillow-based `convert` shim is used when ImageMagick
# is not installed. Harmless if real `convert` exists later in PATH.
export PATH := $(CURDIR)/tools:$(PATH)

ARCHES_X64 := x64
ARCHES_ARM64 := aarch64 armv8
ARCHES_ARM := armv7
ALL_ARCHES := $(ARCHES_X64) $(ARCHES_ARM64) $(ARCHES_ARM)

DSM_VER := 7.1

.PHONY: all clean shellcheck link submodule $(ALL_ARCHES)

all: $(ALL_ARCHES)

$(ALL_ARCHES): submodule link
	$(MAKE) -C $(SPKSRC)/spk/$(SPK) arch-$@-$(DSM_VER)

submodule:
	@test -f $(SPKSRC)/Makefile || (echo "spksrc submodule missing. run: git submodule update --init --recursive" && exit 1)

# Stage out-of-tree package into spksrc/spk/ so spksrc finds it.
# Copy (not symlink): make's `..` resolution follows real path through symlinks
# and breaks spksrc include paths.
link:
	@rm -rf $(SPKSRC)/spk/$(SPK)
	@cp -rL spk/$(SPK) $(SPKSRC)/spk/$(SPK)
	@# Force bash for spksrc recipes (process substitution, parens etc.).
	@# Top-level SHELL plus rewriting target-specific SHELL:=/bin/sh overrides.
	@grep -q '^SHELL := /bin/bash' $(SPKSRC)/mk/spksrc.spk.mk || \
		sed -i '1i SHELL := /bin/bash' $(SPKSRC)/mk/spksrc.spk.mk
	@grep -q '^SHELL := /bin/bash' $(SPKSRC)/mk/spksrc.supported.mk || \
		sed -i '1i SHELL := /bin/bash' $(SPKSRC)/mk/spksrc.supported.mk
	@sed -i 's|SHELL:=/bin/sh|SHELL:=/bin/bash|g; s|SHELL := /bin/sh|SHELL := /bin/bash|g' \
		$(SPKSRC)/mk/spksrc.spk.mk $(SPKSRC)/mk/spksrc.copy.mk $(SPKSRC)/mk/spksrc.service.mk 2>/dev/null || true

shellcheck:
	shellcheck -x spk/$(SPK)/src/service-setup.sh tools/sponge

clean:
	-$(MAKE) -C $(SPKSRC)/spk/$(SPK) clean 2>/dev/null
	rm -rf $(SPKSRC)/spk/$(SPK)
