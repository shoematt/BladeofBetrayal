#!/usr/bin/env python3
"""
Script to update #include directives after reorganizing codebase structure.
Old structure → New structure:
- Engines/ → src/engine/
- Bob/AIEngine/ → src/game/ai/
- Bob/Tutorial/ → src/game/tutorial/
- Bob/ → src/game/ (with subdirs)
- iOS/ → src/platform/ios/
- source/ → src/
"""

import os
import re
from pathlib import Path
from typing import Dict, List, Tuple

# Base directory
BASE_DIR = Path("/Users/shoemam/Documents/Developer/shoematt/BladeofBetrayal/src")

# Build a filename -> path mapping for faster lookups
FILE_MAP = {}

# Statistics
stats = {
    'files_scanned': 0,
    'files_modified': 0,
    'includes_updated': 0,
    'unresolved': []
}

def calculate_relative_path(from_file: Path, to_file: Path) -> str:
    """Calculate relative path from one file to another."""
    from_dir = from_file.parent

    # Get relative path
    try:
        rel_path = os.path.relpath(to_file, from_dir)
        # Ensure forward slashes
        rel_path = rel_path.replace('\\', '/')
        return rel_path
    except ValueError:
        # Different drives on Windows
        return None

def find_new_location(old_include: str) -> str:
    """
    Map old include paths to new locations.
    Returns the new path segment that should be used.
    """
    # Normalize the path
    old_include = old_include.replace('\\', '/')

    # Remove leading path separators for pattern matching
    path_lower = old_include.lower()

    # Pattern replacements for directory mappings
    mappings = [
        # Engines/ mappings - note: directories are capitalized in actual structure
        (r'(\.\./)*(engines/input/)', r'engine/Input/'),
        (r'(\.\./)*(engines/graphics/)', r'engine/Graphics/'),
        (r'(\.\./)*(engines/sound/)', r'engine/Sound/'),
        (r'(\.\./)*(engines/utility/)', r'engine/Utility/'),
        (r'(\.\./)*(engines/math/)', r'engine/Math/'),
        (r'(\.\./)*(engines/database/)', r'engine/Database/'),
        (r'(\.\./)*(engines/)', r'engine/'),

        # iOS mappings
        (r'(\.\./)*(ios/)', r'platform/ios/'),

        # AIEngine mappings
        (r'(\.\./)*(aiengine/)', r'game/ai/'),

        # Tutorial mappings
        (r'(\.\./)*(tutorial/)', r'game/tutorial/'),

        # Bob/ mappings - more specific
        (r'(\.\./)*(bob/aiengine/)', r'game/ai/'),
        (r'(\.\./)*(bob/tutorial/)', r'game/tutorial/'),
        (r'(\.\./)*(bob/)', r'game/'),
    ]

    # Try each mapping
    for pattern, replacement in mappings:
        result = re.sub(pattern, replacement, old_include, flags=re.IGNORECASE)
        if result != old_include:
            # Remove any remaining ../ at the start
            # We'll recalculate the correct relative path later
            result = re.sub(r'^(\.\./)+(.*)', r'\2', result)
            return result

    return old_include

def build_file_map():
    """Build a mapping of filenames to their paths for fast lookup."""
    for root, dirs, files in os.walk(BASE_DIR):
        # Skip thirdparty
        if 'thirdparty' in root:
            continue
        for file in files:
            file_lower = file.lower()
            full_path = Path(root) / file
            # Store multiple matches if they exist (we'll use the first one found)
            if file_lower not in FILE_MAP:
                FILE_MAP[file_lower] = full_path

def find_file_in_src(filename: str) -> Path:
    """Find a file anywhere under src directory."""
    filename_lower = filename.lower()
    return FILE_MAP.get(filename_lower)

def process_include(include_line: str, current_file: Path) -> Tuple[str, bool]:
    """
    Process a single include line and return the updated line and whether it changed.
    """
    # Preserve trailing newline
    has_newline = include_line.endswith('\n')
    line_to_process = include_line.rstrip('\n')

    # Extract the include path - handle both "" and <>
    match = re.match(r'(\s*#include\s+)([<"])(.*?)([>"])(.*)', line_to_process)
    if not match:
        return include_line, False

    prefix, open_delim, include_path, close_delim, suffix = match.groups()
    original_path = include_path

    # Skip system includes and thirdparty
    if open_delim == '<' or 'thirdparty' in include_path.lower():
        return include_line, False

    # Check if this looks like an old-style include we need to update
    path_lower = include_path.lower()
    needs_update = any([
        'engines/' in path_lower,
        'aiengine/' in path_lower,
        'ios/' in path_lower,
        'tutorial/' in path_lower,
        'bob/' in path_lower,
        '../source/' in path_lower,
    ])

    if not needs_update:
        return include_line, False

    # Map to new structure (without relative paths)
    new_path_segment = find_new_location(include_path)

    # Extract just the filename
    filename = os.path.basename(new_path_segment)

    # Try to find the file in the new structure
    target_file = find_file_in_src(filename)

    if target_file is None:
        stats['unresolved'].append(f"{current_file}: {include_path} (file not found: {filename})")
        return include_line, False

    # Calculate correct relative path from current file to target
    rel_path = calculate_relative_path(current_file, target_file)

    if rel_path is None:
        stats['unresolved'].append(f"{current_file}: {include_path} (path calculation failed)")
        return include_line, False

    # Build new include line with preserved newline
    new_line = f'{prefix}{open_delim}{rel_path}{close_delim}{suffix}'
    if has_newline:
        new_line += '\n'

    return new_line, True

def process_file(file_path: Path) -> int:
    """Process a single file and return number of includes updated."""
    try:
        with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
            lines = f.readlines()
    except Exception as e:
        print(f"Error reading {file_path}: {e}")
        return 0

    modified = False
    changes_count = 0
    new_lines = []

    for line in lines:
        if '#include' in line:
            new_line, changed = process_include(line, file_path)
            new_lines.append(new_line)
            if changed:
                modified = True
                changes_count += 1
                print(f"  {file_path.name}: {line.strip()} -> {new_line.strip()}")
        else:
            new_lines.append(line)

    if modified:
        try:
            with open(file_path, 'w', encoding='utf-8', errors='ignore') as f:
                f.writelines(new_lines)
            stats['files_modified'] += 1
        except Exception as e:
            print(f"Error writing {file_path}: {e}")
            return 0

    return changes_count

def main():
    """Main function to process all files."""
    print("Starting include path updates...")
    print(f"Base directory: {BASE_DIR}")
    print()

    # Build file map first for fast lookups
    print("Building file index...")
    build_file_map()
    print(f"Indexed {len(FILE_MAP)} files")
    print()

    # Find all source files
    extensions = ['.h', '.cpp', '.m', '.mm']
    files_to_process = []

    for root, dirs, files in os.walk(BASE_DIR):
        # Skip thirdparty
        if 'thirdparty' in root:
            continue

        for file in files:
            if any(file.endswith(ext) for ext in extensions):
                files_to_process.append(Path(root) / file)

    print(f"Found {len(files_to_process)} source files to process")
    print()

    # Process each file
    for file_path in sorted(files_to_process):
        stats['files_scanned'] += 1
        changes = process_file(file_path)
        stats['includes_updated'] += changes

    # Print summary
    print()
    print("=" * 80)
    print("SUMMARY")
    print("=" * 80)
    print(f"Files scanned: {stats['files_scanned']}")
    print(f"Files modified: {stats['files_modified']}")
    print(f"Include directives updated: {stats['includes_updated']}")
    print()

    if stats['unresolved']:
        print(f"Unresolved includes: {len(stats['unresolved'])}")
        print()
        print("Details:")
        for item in stats['unresolved'][:20]:  # Show first 20
            print(f"  {item}")
        if len(stats['unresolved']) > 20:
            print(f"  ... and {len(stats['unresolved']) - 20} more")
    else:
        print("All includes resolved successfully!")

if __name__ == "__main__":
    main()
