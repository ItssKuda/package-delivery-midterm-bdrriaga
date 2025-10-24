require_relative "tracking_event"


class Shipment 
  attr_reader :package, :tracking_events, :notifier, :delivered, :tracking_number

  def initialize (package, notifier = nil)
    @package = package
    @tracking_events = []
    @notifier = notifier
    @delivered = false
    @tracking_number = generate_tracking_number
  end

  def add_tracking_event(status, location, notes = nil, timestamp = Time.now)
    event = TrackingEvent.new(status, location, timestamp, notes)
    @tracking_events << event
    notify(event)
    event
  end

  def mark_delivered(location, notes = nil, timestamp = Time.now)
    return if @delivered
    add_tracking_event("delivered", location, notes, timestamp)
    @delivered = true
  end

  def current_status
    @tracking_events.empty? ? "not_yet_shipped" : @tracking_events.last.status
  end

  def history
    @tracking_events.map(&:to_s)
  end

  def estimated_shipping_cost
    @package.calculate_shipping_cost
  end

  private

  def generate_tracking_number
    timestamp = Time.now.to_i
    "TRK#{timestamp}#{rand(1000..9999)}"
  end

  def notify(event)
    @notifier&.send_update(self, event)
  end
end


