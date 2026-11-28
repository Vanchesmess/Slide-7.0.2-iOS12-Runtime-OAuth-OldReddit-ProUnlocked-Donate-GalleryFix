#!/usr/bin/env ruby
# Source compatibility fixes for the iOS 12 deployment target with Xcode 16 SDK.

# UIFontPickerViewControllerDelegate exists only from iOS 13.
font_file = 'Slide for Reddit/SettingsFont.swift'
if File.exist?(font_file)
  source = File.binread(font_file)
  unless source.match?(/@available\(iOS 13\.0, \*\)\s*\nextension SettingsFont: UIFontPickerViewControllerDelegate/)
    changed = source.sub(/^extension SettingsFont: UIFontPickerViewControllerDelegate \{/, "@available(iOS 13.0, *)\nextension SettingsFont: UIFontPickerViewControllerDelegate {")
    abort 'Could not locate SettingsFont delegate extension' if changed == source
    File.binwrite(font_file, changed)
    puts 'Marked UIFontPickerViewControllerDelegate extension iOS 13+' 
  end
else
  abort "Missing #{font_file}"
end

# Disambiguate Starscream's WebSocket from Network.WebSocket in newer SDKs.
socket_file = 'Slide for Reddit/LiveThreadViewController.swift'
source = File.binread(socket_file)
changed = source.gsub(/(?<![.\w])WebSocket(?=\?|\s*\()/, 'Starscream.WebSocket')
if changed != source
  File.binwrite(socket_file, changed)
  puts 'Qualified Starscream.WebSocket references'
end

# This build has no iCloud container entitlement. Return before constructing CKContainer.
app_delegate = 'Slide for Reddit/AppDelegate.swift'
source = File.binread(app_delegate)
%w[saveToiCloud fetchFromiCloud].each do |method_name|
  pattern = /(^[ \t]*func #{Regexp.escape(method_name)}\([^\n]*\{\n)/
  if source.match?(pattern)
    match = source.match(pattern)
    following = source[match.end(0), 32].to_s
    unless following.start_with?("        return\n")
      source.sub!(pattern) { |matched| matched + "        return\n" }
    end
  elsif !source.match?(/func #{Regexp.escape(method_name)}\s*\(/)
    abort "Could not find #{method_name} in AppDelegate.swift"
  end
end
File.binwrite(app_delegate, source)
puts 'Disabled iCloud fetch/save entry points for unsigned build without iCloud entitlements'

# Remove redundant parsing/logging of OAuth credentials from URL callbacks.
source = File.binread(app_delegate)
source.gsub!(/^[ \t]*print\([^\n]*\burl\b[^\n]*\)[ \t]*\n/i, '')
source.gsub!(/^[ \t]*print\(result\)[ \t]*\n/, '')
source.sub!(/\n\s*let parameters: \[String: String\] = url\.getKeyVals\(\)!\n\s*\n\s*if let code = parameters\["code"\], let state = parameters\["state"\] \{.*?\n\s*\}\n\s*\n(?=\s*return OAuth2Authorizer\.sharedInstance\.receiveRedirect)/m, "\n")
File.binwrite(app_delegate, source)

website_file = 'Slide for Reddit/WebsiteViewController.swift'
website_source = File.binread(website_file)
website_source.gsub!(/^[ \t]*print\(result\)[ \t]*\n/, '')
File.binwrite(website_file, website_source)
puts 'Removed OAuth callback URL/token logging'
