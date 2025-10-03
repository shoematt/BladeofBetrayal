cmake_minimum_required(VERSION 3.20)
project(BladeofBetrayal CXX C OBJCXX)

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_OBJCXX_STANDARD 14)

# iOS specific settings
set(CMAKE_OSX_DEPLOYMENT_TARGET "15.0" CACHE STRING "Minimum iOS deployment version")
set(CMAKE_XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2")
set(CMAKE_XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "com.conjuredrealms.bladeofbetrayal")
set(CMAKE_XCODE_ATTRIBUTE_CODE_SIGN_STYLE "Automatic")
set(CMAKE_XCODE_ATTRIBUTE_DEVELOPMENT_TEAM "" CACHE STRING "Development Team ID")

# Include directories - updated for new structure
include_directories(
    thirdparty
    src/engine/database
    src/engine/math
    src/engine/graphics
    src/engine/utility
    src/engine/sound
    src/engine/input
    thirdparty/Tremor
    src/game
    src/game/ai
    src/game/tutorial
    src/platform/ios
)

# Add compiler definitions to fix Boost issues
add_definitions(-DBOOST_NO_CXX11_SCOPED_ENUMS)

# Source files - iOS wrapper
set(IOS_SOURCES
    src/platform/ios/main.m
    src/platform/ios/AppDelegate.mm
    src/platform/ios/GameViewController.mm
    src/platform/ios/GameBridge.mm
    src/platform/ios/s3e_stub.mm
)

# Main source
file(GLOB SOURCE_FILES src/*.cpp)

# Engine sources
file(GLOB_RECURSE ENGINE_SOURCES src/engine/*/*.cpp src/engine/*/*.c src/engine/*/*.mm)

# Game sources - organized subdirectories
file(GLOB_RECURSE GAME_SOURCES
    src/game/entities/*.cpp
    src/game/ai/*.cpp
    src/game/tutorial/*.cpp
    src/game/levels/*.cpp
    src/game/ui/*.cpp
    src/game/weapons/*.cpp
)

# Get all root game files
file(GLOB GAME_ROOT_ALL src/game/*.cpp)

# Get list of organized files (basenames only) to exclude
file(GLOB_RECURSE ORGANIZED_FILES src/game/entities/*.cpp)
set(ORGANIZED_BASENAMES "")
foreach(OFILE ${ORGANIZED_FILES})
    get_filename_component(BASENAME ${OFILE} NAME)
    list(APPEND ORGANIZED_BASENAMES ${BASENAME})
endforeach()

# Filter out root files that have duplicates in organized subdirectories
foreach(RFILE ${GAME_ROOT_ALL})
    get_filename_component(BASENAME ${RFILE} NAME)
    list(FIND ORGANIZED_BASENAMES ${BASENAME} INDEX)
    if(INDEX EQUAL -1)
        # Not a duplicate - include it
        list(APPEND GAME_SOURCES ${RFILE})
    endif()
endforeach()

# Explicitly exclude BoB.cpp
list(FILTER GAME_SOURCES EXCLUDE REGEX ".*/BoB\\.cpp$")

# Third party sources
file(GLOB_RECURSE THIRDPARTY_SOURCES
    thirdparty/zlib/*.c
    thirdparty/Tremor/*.c
)

# Exclude example files and minigzip (has its own main())
list(FILTER THIRDPARTY_SOURCES EXCLUDE REGEX ".*example\\.c$")
list(FILTER THIRDPARTY_SOURCES EXCLUDE REGEX ".*minigzip\\.c$")

# All sources
set(ALL_SOURCES
    ${IOS_SOURCES}
    ${SOURCE_FILES}
    ${ENGINE_SOURCES}
    ${GAME_SOURCES}
    ${THIRDPARTY_SOURCES}
)

# Create executable
add_executable(BladeofBetrayal MACOSX_BUNDLE ${ALL_SOURCES})

# Frameworks
target_link_libraries(BladeofBetrayal
    "-framework UIKit"
    "-framework GLKit"
    "-framework QuartzCore"
    "-framework OpenGLES"
    "-framework AVFoundation"
    "-framework CoreGraphics"
    "-framework Foundation"
)

# Info.plist
set_target_properties(BladeofBetrayal PROPERTIES
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/src/platform/ios/Info.plist"
    XCODE_ATTRIBUTE_INFOPLIST_FILE "${CMAKE_CURRENT_SOURCE_DIR}/src/platform/ios/Info.plist"
)

# Copy data files to app bundle
add_custom_command(TARGET BladeofBetrayal POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/data-ipad/data.edf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/data.edf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/data-ipad/main.HGF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/main.HGF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/cutscene.hff"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/cutscene.hff"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/menu selected font.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/menu selected font.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/gothic10.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/gothic10.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/gothic10r.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/gothic10r.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/gothic12.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/gothic12.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/pGreen.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/pGreen.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/pRed.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/pRed.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/pYellow.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/pYellow.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/pBlue.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/pBlue.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/bankgothic.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/bankgothic.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/arial20.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/arial20.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/arial20w.HFF"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/arial20w.HFF"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level1b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level1b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level1f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level1f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level2b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level2b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level2f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level2f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level3b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level3b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level3f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level3f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level4b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level4b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level4f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level4f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level5b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level5b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level5f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level5f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level6b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level6b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level6f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level6f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level7b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level7b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level7f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level7f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level8b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level8b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level8f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level8f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level9b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level9b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level9f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level9f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level10b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level10b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level10f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level10f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level11b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level11b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level11f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level11f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level12b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level12b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level12f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level12f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level13b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level13b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level13f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level13f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level14b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level14b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level14f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level14f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level15b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level15b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level15f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level15f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level16b.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level16b.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level16f.htf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level16f.htf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level1.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level1.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level2.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level2.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level3.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level3.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level4.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level4.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level5.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level5.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level6.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level6.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level7.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level7.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level8.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level8.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level9.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level9.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level10.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level10.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level11.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level11.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level12.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level12.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/A/level13.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level13.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/B/level14.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level14.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/C/level15.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level15.hlf"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_SOURCE_DIR}/assets/levels/level16.hlf"
        "$<TARGET_FILE_DIR:BladeofBetrayal>/level16.hlf"
)
