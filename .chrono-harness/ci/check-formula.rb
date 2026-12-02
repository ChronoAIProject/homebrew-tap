# frozen_string_literal: true

# Exercise the tap's Ruby through the Homebrew DSL boundary. The build and
# installed binary are represented by their calls and observed return values.
class Formula
  class UnexpectedOutput < StandardError; end
  class BuildFailed < StandardError; end
  class Bin
    def initialize(calls)
      @calls = calls
    end

    def to_s
      "/test/bin"
    end

    def install(name)
      @calls << [:install, name]
    end
  end

  attr_accessor :version, :outputs, :fail_build
  attr_reader :calls

  def self.desc(_value); end
  def self.homepage(_value); end
  def self.url(_value); end
  def self.sha256(_value); end
  def self.license(_value); end
  def self.head(_url, branch:); end

  def self.depends_on(dependency)
    @dependency = dependency
  end

  def self.build_dependency
    @dependency
  end

  def self.test(&block)
    define_method(:run_formula_test, &block)
  end

  def initialize
    @calls = []
  end

  def system(*arguments)
    calls << arguments
    raise BuildFailed if fail_build
  end

  def bin
    Bin.new(calls)
  end

  def shell_output(command)
    calls << command
    outputs.fetch(command)
  end

  def assert_equal(expected, actual)
    raise UnexpectedOutput, "expected #{expected.inspect}, got #{actual.inspect}" unless expected == actual
  end

  def assert_match(expected, actual)
    raise UnexpectedOutput, "expected #{actual.inspect} to include #{expected.inspect}" unless actual.include?(expected)
  end
end

require_relative "../../Formula/gh-app"

def expect(expected, actual)
  raise "expected #{expected.inspect}, got #{actual.inspect}" unless expected == actual
end

def expect_failure(error)
  yield
  raise "expected #{error}"
rescue error
  nil
end

def formula_for(version)
  GhApp.new.tap { |formula| formula.version = version }
end

expect({ "go" => :build }, GhApp.build_dependency)
%w[0.2.0 12.3.4].each do |version|
  formula = formula_for(version)
  formula.install
  expect([["make", "VERSION=v#{version}", "build"], [:install, "gh-app"]], formula.calls)

  formula = formula_for(version)
  formula.fail_build = true
  expect_failure(Formula::BuildFailed) { formula.install }
  expect([["make", "VERSION=v#{version}", "build"]], formula.calls)

  version_command = "/test/bin/gh-app version"
  help_command = "/test/bin/gh-app help"
  outputs = { version_command => "v#{version}\n", help_command => "Usage: gh-app help\n" }
  formula = formula_for(version)
  formula.outputs = outputs
  formula.run_formula_test
  expect([version_command, help_command], formula.calls)

  { version_command => "dev\n", help_command => "wrong executable\n" }.each do |command, output|
    formula = formula_for(version)
    formula.outputs = outputs.merge(command => output)
    expect_failure(Formula::UnexpectedOutput) { formula.run_formula_test }
  end
end

puts "gh-app formula build and test behavior passed"
