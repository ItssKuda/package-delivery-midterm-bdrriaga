require_relative "package"

class Package
  attr_reader :weight, :origin_city, :destination_city, :sender_name, :recipient_name

  def initialize(weight,origin_city,dest_city,sender_name,recipient_name)
    @weight = weight
    @origin_city = origin_city
    @destination_city = destination_city
    @sender_name = sender_name
    @recipient_name = recipient_name
  end

  def calculate_shipping_cost
    raise NotImplementedError
  end
end