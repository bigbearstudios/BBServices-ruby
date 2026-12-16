# frozen_string_literal: true

require 'spec_helper'

# Service.run, Service.run! and the ServiceProvider methods forward their arguments to the
# service's initialize via (*args, **kwargs). How Ruby forwards those has changed between
# versions (an empty **kwargs, a trailing hash, keywords to a method that takes none), so these
# specs use services with strict initialize signatures, to make a wrong forward raise or show
# up as a wrong value instead of being absorbed by default parameters.
RSpec.describe 'argument forwarding to #initialize' do
  def service_class(&initializer)
    Class.new(BBServices::Service) do
      attr_reader :received

      define_method(:initialize, &initializer)

      def on_run; end
      def on_run!; end
    end
  end

  let(:no_args) { service_class { @received = :nothing } }
  let(:positional) { service_class { |one, two| @received = [one, two] } }
  let(:optional) { service_class { |one = :default| @received = one } }
  let(:keywords) { service_class { |one:, two: :default| @received = { one: one, two: two } } }
  let(:options_hash) { service_class { |options| @received = options } }
  let(:mixed) { service_class { |one, two: :default| @received = [one, two] } }

  let(:provider) { BaseServiceProviderTestController.new }

  shared_examples 'forwards its arguments' do
    it 'forwards nothing to an initialize that takes nothing' do
      expect(call.(no_args).received).to eq(:nothing)
    end

    it 'does not turn no arguments into an empty hash' do
      expect(call.(optional).received).to eq(:default)
    end

    it 'forwards positional arguments' do
      expect(call.(positional, 1, 2).received).to eq([1, 2])
    end

    it 'forwards keyword arguments' do
      expect(call.(keywords, one: 1).received).to eq({ one: 1, two: :default })
      expect(call.(keywords, one: 1, two: 2).received).to eq({ one: 1, two: 2 })
    end

    it 'forwards a positional hash' do
      expect(call.(options_hash, { a: 1 }).received).to eq({ a: 1 })
    end

    it 'forwards keywords to an initialize that takes one positional hash' do
      expect(call.(options_hash, a: 1).received).to eq({ a: 1 })
    end

    it 'forwards positional and keyword arguments together' do
      expect(call.(mixed, 1, two: 2).received).to eq([1, 2])
    end

    it 'forwards positional arguments with no keywords' do
      expect(call.(mixed, 1).received).to eq([1, :default])
    end

    it 'still runs the service' do
      expect(call.(no_args)).to be_ran
    end

    it 'passes the block on to be called when the service has run' do
      expect { |block| call.(no_args, &block) }.to yield_with_args(an_instance_of(no_args))
    end
  end

  describe 'Service.run' do
    let(:call) { ->(klass, *args, **kwargs, &block) { klass.run(*args, **kwargs, &block) } }

    include_examples 'forwards its arguments'
  end

  describe 'Service.run!' do
    let(:call) { ->(klass, *args, **kwargs, &block) { klass.run!(*args, **kwargs, &block) } }

    include_examples 'forwards its arguments'
  end

  describe 'ServiceProvider#create_service' do
    let(:call) do
      ->(klass, *args, **kwargs, &block) { provider.create_service(klass, *args, **kwargs).tap { |s| s.run(&block) } }
    end

    include_examples 'forwards its arguments'
  end

  describe 'ServiceProvider#run_service' do
    let(:call) { ->(klass, *args, **kwargs, &block) { provider.run_service(klass, *args, **kwargs, &block) } }

    include_examples 'forwards its arguments'
  end

  describe 'ServiceProvider#run_service!' do
    let(:call) { ->(klass, *args, **kwargs, &block) { provider.run_service!(klass, *args, **kwargs, &block) } }

    include_examples 'forwards its arguments'
  end

  describe 'calling the methods the way a user would' do
    it 'forwards when the call has literal arguments' do
      expect(positional.run(1, 2).received).to eq([1, 2])
      expect(keywords.run(one: 1).received).to eq({ one: 1, two: :default })
      expect(mixed.run(1, two: 2).received).to eq([1, 2])
      expect(no_args.run.received).to eq(:nothing)
      expect(provider.run_service(keywords, one: 1).received).to eq({ one: 1, two: :default })
    end
  end
end
