require_relative "package"

class ExpressPackage < Package
  BASE_RATE = 5.00
  RATE_PER_KG = 2.50
  EXPRESS_MULTIPLIER = 1.5

  def initialize(weight,origin_city,dest_city,sender_name,recipient_name)
    super(weight,origin_city,dest_city,sender_name,recipient_name)
  end

  def calculate_shipping_cost
    (BASE_RATE + (weight * RATE_PER_KG)) * EXPRESS_MULTIPLIER
  end
end