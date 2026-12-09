# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "basedrecon"
  spec.version = "1.0.0"
  spec.authors = ["Mateus Vasconcelos"]
  spec.email = ["vas.mateus69@gmail.com"]

  spec.summary = "Modular OSINT, attack surface mapping, and digital forensics framework"
  spec.description = "BasedRecon is a modular OSINT, attack surface mapping, and digital forensics " \
                     "framework with an interactive CLI. It covers individual and corporate " \
                     "reconnaissance, network and web inspection, and file metadata forensics."
  spec.homepage = "https://github.com/iblamemateus/basedrecon"
  spec.required_ruby_version = ">= 3.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir["lib/**/*.rb", "bin/*", "data/**/*", "README.md", "README.pt-BR.md"]
  spec.bindir = "bin"
  spec.executables = ["basedrecon"]
  spec.require_paths = ["lib"]

  spec.add_dependency "tty-prompt", "~> 0.23", ">= 0.23.1"
  spec.add_dependency "tty-spinner"
  spec.add_dependency "exiftool", "~> 1.4", ">= 1.4.3"
  spec.add_dependency "phonelib", ">= 0.11.0"
  spec.add_dependency "puma"
  spec.add_dependency "rack"
  spec.add_dependency "rexml"
end
