"""Logging utilities."""

import logging
import logging.config
import yaml
from pathlib import Path
from typing import Optional

def setup_logging(
    config_path: str = "config/logging.yaml",
    default_level: int = logging.INFO,
    log_dir: str = "logs"
) -> None:
    """Set up logging configuration."""
    
    # Create log directory if it doesn't exist
    Path(log_dir).mkdir(exist_ok=True)
    
    config_file = Path(config_path)
    
    if config_file.exists():
        with open(config_file, 'r') as f:
            logging_config = yaml.safe_load(f)
        logging.config.dictConfig(logging_config)
    else:
        logging.basicConfig(level=default_level)
        logging.warning(f"Logging config file not found: {config_path}. Using basic config.")

def get_logger(name: Optional[str] = None) -> logging.Logger:
    """Get a logger instance."""
    return logging.getLogger(name)
