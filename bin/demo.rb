require_relative "../lib/packages/package"
require_relative "../lib/packages/standard_package"
require_relative "../lib/packages/express_package"
require_relative "../lib/packages/overnight_package"

require_relative "../lib/tracking_event"
require_relative "../lib/shipment"

require_relative "../lib/notifiers/console_notifier"
require_relative "../lib/notifiers/sms_notifier"
require_relative "../lib/notifiers/email_notifier"

# --- Create sample packages ---
standard_pkg  = StandardPackage.new(2.5, "Memphis, TN",  "Atlanta, GA",   "Alice", "Bob")
express_pkg   = ExpressPackage.new(1.2,  "Chicago, IL",  "St. Louis, MO", "Eve",   "Frank")
overnight_pkg = OvernightPackage.new(3.0,"New York, NY", "Boston, MA",    "Grace", "Henry")

# --- Create notifiers ---
console_notifier = ConsoleNotifier.new
sms_notifier     = SMSNotifier.new("+19015551234")
email_notifier   = EmailNotifier.new("bob@example.com")

# --- Build shipments with different notifiers ---
shipment1 = Shipment.new(standard_pkg,  console_notifier)
shipment2 = Shipment.new(express_pkg,   sms_notifier)
shipment3 = Shipment.new(overnight_pkg, email_notifier)

# --- Add events (uncomment the sleeps if you want distinct timestamps) ---
shipment1.add_tracking_event("picked_up",  "Memphis, TN", "Left origin facility")
# sleep 1
shipment1.add_tracking_event("in_transit", "Tupelo, MS")
# sleep 1
shipment1.mark_delivered("Atlanta, GA", "Left at front desk")

shipment2.add_tracking_event("picked_up",  "Chicago, IL")
# sleep 1
shipment2.add_tracking_event("in_transit", "St. Louis, MO")

# Shipment 3 has no events yet (to show empty history)

def display_shipment_details(shipment, label)
  puts "\n=== #{label} ==="
  puts "Tracking #: #{shipment.tracking_number}"
  puts "Current status: #{shipment.current_status}"
  puts "Estimated cost: #{format('%.2f', shipment.estimated_shipping_cost)}"
  puts "History:"
  if shipment.history.empty?
    puts "  (no events yet)"
  else
    shipment.history.each { |line| puts "  - #{line}" }
  end
end

# --- Print summaries ---
display_shipment_details(shipment1, "Shipment 1 (Standard)")
display_shipment_details(shipment2, "Shipment 2 (Express)")
display_shipment_details(shipment3, "Shipment 3 (Overnight, no events yet)")

puts "\n✅ Demo complete."

