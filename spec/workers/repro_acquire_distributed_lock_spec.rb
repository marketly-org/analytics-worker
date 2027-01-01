# frozen_string_literal: true

require "spec_helper"

RSpec.describe Analytics::Lock::DistributedLock do
  let(:redis) do
    # A fake RedisClient that does not have a direct `set` method
    Class.new do
      def with
        yield(self)
      end

      def call(command, key, value, **opts)
        return true if command == :set && key.start_with?("lock:")
        false
      end

      def eval(_script, keys:, argv:)
        # Simulate release success
        1
      end
    end.new
  end

  subject(:lock) { described_class.new(redis: redis) }

  it "acquires and releases a lock using RedisClient with call instead of set" do
    expect {
      token = lock.acquire("test_lock")
      expect(token).to be_a(String)
      lock.release("test_lock", token)
    }.not_to raise_error
  end
}
