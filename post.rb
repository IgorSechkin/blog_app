require 'net/smtp'
require 'optparse'
require 'open3'
require 'openssl'
# require_relative './codir'



options = {}
OptionParser.new do |opts|
  opts.on("--email_from  EMAIL_FROM", "Email_from") do |email_from|
    options[:email_from] = email_from
  end

  opts.on("--email_to EMAIL_TO", "Email_to") do |email_to|
    options[:email_to] = email_to
  end

  opts.on("--sub SUB", "Sub") do |sub|
    options[:sub] = sub
  end

  opts.on("--msg MSG", "Msg") do |msg|
    options[:msg] = msg
  end

end.parse!

email_from = options[:email_from]
email_to = options[:email_to]
subj = options[:sub].gsub("+", " ")
msg = options[:msg].gsub("+", " ")

full_message = "From: #{email_from}\nTo: #{email_to}\nMIME-Version: 1.0\nContent-type: text/plain; charset=utf-8\nSubject: #{subj}\n\n#{msg}\n."

# cert_name = [
# %w[CN localhost],
# ]

# key_name = [
# %w[KN localhost],
# ]


Net::SMTP.start("localhost", 25) do |smtp|
  smtp.sendmail full_message, "#{email_from}","#{email_to}"
end

# :SSLCertName => cert_name,
# :SSLKeyName => key_name


# smtp_server = 'localhost'
# smtp_port = 25 # Порт для SSL/TLS
# smtp_host = 'mymail.ua'
# smtp_user = 'user@mymail.ua'
# smtp_password = '26seka05'
# recipient = 'recipient@example.com'

# # Создание SSL-контекста

# # mydestination = $myhostname, igor-Vostro-3560, localhost.localdomain, localhost
# # myhostname = igor-Vostro-3560


# ssl_context = OpenSSL::SSL::SSLContext.new
# ssl_context.verify_mode = OpenSSL::SSL::VERIFY_PEER
# # ssl_context.verify_hostname = ''

# # Отправка письма
# begin
#   Net::SMTP.start("igor-Vostro-3560", 25, "igor-Vostro-3560","", ssl_context) do |smtp|
    
#     message = <<~END_OF_MESSAGE
#       From: Отправитель <#{smtp_user}>
#       To: Получатель <#{recipient}>
#       Subject: Тест SSL/TLS

#       Это тестовое письмо, отправленное через net/smtp с SSL/TLS.
#     END_OF_MESSAGE

#     smtp.send_message message, smtp_user, recipient
#     puts 'Письмо успешно отправлено!'
#   end
# rescue StandardError => e
#   puts "Ошибка при отправке письма: #{e.message}"
# end