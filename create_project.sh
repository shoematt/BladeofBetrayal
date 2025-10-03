#!/bin/bash

# Create a CMakeLists.txt that Xcode can use
cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.20)
project(BladeofBetrayal CXX C OBJCXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_OBJCXX_STANDARD 17)

# iOS specific settings
set(CMAKE_OSX_DEPLOYMENT_TARGET "15.0" CACHE STRING "Minimum iOS deployment version")
set(CMAKE_XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2")
set(CMAKE_XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "com.conjuredrealms.bladeofbetrayal")
set(CMAKE_XCODE_ATTRIBUTE_CODE_SIGN_STYLE "Automatic")
set(CMAKE_XCODE_ATTRIBUTE_DEVELOPMENT_TEAM "" CACHE STRING "Development Team ID")

# Include directories
include_directories(
    thirdparty
    Engines/Database
    Engines/Math  
    Engines/Graphics
    Engines/Utility
    Engines/Sound
    Engines/Input
    thirdparty/Tremor
    Bob
    Bob/Tutorial
    iOS
)

# Source files - iOS wrapper
set(IOS_SOURCES
    iOS/main.m
    iOS/AppDelegate.mm
    iOS/GameViewController.mm
    iOS/GameBridge.mm
)

# Main source
file(GLOB SOURCE_FILES source/*.cpp)

# Engine sources
file(GLOB_RECURSE ENGINE_SOURCES Engines/*/*.cpp Engines/*/*.c)

# Game sources
file(GLOB_RECURSE BOB_SOURCES Bob/*.cpp Bob/*.c)

# Third party sources  
file(GLOB_RECURSE THIRDPARTY_SOURCES 
    thirdparty/zlib/*.c
    thirdparty/Tremor/*.c
)

# All sources
set(ALL_SOURCES
    ${IOS_SOURCES}
    ${SOURCE_FILES}
    ${ENGINE_SOURCES}
    ${BOB_SOURCES}
    ${THIRDPARTY_SOURCES}
)

# Create executable
add_executable(BladeofBetrayal MACOSX_BUNDLE ${ALL_SOURCES})

# Frameworks
target_link_libraries(BladeofBetrayal
    "-framework UIKit"
    "-framework Metal"
    "-framework MetalKit"
    "-framework QuartzCore"
    "-framework AVFoundation"
    "-framework CoreGraphics"
    "-framework Foundation"
)

# Info.plist
set_target_properties(BladeofBetrayal PROPERTIES
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/iOS/Info.plist"
    XCODE_ATTRIBUTE_INFOPLIST_FILE "${CMAKE_CURRENT_SOURCE_DIR}/iOS/Info.plist"
)

EOF

chmod +x create_project.sh
