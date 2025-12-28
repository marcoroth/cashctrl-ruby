# frozen_string_literal: true

require_relative "lib/cashctrl/version"

Gem::Specification.new do |spec|
  spec.name = "cashctrl"
  spec.version = Cashctrl::VERSION
  spec.authors = ["Marco Roth"]
  spec.email = ["marco.roth@intergga.ch"]

  spec.summary = "Ruby client for the CashCtrl Swiss accounting software API."
  spec.description = spec.summary
  spec.homepage = "https://github.com/marcoroth/cashctrl-ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/marcoroth/cashctrl-ruby"
  spec.metadata["changelog_uri"] = "https://github.com/marcoroth/cashctrl-ruby/releases"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir[
    "{lib,sig,exe}/**/*",
    "README.md",
    "cashctrl.gemspec",
    "LICENSE.txt"
  ]

  spec.bindir = "exe"
  spec.executables = ["cashctrl-mcp"]
  spec.require_paths = ["lib"]

  spec.add_dependency "bigdecimal"
  spec.add_dependency "dotenv"
  spec.add_dependency "faraday", "~> 2.0"
  spec.add_dependency "rexml"
  spec.add_dependency "ruby_llm", "~> 1.0"
end
