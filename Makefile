.PHONY: help install test run clean

VENV := .venv
PY   := $(VENV)/bin/python

help:
	@echo "make install  # one venv, one package"
	@echo "make test     # 54 tests, no engine, no money"
	@echo "make run      # connect to a running engine (III_URL, default 49134)"

install:
	@uv venv $(VENV) --allow-existing
	@uv pip install --quiet --python $(PY) -e .
	@echo "  installed ladder into $(VENV)"

test:
	@$(PY) -m unittest discover -s tests -p 'test_*.py' -v

run:
	@$(PY) src/main.py

clean:
	@find . -name __pycache__ -type d -prune -exec rm -rf {} + 2>/dev/null || true
