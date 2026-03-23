require 'httparty'

class CryptoClient
  BASE_URL = "https://api.coingecko.com/api/v3/simple/price"

  def self.fetch_prices(coins, retries = 3)
    sleep 1
    ids = coins.join(',')
    response = HTTParty.get("#{BASE_URL}?ids=#{ids}&vs_currencies=usd")
    if response.code == 200
      data = response.parsed_response
      result = {}
      coins.each { |coin| result[coin] = data[coin] ? data[coin]["usd"] : nil }
      result
    elsif response.code == 429 && retries > 0
      puts "Rate limit atingido, tentando novamente em 10 segundos..."
      sleep 10
      fetch_prices(coins, retries - 1)
    else
      puts "Erro na API: #{response.code}"
      {}
    end
  rescue => e
    puts "Exceção: #{e.message}"
    retries > 0 ? fetch_prices(coins, retries - 1) : {}
  end
end