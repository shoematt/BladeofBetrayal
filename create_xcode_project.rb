#!/usr/bin/env ruby
require 'xcodeproj'

project_path = 'BladeofBetrayal.xcodeproj'
project = Xcodeproj::Project.new(project_path)

# Create main target
target = project.new_target(:application, 'BladeofBetrayal', :ios, '15.0')

# Configure build settings
target.build_configurations.each do |config|
  config.build_settings['PRODUCT_NAME'] = 'BladeofBetrayal'
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.conjuredrealms.bladeofbetrayal'
  config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  config.build_settings['CLANG_CXX_LANGUAGE_STANDARD'] = 'c++17'
  config.build_settings['CLANG_ENABLE_OBJC_ARC'] = 'YES'
end

project.save
