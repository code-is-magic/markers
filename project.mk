# This project's own make targets (seeded by template-core; ours to change). The package lives at the
# repository's root; its tools run in the devcontainer, from uv.lock.
ifeq ($(IN_DEVCONTAINER),1)
DEV := uv run --extra dev

STACK_LINT += package-lint typecheck
STACK_TEST += package-test
STACK_FIX += format
STACK_CHECK += package-lint typecheck package-test

.PHONY: deps deps-lock deps-update package-lint typecheck package-test test-cov format build clean-build
deps: ## install the project with its dev extras
	uv sync --extra dev

deps-lock: ## resolve and lock dependencies
	uv lock

deps-update: ## update all dependencies and re-lock
	uv lock --upgrade
	uv sync --extra dev

package-lint: ## ruff: lint and format check
	$(DEV) ruff check src/ tests/ examples/
	$(DEV) ruff format --check src/ tests/ examples/

typecheck: ## mypy on the library and the examples
	$(DEV) mypy src/markers/ examples/ --ignore-missing-imports

package-test: ## the tests
	$(DEV) pytest tests/ -v

test-cov: ## the tests with coverage
	$(DEV) pytest tests/ --cov=markers --cov-report=term-missing --cov-report=html

format: ## format and autofix the code
	$(DEV) ruff format src/ tests/ examples/
	$(DEV) ruff check --fix src/ tests/ examples/

build: ## sdist and wheel
	uv build

clean-build: ## remove build artifacts and caches
	rm -rf dist/ build/ *.egg-info src/*.egg-info .tox .pytest_cache .mypy_cache .ruff_cache htmlcov .coverage coverage.xml
endif
