.PHONY: all arm64 arm32 download test lint clean

all:
	./build.sh all

arm64:
	./build.sh arm64

arm32:
	./build.sh arm32

download:
	./build.sh --download-only all

test:
	bash tests/cases.sh

lint:
	sh -n build.sh easytier/install.sh easytier/uninstall.sh easytier/scripts/easytier_config.sh easytier/scripts/easytier_status.sh tests/harness.sh tests/cases.sh tests/mock/bin/* tests/mock/lib/base.sh
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck -S warning easytier/install.sh easytier/uninstall.sh easytier/scripts/easytier_config.sh easytier/scripts/easytier_status.sh; \
	else \
		echo "shellcheck not installed, skipping"; \
	fi

clean:
	rm -rf build_tmp packages .cache
