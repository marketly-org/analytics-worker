require "spec_helper"

RSpec.describe Analytics::Workers::PaymentWorker, type: :worker do
  let(:worker) { described_class.new }

  it "acquires and releases distributed lock during perform" do
    lock = instance_double("Analytics::Lock::DistributedLock")
    allow(lock).to receive(:with_locks).and_yield

    stub_const("Analytics::Lock::LOCK", lock)

    expect do
      worker.perform({"payment_id" => "pay-inj-61", "order_id" => "ord-inj-61", "user_id" => 1, "amount_cents" => 1999, "kind" => "charge"})
    end.not_to raise_error

    expect(lock).to have_received(:with_locks).once
  end
end
