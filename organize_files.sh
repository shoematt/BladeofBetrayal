#!/bin/bash

# Script to organize Blade of Betrayal source files into new structure
BASE="/Users/shoemam/Documents/Developer/shoematt/BladeofBetrayal"

# Create directory structure
mkdir -p "$BASE/src/game/ai"
mkdir -p "$BASE/src/game/tutorial"
mkdir -p "$BASE/src/game/entities/player"
mkdir -p "$BASE/src/game/entities/enemies"
mkdir -p "$BASE/src/game/entities/projectiles"
mkdir -p "$BASE/src/game/weapons"
mkdir -p "$BASE/src/game/ui"
mkdir -p "$BASE/src/game/levels"

# Copy AI Engine files
echo "Copying AI files..."
cp -v "$BASE/Bob/AIEngine/"* "$BASE/src/game/ai/" 2>/dev/null

# Copy Tutorial files
echo "Copying Tutorial files..."
cp -v "$BASE/Bob/Tutorial/"* "$BASE/src/game/tutorial/" 2>/dev/null

# Copy player entity files
echo "Copying Player files..."
cp -v "$BASE/Bob/Player"*.* "$BASE/src/game/entities/player/" 2>/dev/null
cp -v "$BASE/Bob/IPlayer"*.* "$BASE/src/game/entities/player/" 2>/dev/null

# Copy enemy entity files
echo "Copying Enemy files..."
cp -v "$BASE/Bob/Enemy"*.* "$BASE/src/game/entities/enemies/" 2>/dev/null
cp -v "$BASE/Bob/GEnemies"*.* "$BASE/src/game/entities/enemies/" 2>/dev/null

# Copy projectile files
echo "Copying Projectile files..."
cp -v "$BASE/Bob/Projectile"*.* "$BASE/src/game/entities/projectiles/" 2>/dev/null
cp -v "$BASE/Bob/Grenade"*.* "$BASE/src/game/entities/projectiles/" 2>/dev/null

# Copy weapon files
echo "Copying Weapon files..."
cp -v "$BASE/Bob/Weapon"*.* "$BASE/src/game/weapons/" 2>/dev/null

# Copy UI files
echo "Copying UI files..."
cp -v "$BASE/Bob/Menu"*.* "$BASE/src/game/ui/" 2>/dev/null
cp -v "$BASE/Bob/"*"MenuPage"*.* "$BASE/src/game/ui/" 2>/dev/null
cp -v "$BASE/Bob/"*"Display"*.* "$BASE/src/game/ui/" 2>/dev/null
cp -v "$BASE/Bob/TransitionScreen"*.* "$BASE/src/game/ui/" 2>/dev/null
cp -v "$BASE/Bob/MeterBar"*.* "$BASE/src/game/ui/" 2>/dev/null
cp -v "$BASE/Bob/ProgressMeter"*.* "$BASE/src/game/ui/" 2>/dev/null

# Copy level files
echo "Copying Level files..."
cp -v "$BASE/Bob/Level"*.* "$BASE/src/game/levels/" 2>/dev/null

# Copy remaining game files to src/game/
echo "Copying remaining game files..."
cd "$BASE/Bob"
for file in *.h *.cpp; do
    if [ -f "$file" ]; then
        # Skip if already copied to subdirectory
        if ! ls "$BASE/src/game/"*"/$file" 2>/dev/null | grep -q .; then
            cp -v "$file" "$BASE/src/game/"
        fi
    fi
done

echo "File organization complete!"
echo ""
echo "Directory structure:"
find "$BASE/src" -type d | sort
