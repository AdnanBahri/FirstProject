# Makefile for ML Project

.PHONY: help setup install install-dev clean test lint format train evaluate notebook clean-notebooks

# Default target
help:
	@echo "Available commands:"
	@echo "  setup          - Set up the project environment"
	@echo "  install        - Install production dependencies"
	@echo "  install-dev    - Install development dependencies"
	@echo "  clean          - Clean temporary files and cache"
	@echo "  test           - Run tests"
	@echo "  lint           - Run linting checks"
	@echo "  format         - Format code with black and isort"
	@echo "  train          - Train the model"
	@echo "  evaluate       - Evaluate the model"
	@echo "  notebook       - Start Jupyter notebook server"
	@echo "  clean-notebooks - Clean notebook outputs"

# Environment setup
setup:
	chmod +x scripts/setup_project.sh
	./scripts/setup_project.sh

# Dependency installation
install:
	pip install -r requirements/base.txt

install-dev:
	pip install -r requirements/dev.txt
	pre-commit install

# Code quality
lint:
	flake8 src/ tests/
	mypy src/
	black --check src/ tests/
	isort --check-only src/ tests/

format:
	black src/ tests/
	isort src/ tests/

# Testing
test:
	pytest tests/ -v --cov=src --cov-report=html --cov-report=term

# ML Operations
train:
	python src/main.py train

evaluate:
	python src/main.py evaluate

# Jupyter operations
notebook:
	jupyter lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root

clean-notebooks:
	jupyter nbconvert --clear-output --inplace notebooks/*.ipynb

# Cleanup
clean:
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} +
	rm -rf .coverage htmlcov/ .pytest_cache/ .mypy_cache/
	rm -rf dist/ build/
