"""Main execution script for the ML project."""

import click
from pathlib import Path
from src.utils.config import config
from src.utils.logger import setup_logging, get_logger

# Setup logging
setup_logging()
logger = get_logger(__name__)

@click.group()
def cli():
    """ML Project CLI."""
    pass

@cli.command()
@click.option('--config-file', default='config/config.yaml', help='Path to configuration file')
def train(config_file):
    """Train the model."""
    logger.info("Starting model training...")
    
    # Import here to avoid circular imports
    from src.training.train import main as train_main
    
    try:
        train_main(config_file)
        logger.info("Training completed successfully!")
    except Exception as e:
        logger.error(f"Training failed: {e}")
        raise

@cli.command()
@click.option('--model-path', required=True, help='Path to trained model')
@click.option('--data-path', required=True, help='Path to test data')
def evaluate(model_path, data_path):
    """Evaluate the model."""
    logger.info("Starting model evaluation...")
    
    from src.training.evaluate import main as evaluate_main
    
    try:
        evaluate_main(model_path, data_path)
        logger.info("Evaluation completed successfully!")
    except Exception as e:
        logger.error(f"Evaluation failed: {e}")
        raise

if __name__ == '__main__':
    cli()
