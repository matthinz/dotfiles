.DEFAULT_GOAL := check
.PHONY: check install

# Show what `make install` would change, without changing anything.
check:
	@DRY_RUN=1 scripts/install.sh

# Bring this machine up to date with the repo.
install:
	@scripts/install.sh
