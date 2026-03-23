require 'sinatra'
require 'sinatra/reloader' if development?
require_relative 'lib/api_client'
require 'json'

# Lista de moedas (adicione quantas quiser)
COINS = [
  'bitcoin', 'ethereum', 'cardano', 'dogecoin',
  'ripple', 'litecoin', 'polkadot', 'solana',
  'matic-network', 'chainlink', 'stellar', 'uniswap'
]

# Cache simples
CACHE = {}
CACHE_EXPIRY = 60 # segundos

get '/' do
  # Verifica cache
  if CACHE[:prices] && CACHE[:timestamp] > Time.now - CACHE_EXPIRY
    @precos = CACHE[:prices]
  else
    prices = CryptoClient.fetch_prices(COINS)
    @precos = {}
    COINS.each { |coin| @precos[coin] = prices[coin] }
    CACHE[:prices] = @precos
    CACHE[:timestamp] = Time.now
  end
  erb :index
end

get '/historical/:coin' do
  coin = params[:coin]
  days = params[:days].to_i || 30
  sleep 0.5
  url = "https://api.coingecko.com/api/v3/coins/#{coin}/market_chart?vs_currency=usd&days=#{days}"
  response = HTTParty.get(url)
  if response.code == 200
    prices = response.parsed_response['prices']
    content_type :json
    { timestamps: prices.map { |p| p[0] }, prices: prices.map { |p| p[1] } }.to_json
  else
    status 500
    { error: 'Failed to fetch historical data' }.to_json
  end
end