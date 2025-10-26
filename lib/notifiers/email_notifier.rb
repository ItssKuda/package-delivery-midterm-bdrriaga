class EmailNotifier
  def initialize(email)
    @recipient_email = email
  end

  def send_update(shipment, event)
    puts format_message(shipment, event)
  end

  private

  def format_message(shipment, event)
    <<~EMAIL
      [Email to #{@recipient_email}]:
      Subject: Shipment Update - #{shipment.tracking_number}

      Your package has been updated:
      Status: #{event.status}
      Location: #{event.location}
      Time: #{event.timestamp}

      Track your package at: example.com/track/#{shipment.tracking_number}
      ---
    EMAIL
  end
end
