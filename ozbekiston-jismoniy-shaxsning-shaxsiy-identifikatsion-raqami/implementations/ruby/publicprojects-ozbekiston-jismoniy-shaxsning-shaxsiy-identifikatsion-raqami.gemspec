# frozen_string_literal: true

require_relative "lib/publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami/version"

Gem::Specification.new do |spec|
  spec.name = "publicprojects-ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami"
  spec.version = PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::VERSION
  spec.authors = ["Joel Parker Henderson"]
  spec.email = ["joel@joelparkerhenderson.com"]
  spec.summary = "Validate the Personal Identification Number of an Individual (PINFL) of Uzbekistan: format, embedded date and check digit where published."
  spec.description = "The Ruby twin of the Rust crate ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami: validate the Personal Identification Number of an Individual (PINFL) of Uzbekistan (Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR)) with the same rules, error kinds and worked examples. No dependencies."
  spec.homepage = "https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/ruby"
  spec.licenses = ["MIT", "Apache-2.0", "BSD-3-Clause", "GPL-2.0-only", "GPL-3.0-only", "OGL-UK-3.0", "CC-BY-SA-4.0"]
  spec.required_ruby_version = ">= 3.0"
  spec.metadata = {
    "source_code_uri" => "https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/ruby",
    "documentation_uri" => "https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/blob/main/implementations/ruby/spec/index.md",
    "rubygems_mfa_required" => "true"
  }
  spec.files = Dir.glob(["lib/**/*.rb", "README.md", "LICENSE.md", "LICENSES/**/*", "spec/index.md"], base: __dir__)
  spec.require_paths = ["lib"]
end
