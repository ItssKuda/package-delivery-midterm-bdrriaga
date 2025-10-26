require_relative "../shipment"


class SMSNotifier
  def initialize(phone_number)
    @phone_number = phone_number
  end

  def send_update(shipment, event)
    puts format_message(shipment, event)
  end

  private

  def format_message(shipment, event)
    "[SMS to #{@phone_number}] [#{event.timestamp}] Shipment #{shipment.tracking_number}: #{event.status} at #{event.location}"
  end
end

sms = SMSNotifier.new("+19015551234")
shipment = Shipment.new(package, sms)
shipment.add_tracking_event("picked_up", "Memphis, TN")
shipment.mark_delivered("Atlanta, GA")
