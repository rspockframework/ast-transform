# frozen_string_literal: true

# The gem's dependencies and the repo's toolchain, for d3mlabs' dev tool:
# the Ruby pin is provisioned (shadowenv) for `dev` commands; the gem rows
# are rendered into ast_transform.gemspec's `# dev:dependencies` region
# (the `runtime` group, which the ast-transform target consumes) and the
# Gemfile (every other group), and locked into Gemfile.lock. Contributors
# without dev use the committed renders and .ruby-version.
require "dev/deps"

Dev::Deps.define do
  ruby "4.0.6", tap: "d3mlabs/d3mlabs"

  # What the gem runs on. parser provides the runtime AST vocabulary
  # (Parser::AST::Node/Processor, Source::Buffer/Map); parsing itself goes
  # through prism's translation layer. unparser >= 0.8: static_local_variables:
  # (0.7 interface) + the prism-based round-trip verification parser required
  # for Ruby >= 3.4 syntax.
  group :runtime do
    gem "parser", ">=3.3"
    gem "prism", ">=1.5"
    gem "unparser", ">=0.8"
  end

  group :test do
    gem "minitest", "^5.14"
    gem "minitest-reporters", "^1.4"
    gem "rake", "^13.0"
    gem "simplecov", "^0.22"
    gem "simplecov-lcov", "^0.9"
  end

  group :style do
    gem "rubocop-shopify", "^3.0", require: false
  end

  # bin/console
  group :console do
    gem "pry", ">=0.14"
  end
end
