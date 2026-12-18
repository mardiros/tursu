package := 'tursu'
default_unittest_suite := 'tests/unittests'
default_functest_suite := 'tests/functionals'

install:
    uv sync --group dev --group playwright --frozen

update:
    uv sync --all-groups

upgrade:
    uv sync --all-groups --upgrade

doc:
    uv sync --group dev --group playwright --group docs
    cd docs && uv run make html
    xdg-open docs/build/html/index.html

cleandoc:
    rm -rf docs/build
    rm -rf docs/source/develop

lint:
    uv run ruff check .

typecheck:
    uv run ty check src/ tests/

test: lint typecheck unittest functest

unittest test_suite=default_unittest_suite:
    uv run pytest -sxv {{test_suite}}

functest test_suite=default_functest_suite:
    uv run pytest -sxv {{test_suite}}

lf:
    uv run pytest -sxvvv --lf --base-url http://127.0.0.1:8888

wip:
    uv run pytest -m wip -sxvvv --lf --base-url http://127.0.0.1:8888

cov test_suite=default_unittest_suite:
    rm -f .coverage
    rm -rf htmlcov
    COV_CORE_SOURCE=src COV_CORE_CONFIG=.coveragerc COV_CORE_DATAFILE=.coverage.eager uv run pytest --cov-report=html --cov={{package}}  --cov --cov-append {{test_suite}}
    xdg-open htmlcov/index.html


fmt:
    uv run ruff check --fix .
    uv run ruff format src tests
    uv run ty check --fix src/ tests/


release major_minor_patch: test && changelog
    uv version --bump {{major_minor_patch}}

changelog:
    uv run python scripts/write_changelog.py
    cat CHANGELOG.md >> CHANGELOG.md.new
    rm CHANGELOG.md
    mv CHANGELOG.md.new CHANGELOG.md
    $EDITOR CHANGELOG.md

publish:
    git commit -am "Release $(uv version --short --color=never)"
    git push
    git tag "v$(uv version --short --color=never)"
    git push origin "v$(uv version --short --color=never)"
