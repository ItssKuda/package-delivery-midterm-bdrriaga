class TrackingEvent
  attr_reader :status, :location, :timestamp, :notes

  def initialize(status, location, timestamp = Time.now, notes = nil)
    @status = status
    @location = location
    @timestamp = timestamp
    @notes = notes
  end

  def to_s
    "[#{timestamp}] #{status} at #{location}#{notes ? " - #{notes}" : ""}"
  end
end