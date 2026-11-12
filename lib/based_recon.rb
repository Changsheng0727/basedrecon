# frozen_string_literal: true

Dir.glob(File.join(__dir__, "modules", "**", "*.rb")).sort.each { |file| require file }
require_relative "based_recon/core"