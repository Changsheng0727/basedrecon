# frozen_string_literal: true

Dir[File.join(__dir__, "based_recon", "modules", "*.rb")].sort.each { |file| require file }
require_relative "based_recon/core"