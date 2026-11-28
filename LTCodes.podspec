Pod::Spec.new do |s|
  s.name          = 'LTCodes'
  s.version       = '0.1.0'
  s.summary       = 'Validate Lithuanian personal codes, company codes, VAT numbers and IBANs.'
  s.description   = <<-DESC
    LTCodes checks Lithuanian personal codes (asmens kodas, including the birth date),
    company codes, VAT numbers (PVM mokėtojo kodas) and IBANs. No dependencies; the same
    rules and shared test vectors as the Rust, JavaScript and C versions of ltcodes.
  DESC
  s.homepage      = 'https://kokybiskasvetaine.lt/'
  s.license       = { :type => 'MIT', :file => 'LICENSE' }
  s.author        = { 'Justas' => 'info@kokybiskasvetaine.lt' }
  s.source        = { :git => 'https://github.com/ello-lithuania/ltcodes.git', :tag => "swift-v#{s.version}" }
  s.swift_versions = ['5.0']
  s.ios.deployment_target = '13.0'
  s.osx.deployment_target = '10.15'
  s.source_files  = 'swift/Sources/LTCodes/**/*.swift'
end
