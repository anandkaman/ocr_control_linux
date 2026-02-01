#!/usr/bin/env python3
"""
Wine Temp Folder Cleanup Utility
Removes temporary files created by Wine/PDF24 to prevent disk space leaks
Run weekly via cron or manually
"""
import os
import shutil
import logging
from pathlib import Path

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


def get_wine_temp_folders():
    """Find Wine temp folders"""
    folders = []

    # Default Wine prefix
    default_wine = Path.home() / ".wine" / "drive_c" / "users"
    if default_wine.exists():
        for user_dir in default_wine.iterdir():
            temp_dir = user_dir / "Temp"
            if temp_dir.exists():
                folders.append(temp_dir)

    # Custom Wine prefix (if configured)
    wine_prefix = os.environ.get('WINEPREFIX')
    if wine_prefix:
        custom_temp = Path(wine_prefix) / "drive_c" / "users"
        if custom_temp.exists():
            for user_dir in custom_temp.iterdir():
                temp_dir = user_dir / "Temp"
                if temp_dir.exists() and temp_dir not in folders:
                    folders.append(temp_dir)

    return folders


def get_folder_size(folder_path):
    """Get total size of folder in MB"""
    total_size = 0
    try:
        for dirpath, dirnames, filenames in os.walk(folder_path):
            for filename in filenames:
                file_path = os.path.join(dirpath, filename)
                if os.path.exists(file_path):
                    total_size += os.path.getsize(file_path)
    except Exception as e:
        logger.warning(f"Error calculating size: {e}")

    return total_size / (1024 * 1024)  # Convert to MB


def cleanup_wine_temp(dry_run=False):
    """
    Clean Wine temp folders

    Args:
        dry_run: If True, only show what would be deleted without actually deleting
    """
    temp_folders = get_wine_temp_folders()

    if not temp_folders:
        logger.warning("No Wine temp folders found")
        return

    total_freed = 0

    for temp_dir in temp_folders:
        try:
            size_mb = get_folder_size(temp_dir)
            logger.info(f"Found Wine temp: {temp_dir} ({size_mb:.1f} MB)")

            if dry_run:
                logger.info(f"[DRY RUN] Would delete {size_mb:.1f} MB from {temp_dir}")
            else:
                # Remove all contents but keep the Temp folder itself
                for item in temp_dir.iterdir():
                    try:
                        if item.is_dir():
                            shutil.rmtree(item)
                        else:
                            item.unlink()
                    except Exception as e:
                        logger.warning(f"Could not delete {item}: {e}")

                logger.info(f"✓ Cleaned {size_mb:.1f} MB from {temp_dir}")

            total_freed += size_mb

        except Exception as e:
            logger.error(f"Error cleaning {temp_dir}: {e}")

    if dry_run:
        logger.info(f"\n[DRY RUN] Total that would be freed: {total_freed:.1f} MB")
    else:
        logger.info(f"\n✓ Total space freed: {total_freed:.1f} MB")


def cleanup_state_file():
    """Check and report on processing_state.json size"""
    state_file = Path(__file__).parent / "processing_state.json"

    if not state_file.exists():
        logger.info("No processing_state.json found")
        return

    size_kb = state_file.stat().st_size / 1024
    logger.info(f"processing_state.json size: {size_kb:.1f} KB")

    if size_kb > 1024:  # > 1 MB
        logger.warning(f"⚠ State file is large ({size_kb/1024:.1f} MB) - consider reviewing")


def main():
    import argparse

    parser = argparse.ArgumentParser(description='Clean Wine temp files and check system health')
    parser.add_argument('--dry-run', action='store_true', help='Show what would be deleted without deleting')
    parser.add_argument('--state-only', action='store_true', help='Only check state file size')

    args = parser.parse_args()

    logger.info("=" * 60)
    logger.info("Wine/PDF24 Cleanup Utility")
    logger.info("=" * 60)

    if args.state_only:
        cleanup_state_file()
    else:
        cleanup_wine_temp(dry_run=args.dry_run)
        logger.info("")
        cleanup_state_file()

    logger.info("=" * 60)
    logger.info("Cleanup complete")
    logger.info("=" * 60)


if __name__ == "__main__":
    main()
