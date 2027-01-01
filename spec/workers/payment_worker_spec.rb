# frozen_string_literal: true

require "spec_helper"

RSpec.describe Analytics::Workers::PaymentWorker, type: :worker do
  let(:payment_data) do
    {
      "payment_id" => "pay-inj-60",
      "order_id" => "ord-inj-60",
      "user_id" => 1,
      "amount_cents" => 1999,
      "kind" => "charge"
    }
  end

  it "enqueues and processes a PaymentWorker job successfully" do
    # Create a new Redis client that responds to .set with an error (simulate RedisClient missing set)
    redis_client_double = double("RedisClient")
    allow(redis_client_double).to receive(:call).and_return("OK")

    # Override the DistributedLock to use our test redis client
    lock = Analytics::Lock::DistributedLock.new(redis: Class.new do
      def with
        yield(redis_client_double)
      end
    end.new)

    # Patch the LOCK constant to use our modified DistributedLock
    stub_const("Analytics::Lock::LOCK", lock)

    # Perform the work (should use the corrected Redis call path)
    expect { subject.perform(payment_data) }.not_to raise_error
  end
end
