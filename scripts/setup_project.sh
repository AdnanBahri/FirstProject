#!/bin/bash

# ML Project Setup Script
# This script sets up a new ML project environment

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to find available Python
find_python() {
    for cmd in python3.11 python3.10 python3.9 python3.8 python3 python; do
        if command -v $cmd &> /dev/null; then
            echo $cmd
            return 0
        fi
    done
    echo ""
    return 1
}

# Get project name from user
read -p "Enter project name: " PROJECT_NAME
if [ -z "$PROJECT_NAME" ]; then
    echo -e "${RED}Error: Project name cannot be empty${NC}"
    exit 1
fi

# Get author name
read -p "Enter author name (default: $(git config user.name 2>/dev/null || echo 'Your Name')): " AUTHOR_NAME
AUTHOR_NAME=${AUTHOR_NAME:-$(git config user.name 2>/dev/null || echo 'Your Name')}

# Find available Python
echo -e "${YELLOW}Finding available Python installation...${NC}"
PYTHON_CMD=$(find_python)

if [ -z "$PYTHON_CMD" ]; then
    echo -e "${RED}Error: No Python installation found!${NC}"
    echo "Please install Python and try again."
    exit 1
fi

echo -e "${GREEN}Found Python: $PYTHON_CMD${NC}"
PYTHON_VERSION=$($PYTHON_CMD --version | cut -d' ' -f2 | cut -d'.' -f1,2)
echo -e "${GREEN}Python version: $PYTHON_VERSION${NC}"

echo -e "${BLUE}Setting up ML project: $PROJECT_NAME${NC}"

# Create README.md if it doesn't exist
if [ ! -f README.md ]; then
    echo -e "${YELLOW}Creating README.md...${NC}"
    cat > README.md << 'READMEEOF'
# ML Project Template

A comprehensive machine learning project template designed for rapid project setup and consistent development workflow.

## 🚀 Quick Start

1. **Use this template** to create a new repository
2. **Clone your new repository**
3. **Run the setup script**:
   ```bash
   chmod +x scripts/setup_project.sh
   ./scripts/setup_project.sh
   ```
4. **Activate the environment**:
   ```bash
   source venv/bin/activate
   ```
5. **Start developing!**

## 📁 Project Structure

```
├── config/               # Configuration files (YAML)
├── data/                 # Data storage (raw, processed, external)
├── notebooks/            # Jupyter notebooks for exploration
├── src/                  # Source code
│   ├── data/            # Data loading and preprocessing
│   ├── features/        # Feature engineering
│   ├── models/          # Model definitions
│   ├── training/        # Training and evaluation scripts
│   └── utils/           # Utility functions
├── models/              # Saved model files
├── reports/             # Generated analysis reports
├── tests/               # Unit tests
└── scripts/             # Automation scripts
```

## 🛠️ Available Commands

Use `make help` to see all available commands:

- `make setup` - Set up the project environment
- `make train` - Train the model
- `make evaluate` - Evaluate model performance
- `make test` - Run unit tests
- `make lint` - Run code quality checks
- `make notebook` - Start Jupyter Lab server

## 📊 Development Workflow

1. **Create feature branch**: `git checkout -b feature/new-feature`
2. **Develop in notebooks** for exploration
3. **Move code to src/** for production
4. **Write tests** in `tests/`
5. **Run quality checks**: `make lint`
6. **Commit and push**: Standard git workflow

## 🔧 Configuration

The project uses YAML configuration files:

- `config/config.yaml` - Main project configuration
- `config/logging.yaml` - Logging configuration
- `.env` - Environment variables (copy from `.env.example`)

---

**Next Steps After Setup:**
1. Update this README with project-specific information
2. Configure `config/config.yaml` for your use case
3. Add your data to `data/raw/`
4. Start exploring in `notebooks/`
READMEEOF
fi

# Create setup.py if it doesn't exist
if [ ! -f setup.py ]; then
    echo -e "${YELLOW}Creating setup.py...${NC}"
    cat > setup.py << 'SETUPEOF'
from setuptools import find_packages, setup

setup(
    name="ml-project-template",
    packages=find_packages(),
    version="0.1.0",
    description="A machine learning project template",
    author="Your Name",
    license="MIT",
)
SETUPEOF
fi

# Update config.yaml with project name and author (only if file exists)
if [ -f config/config.yaml ]; then
    echo -e "${YELLOW}Updating configuration with project details...${NC}"
    sed -i.bak "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" config/config.yaml
    sed -i.bak "s/{{AUTHOR_NAME}}/$AUTHOR_NAME/g" config/config.yaml
    rm -f config/config.yaml.bak
fi

# Update README.md with project name
echo -e "${YELLOW}Updating README with project name...${NC}"
sed -i.bak "s/# ML Project Template/# $PROJECT_NAME/g" README.md
sed -i.bak "s/A comprehensive machine learning project template/Machine learning project: $PROJECT_NAME/g" README.md
rm -f README.md.bak

# Update setup.py with project details
sed -i.bak "s/ml-project-template/$PROJECT_NAME/g" setup.py
sed -i.bak "s/Your Name/$AUTHOR_NAME/g" setup.py
rm -f setup.py.bak

# Create virtual environment
echo -e "${YELLOW}Creating virtual environment...${NC}"
$PYTHON_CMD -m venv venv

# Activate virtual environment
echo -e "${YELLOW}Activating virtual environment...${NC}"
source venv/bin/activate

# Upgrade pip
echo -e "${YELLOW}Upgrading pip...${NC}"
pip install --upgrade pip

# Install dependencies
echo -e "${YELLOW}Installing base dependencies...${NC}"
pip install -r requirements/base.txt

# Install development dependencies if requested
read -p "Install development dependencies? (y/n): " INSTALL_DEV
if [[ $INSTALL_DEV =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Installing development dependencies...${NC}"
    pip install -r requirements/dev.txt
fi

# Create .env file from template
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creating .env file from template...${NC}"
    cp .env.example .env
    # Update .env with project name
    sed -i.bak "s/ml_project_template/$PROJECT_NAME/g" .env
    rm -f .env.bak
    echo -e "${GREEN}.env file created. Please update it with your specific values.${NC}"
fi

# Initialize git repository
if [ ! -d .git ]; then
    echo -e "${YELLOW}Initializing git repository...${NC}"
    git init
    git add .
    git commit -m "Initial commit: $PROJECT_NAME ML project setup"
    echo -e "${GREEN}Git repository initialized${NC}"
fi

# Create initial data directories if they don't exist
mkdir -p data/{raw,processed,external}
mkdir -p models
mkdir -p reports/{figures,metrics}

# Set up pre-commit hooks if requested
read -p "Setup pre-commit hooks? (y/n): " SETUP_PRECOMMIT
if [[ $SETUP_PRECOMMIT =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Setting up pre-commit hooks...${NC}"
    pre-commit install
    echo -e "${GREEN}Pre-commit hooks installed${NC}"
fi

# Final message
echo -e "${GREEN}✅ Project '$PROJECT_NAME' setup complete!${NC}"
echo -e "${BLUE}Next steps:${NC}"
echo "1. Update .env file with your specific configuration"
echo "2. Update config/config.yaml with project-specific settings"
echo "3. Add your data to the data/raw directory"
echo "4. Start developing in notebooks/ or src/"
echo ""
echo -e "${YELLOW}To activate the environment in the future, run:${NC}"
echo "source venv/bin/activate"
echo ""
echo -e "${YELLOW}To see available commands, run:${NC}"
echo "make help"
