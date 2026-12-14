Pod::Spec.new do |s|
  s.name         = "EllipsePageControl"
  s.version      = "0.1.0"
  s.summary      = "A page control with an elliptical (pill-shaped) selected indicator."
  s.description  = <<-DESC
                   EllipsePageControl is a drop-in replacement for UIPageControl whose selected
                   indicator is a stretched ellipse. Supports custom sizes, colors, a background
                   image for the selected dot, Dark Mode, VoiceOver and Interface Builder.
                   DESC
  s.homepage     = "https://github.com/hackxhj/EllipsePageControl"
  s.license      = { :type => "MIT", :file => "LICENSE" }
  s.author       = { "hackxhj" => "643087041@qq.com" }
  s.platform     = :ios, "15.0"
  s.source       = { :git => "https://github.com/hackxhj/EllipsePageControl.git", :tag => s.version.to_s }
  s.source_files = "Sources/EllipsePageControl/**/*.{h,m}"
  s.public_header_files = "Sources/EllipsePageControl/include/*.h"
  s.frameworks   = "UIKit"
  s.requires_arc = true
end
