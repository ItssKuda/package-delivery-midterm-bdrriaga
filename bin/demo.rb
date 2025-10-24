# bin/demo.rb
# Run with: ruby bin/demo.rb  (from project root)

# --- Load classes ---
require_relative "../lib/packages/package"              # abstract base
require_relative "../lib/packages/standard_package"
require_relative "../lib/packages/express_package"
require_relative "../lib/packages/overnight_package"

require_relative "../lib/tracking_event"
require_relative "../lib/shipment"

# --- Build a few packages ---
standard = StandardPackage.new(
  2.5,                     # weight_kg
  "Memphis, TN",           # origin_city
  "Atlanta, GA",           # destination_city
  "Alice",                 # sender_name
  "Bob"                    # recipient_name
)

express = ExpressPackage.new(1.2, "Chicago, IL", "Austin, TX", "Carol", "Dave")
overnight = OvernightPackage.new(5.0, "Boston, MA", "Miami, FL", "Eve", "Frank")

# --- Make shipments (no notifier needed for this demo) ---
shipment1 = Shipment.new(standard)
shipment2 = Shipment.new(express)
shipment3 = Shipment.new(overnight)

# --- Add some tracking events ---
shipment1.add_tracking_event("picked_up", "Memphis, TN", "Left origin facility")
shipment1.add_tracking_event("in_transit", "Tupelo, MS")
shipment1.mark_delivered("Atlanta, GA", "Left at front desk")

shipment2.add_tracking_event("picked_up", "Chicago, IL")
shipment2.add_tracking_event("in_transit", "St. Louis, MO")

# --- Print a quick summary ---
def print_summary(shipment, label)
  puts "=== #{label} ==="
  puts "Tracking #: #{shipment.tracking_number}" if shipment.respond_to?(:tracking_number)
  puts "Current status: #{shipment.current_status}"
  puts "Estimated cost: #{shipment.estimated_shipping_cost}"
  puts "History:"
  shipment.history.each { |line| puts "  - #{line}" }
  puts
end

print_summary(shipment1, "Shipment 1 (Standard)")
print_summary(shipment2, "Shipment 2 (Express)")
print_summary(shipment3, "Shipment 3 (Overnight, no events yet)")
