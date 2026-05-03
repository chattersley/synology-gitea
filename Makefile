SPK := gitea
SPKSRC := spksrc

ARCHES_X64 := x64
ARCHES_ARM64 := aarch64 armv8
ARCHES_ARM := armv7
ALL_ARCHES := $(ARCHES_X64) $(ARCHES_ARM64) $(ARCHES_ARM)

.PHONY: all clean shellcheck $(ALL_ARCHES)

all: $(ALL_ARCHES)

$(ALL_ARCHES): submodule link
	$(MAKE) -C $(SPKSRC)/spk/$(SPK) arch-$@-7.1

submodule:
	@test -f $(SPKSRC)/Makefile || (echo "spksrc submodule missing. run: git submodule update --init --recursive" && exit 1)

# Link our out-of-tree package into spksrc/spk/ so spksrc finds it
link:
	@test -L $(SPKSRC)/spk/$(SPK) || ln -s ../../spk/$(SPK) $(SPKSRC)/spk/$(SPK)

shellcheck:
	shellcheck spk/$(SPK)/scripts/*

clean:
	$(MAKE) -C $(SPKSRC)/spk/$(SPK) clean
