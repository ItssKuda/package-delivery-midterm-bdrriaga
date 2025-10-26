require_relative "package"

class OvernightPackage < Package
  BASE_RATE = 5.00
  RATE_PER_KG = 2.50
  OVERNIGHT_FEE = 20.00

  def initialize(weight,origin_city,dest_city,sender_name,recipient_name)
    super(weight,origin_city,dest_city,sender_name,recipient_name)
  end

  def calculate_shipping_cost
    BASE_RATE + (weight * RATE_PER_KG) + OVERNIGHT_FEE
  end
end