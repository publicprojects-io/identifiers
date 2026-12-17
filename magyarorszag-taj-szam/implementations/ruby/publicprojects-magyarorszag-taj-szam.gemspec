# frozen_string_literal: true

require_relative "lib/publicprojects/magyarorszag_taj_szam/version"

Gem::Specification.new do |spec|
  spec.name = "publicprojects-magyarorszag-taj-szam"
  spec.version = PublicProjects::MagyarorszagTajSzam::VERSION
  spec.authors = ["Joel Parker Henderson"]
  spec.email = ["joel@joelparkerhenderson.com"]
  spec.summary = "Validate the Social Security Identification Sign (TAJ) of Hungary: format, embedded date and check digit where published."
  spec.description = "The Ruby twin of the Rust crate magyarorszag-taj-szam: validate the Social Security Identification Sign (TAJ) of Hungary (Társadalombiztosítási Azonosító Jel (TAJ)) with the same rules, error kinds and worked examples. No dependencies."
  spec.homepage = "https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/ruby"
  spec.licenses = ["MIT", "Apache-2.0", "BSD-3-Clause", "GPL-2.0-only", "GPL-3.0-only", "OGL-UK-3.0", "CC-BY-SA-4.0"]
  spec.required_ruby_version = ">= 3.0"
  spec.metadata = {
    "source_code_uri" => "https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/ruby",
    "documentation_uri" => "https://github.com/publicprojects-io/magyarorszag-taj-szam/blob/main/implementations/ruby/spec/index.md",
    "rubygems_mfa_required" => "true"
  }
  spec.files = Dir.glob(["lib/**/*.rb", "README.md", "LICENSE.md", "LICENSES/**/*", "spec/index.md"], base: __dir__)
  spec.require_paths = ["lib"]
end
