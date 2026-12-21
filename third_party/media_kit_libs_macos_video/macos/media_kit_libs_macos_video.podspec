# libmpv for Screen One on macOS: Frameworks/Mpv.xcframework, assembled by
# libmpv/build_libmpv.sh when CocoaPods reads this file (third_party/README.md).
here = File.dirname(File.realpath(__FILE__))
unless system('/bin/bash', File.join(here, 'libmpv', 'build_libmpv.sh'), File.join(here, 'Frameworks'))
  raise 'media_kit_libs_macos_video: libmpv could not be assembled, see the lines above.'
end

Pod::Spec.new do |s|
  s.name                = 'media_kit_libs_macos_video'
  s.version             = '1.1.4'
  s.summary             = 'libmpv for Screen One on macOS.'
  s.description         = 'A recent libmpv, from the LGPL build of MPVKit, for package:media_kit.'
  s.homepage            = 'https://github.com/Ieandre/screen-one'
  s.license             = { :type => 'MPL-2.0', :file => '../LICENSE' }
  s.author              = 'Screen One contributors'
  s.source              = { :path => '.' }
  s.source_files        = 'Classes/**/*'
  s.dependency 'FlutterMacOS'
  s.vendored_frameworks = 'Frameworks/Mpv.xcframework'
  s.platform            = :osx, '12.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version       = '5.0'
end
