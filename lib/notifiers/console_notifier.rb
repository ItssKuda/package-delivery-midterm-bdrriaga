class ConsoleNotifier

  def send_update(shipment,event)
    puts format_message(shipment, event)
  end

  private

  def format_message(shipment,event)
    "📦 [#{event.timestamp}] Shipment #{shipment.tracking_number}: #{event.status} at #{event.location}"
  end
end

