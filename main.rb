require_relative 'lib/api_client'
require 'terminal-table'
require 'colorize'

puts "Verificando preços...".yellow

preco = CryptoClient.fetch_price("bitcoin")

if preco.nil?
  puts "Erro ao buscar preço. Verifique sua conexão ou tente novamente.".red
  exit 1
end

table = Terminal::Table.new do |t|
  t << ['Moeda', 'Preço (USD)']
  t.add_separator
  t << ['Bitcoin', "$#{preco}".green]
end

puts table