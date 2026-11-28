#!/usr/bin/env ruby
# Remove only unsupported companion targets. Keep the Open in Slide action extension.
require 'xcodeproj'

project_path = 'Slide for Reddit.xcodeproj'
project = Xcodeproj::Project.open(project_path)
main = project.targets.find { |target| target.name == 'Slide for Reddit' }
abort 'Main app target not found' unless main

obsolete_pattern = /Apple Watch|Slide Widgets|WidgetConfigIntent|Slide Screenshot Automation/i
obsolete_targets = project.targets.select { |target| target.name.match?(obsolete_pattern) }
obsolete_names = obsolete_targets.map(&:name)
removed_products = obsolete_targets.map(&:product_reference).compact
puts "Removing unsupported targets: #{obsolete_names.inspect}"

# Remove dependencies and references to removed products from every retained target.
project.targets.each do |owner|
  owner.dependencies.dup.each do |dependency|
    if obsolete_targets.include?(dependency.target)
      owner.dependencies.delete(dependency)
      dependency.remove_from_project
    end
  end

  owner.build_phases.each do |phase|
    next unless phase.respond_to?(:files)

    phase.files.dup.each do |build_file|
      ref = build_file.file_ref
      display = [build_file.display_name, ref&.name, ref&.path].compact.join(' ')
      is_removed_product = ref && removed_products.include?(ref)
      is_removed_named_item = display.match?(obsolete_pattern) ||
        (display.match?(/\.appex/i) && !display.match?(/Open in Slide/i))
      next unless is_removed_product || is_removed_named_item

      puts "Removing #{owner.name} build reference: #{display}"
      phase.remove_build_file(build_file)
    end
  end
end

obsolete_targets.each(&:remove_from_project)

# Remove shared schemes that point at targets no longer in the project.
schemes_dir = File.join(project_path, 'xcshareddata', 'xcschemes')
if Dir.exist?(schemes_dir)
  Dir.glob(File.join(schemes_dir, '*.xcscheme')).each do |scheme|
    if File.basename(scheme).match?(obsolete_pattern)
      File.delete(scheme)
      puts "Removed obsolete scheme: #{File.basename(scheme)}"
    end
  end
end

# Apply iOS 12 deployment and disable signing for all remaining app/test targets.
project.targets.each do |target|
  target.build_configurations.each do |config|
    settings = config.build_settings
    settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    settings['ENABLE_USER_SCRIPT_SANDBOXING'] = 'NO'
    settings['CODE_SIGNING_ALLOWED'] = 'NO'
    settings['CODE_SIGNING_REQUIRED'] = 'NO'
    settings['CODE_SIGN_IDENTITY'] = ''
    settings['EXPANDED_CODE_SIGN_IDENTITY'] = ''
    settings['EXPANDED_CODE_SIGN_IDENTITY_NAME'] = ''
  end
end

# The main app and its retained action extension must both be arm64/iOS targets.
['Slide for Reddit', 'Open in Slide'].each do |name|
  target = project.targets.find { |candidate| candidate.name == name }
  next unless target
  target.build_configurations.each do |config|
    config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
  end
end

remaining = project.targets.map(&:name)
abort 'Open in Slide extension was unexpectedly removed' unless remaining.include?('Open in Slide')
abort "Obsolete targets remain: #{remaining.grep(obsolete_pattern).inspect}" unless remaining.grep(obsolete_pattern).empty?
project.save
puts "Remaining targets: #{remaining.inspect}"
