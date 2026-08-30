.PHONY: help install test run check move clean

VENV := .venv
PY   := $(VENV)/bin/python

# The repository whose ladder you are asking about. Defaults to this one.
REPO ?= .

help:
	@echo "make install  # one venv, one package"
	@echo "make test     # no engine, no money"
	@echo "make check    # what this deployment loads, and what is wrong with it"
	@echo "make move ID=no-secrets MOVE=promote TO=turn [APPLY=1]"
	@echo "              # the lifecycle, dry-run unless APPLY=1. No engine"
	@echo "make run      # connect to a running engine (III_URL, default 49134)"

install:
	@uv venv $(VENV) --allow-existing
	@uv pip install --quiet --python $(PY) -e .
	@echo "  installed ladder into $(VENV)"

test:
	@$(PY) -m unittest discover -s tests -p 'test_*.py' -v

check:
	@$(PY) src/main.py check $(REPO)

# Dry-run by default. Finding out what a promotion does by having it happen is
# the wrong way round, and `ladder::move` on the bus defaults the other way
# because a caller there has already decided.
move:
	@test -n "$(ID)" || { echo 'usage: make move ID=no-secrets MOVE=promote TO=turn [APPLY=1]'; exit 2; }
	@$(PY) src/main.py move repo=$(REPO) id=$(ID) move=$(or $(MOVE),promote) \
		$(if $(TO),to=$(TO),) $(if $(AT),at=$(AT),) $(if $(APPLY),apply=$(APPLY),)

run:
	@$(PY) src/main.py

clean:
	@find . -name __pycache__ -type d -prune -exec rm -rf {} + 2>/dev/null || true
