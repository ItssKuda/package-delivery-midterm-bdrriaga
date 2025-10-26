# -------------------------------------------------------------------
# Test Suite for the Shipment class
# Covers initialization, adding events, delivery, status, history,
# cost delegation, and notifier integration.
# -------------------------------------------------------------------

require_relative "../lib/shipment"
require_relative "../lib/tracking_event"

RSpec.describe Shipment do
  # Dummy package class to avoid depending on real package subclasses
  class DummyPackage
    def calculate_shipping_cost
      12.34
    end
  end

  let(:package)  { DummyPackage.new }
  let(:notifier) { nil }

  # ----------------------------------------------------------
  # Test 1: Initialization
  # Ensures shipment starts clean with correct defaults.
  # ----------------------------------------------------------
  describe "#initialize" do
    it "stores the package, initializes with empty history, delivered=false, and a tracking number" do
      s = Shipment.new(package)
      expect(s.package).to be(package)               # stores package
      expect(s.tracking_events).to be_empty          # no events yet
      expect(s.delivered).to be false                # not delivered
      expect(s.tracking_number).to start_with("TRK") # tracking # generated
    end
  end

  # ----------------------------------------------------------
  # Test 2: Adding tracking events
  # Verifies new events are added and attributes are correct.
  # ----------------------------------------------------------
  describe "#add_tracking_event" do
    it "creates and appends a TrackingEvent with correct attributes" do
      s = Shipment.new(package)
      t = Time.new(2025, 10, 22, 12, 0, 0, "+00:00")

      event = s.add_tracking_event("picked_up", "Memphis, TN", "Scanned", t)

      expect(s.tracking_events.size).to eq(1)          # event stored
      expect(event.status).to eq("picked_up")          # correct data
      expect(event.location).to eq("Memphis, TN")
      expect(event.notes).to eq("Scanned")
      expect(event.timestamp).to eq(t)
    end

    # ------------------------------------------------------
    # Test 3: Notifier Integration
    # Ensures notifier.send_update is called after adding an event.
    # ------------------------------------------------------
    it "calls send_update on notifier when present" do
      fake_notifier = double("Notifier", send_update: nil)
      s = Shipment.new(package, fake_notifier)

      s.add_tracking_event("picked_up", "Memphis, TN")

      expect(fake_notifier).to have_received(:send_update)
        .with(s, an_instance_of(TrackingEvent))
    end

    # ------------------------------------------------------
    # Test 4: Safe with no notifier
    # Verifies code doesn’t crash if no notifier is provided.
    # ------------------------------------------------------
    it "does nothing when no notifier is provided" do
      s = Shipment.new(package, nil)
      expect { s.add_tracking_event("picked_up", "Memphis, TN") }
        .not_to raise_error
    end
  end

  # ----------------------------------------------------------
  # Test 5: Current status
  # Returns 'not_yet_shipped' if empty; else last event status.
  # ----------------------------------------------------------
  describe "#current_status" do
    it 'returns "not_yet_shipped" when there are no events' do
      s = Shipment.new(package)
      expect(s.current_status).to eq("not_yet_shipped")
    end

    it "returns the latest event status if events exist" do
      s = Shipment.new(package)
      s.add_tracking_event("picked_up", "Memphis, TN")
      s.add_tracking_event("in_transit", "Tupelo, MS")
      expect(s.current_status).to eq("in_transit")
    end
  end

  # ----------------------------------------------------------
  # Test 6: Mark delivered
  # Adds a 'delivered' event, updates status & flag.
  # ----------------------------------------------------------
  describe "#mark_delivered" do
    it "adds a delivered event and sets delivered flag true" do
      s = Shipment.new(package)
      s.mark_delivered("Atlanta, GA", "Left at front desk")

      expect(s.delivered).to be true                 # flag flips
      expect(s.current_status).to eq("delivered")    # status updates
      expect(s.tracking_events.last.status).to eq("delivered")
      expect(s.tracking_events.last.location).to eq("Atlanta, GA")
    end

    # ------------------------------------------------------
    # Test 7: Idempotency
    # Ensures calling mark_delivered twice doesn’t duplicate event.
    # ------------------------------------------------------
    it "is idempotent (calling twice adds no duplicate events)" do
      s = Shipment.new(package)
      s.mark_delivered("Atlanta, GA")
      count = s.tracking_events.count
      s.mark_delivered("Atlanta, GA")
      expect(s.tracking_events.count).to eq(count)
    end
  end

  # ----------------------------------------------------------
  # Test 8: History
  # Confirms history returns formatted event strings.
  # ----------------------------------------------------------
  describe "#history" do
    it "returns formatted strings from all tracking events" do
      s = Shipment.new(package)
      s.add_tracking_event("picked_up", "Memphis, TN", "Scan")
      s.add_tracking_event("in_transit", "Tupelo, MS")

      lines = s.history
      expect(lines.length).to eq(2)
      expect(lines.first).to include("picked_up at Memphis, TN")
      expect(lines.last).to include("in_transit at Tupelo, MS")
    end
  end

  # ----------------------------------------------------------
  # Test 9: Cost delegation
  # Ensures Shipment uses the package’s cost calculation.
  # ----------------------------------------------------------
  describe "#estimated_shipping_cost" do
    it "delegates cost calculation to package" do
      s = Shipment.new(package)
      expect(s.estimated_shipping_cost).to eq(12.34)
    end
  end
end

