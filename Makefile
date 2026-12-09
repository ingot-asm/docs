# The demo site — an application on the framework.
#
#   make                         native build (host OS + CPU)
#   make OS=linux ARCH=arm64     cross-build (uses aarch64-linux-gnu-as/ld)
#   make OS=linux ARCH=x86_64
#   make OS=darwin ARCH=arm64    macOS on Apple Silicon (needs Xcode CLT)
#
# Output: bin/ingot-<os>-<arch>. Override the tools with AS=, LD= or CROSS=.
# The framework comes from FRAMEWORK: ./framework in this repository, else
# vendor/ingot/framework (./ingot framework:install), or any
# checkout: FRAMEWORK=../framework make

FRAMEWORK ?= $(if $(wildcard framework/framework.mk),framework,vendor/ingot/framework)
ifeq ($(wildcard $(FRAMEWORK)/framework.mk),)
  $(error No framework at '$(FRAMEWORK)'. Run ./ingot framework:install, or set FRAMEWORK=../framework)
endif
include $(FRAMEWORK)/framework.mk

# HTTP smoke tests against this site (the framework's own conformance tests:
# make -C $(FRAMEWORK) test).
test: $(BIN)
	tests/smoke.sh $(BIN)

# A static copy of the site in static/ (GitHub Pages: .github/workflows/pages.yml).
# BASE is the URL prefix it will be served under, e.g. BASE=/docs for
# https://<org>.github.io/docs/; leave it empty for a domain of its own.
BASE ?=
static: $(BIN)
	python3 -I scripts/export-static.py --bin $(BIN) --out static --base "$(BASE)" --expect-404 /nope

.PHONY: test static
