# Uncomment the next line to define a global platform for your project
platform :ios, '12.0'
inhibit_all_warnings!
target 'Slide for Reddit' do
  # Comment the next line if you're not using Swift and don't want to use dynamic frameworks
  use_frameworks!
  # Pods for Slide for Reddit

  pod 'reddift', :git =>  'https://github.com/ccrama/reddift'
  pod 'MKColorPicker', :git => 'https://github.com/ccrama/MKColorPicker'
  pod 'LicensesViewController', '~> 0.7.0'
  pod 'OpalImagePicker'
  pod 'MaterialComponents/ActivityIndicator'
  pod 'MaterialComponents/ProgressView'
  pod 'SwiftEntryKit', :git => 'https://github.com/ccrama/SwiftEntryKit'
  pod 'SubtleVolume'
  pod 'SDCAlertView', :git => 'https://github.com/ccrama/SDCAlertView'
  pod 'MTColorDistance'
  pod 'SwiftLinkPreview', '~> 3.0.1'
  pod 'DTCoreText', :git => 'https://github.com/Cocoanetics/DTCoreText'
  pod 'RLBAlertsPickers', :git => 'https://github.com/ccrama/Alerts-Pickers'
  pod 'Alamofire', '~> 4.3'
  pod 'SwiftyJSON', :git => 'https://github.com/ccrama/SwiftyJSON.git', :branch => 'hotfix-xcode12'
  pod "YoutubePlayer-in-WKWebView", "~> 0.3.0"
  pod 'TGPControls'

  target 'Slide for RedditTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'Slide for RedditUITests' do
    inherit! :search_paths
    # Pods for testing
  end

  post_install do |installer|
    installer.pods_project.targets.each do |target|
    	target.build_configurations.each do |config|
     	 config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    	end
        if [
          'HTMLSpecialCharacters',
          'MiniKeychain',
          'RLBAlertsPickers',
          'SwiftLinkPreview'
        ].include? target.name
            target.build_configurations.each do |config|
                config.build_settings['SWIFT_VERSION'] = '4.2'
            end
        end
    end

    # Xcode 16 / iOS 12 compatibility settings for legacy pods.
    legacy_swift_versions = {
      'HTMLSpecialCharacters' => '4.2',
      'MiniKeychain' => '4.2',
      'RLBAlertsPickers' => '4.2',
      'SwiftLinkPreview' => '4.0',
      'TGPControls' => '4.0',
      'QuickLayout' => '4.0',
      'MKColorPicker' => '4.0'
    }
    installer.pods_project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
        config.build_settings['SWIFT_VERSION'] = legacy_swift_versions[target.name] || '5.0'
        config.build_settings['SWIFT_STRICT_CONCURRENCY'] = 'minimal'
        config.build_settings['GCC_TREAT_WARNINGS_AS_ERRORS'] = 'NO'
        config.build_settings['SWIFT_TREAT_WARNINGS_AS_ERRORS'] = 'NO'
      end
    end

    # SDCAlertView's Transition identifier collides with UIViewController.Transition
    # in the modern SDK. Scope the rename to this pod only.
    sdc_dir = File.join(installer.sandbox.root, 'SDCAlertView')
    if Dir.exist?(sdc_dir)
      Dir.glob(File.join(sdc_dir, '**', '*.swift')).each do |file|
        source = File.binread(file)
        patched = source.gsub(/\bTransition\b/, 'SDCTransition')
        File.binwrite(file, patched) if patched != source
      end
    end

    # Apply the maintained OAuth/runtime-configuration patch to the pinned Reddift pod.
    reddift_config = File.join(installer.sandbox.root, 'reddift', 'framework', 'Model', 'Config.swift')
    unless File.exist?(reddift_config) && File.read(reddift_config).include?('reddift.oauth.client_id')
      patch_file = File.join(__dir__, 'patches', 'reddift-oauth.patch')
      pod_path = File.join(installer.sandbox.root, 'reddift')
      raise 'Missing patches/reddift-oauth.patch' unless File.exist?(patch_file)
      Dir.chdir(pod_path) do
        raise 'Failed to apply Reddift OAuth patch' unless system('patch', '-p1', '-i', patch_file)
      end
    end
  end

end

pod 'SwiftLint'
