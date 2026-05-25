require 'erb'
require 'drb'
require 'open3'
require 'json'
require 'rack'
require 'rack/multipart'
require 'stringio'
require 'cgi'
# require 'mime/types'


# запускаем сервер drb
Thread.new {
  
      system("ruby serv_drb.rb")
}




class App
  
  attr_accessor :body, :env_type, :sock, :path_info, :type, :content, :headers

  def initialize()
    
    @mutex = Thread::Mutex.new
    # @type = Type_struct.new("text/html", "text/css", "image/gif", "text/css", "text/css", "application/json", "text/javascript", "application/octet-stream", "application/wasm")
    
  end

  def call(env)

    # Dir.chdir("./")
    
    # client drb
    DRb.start_service
    @ro = DRbObject.new_with_uri("druby://localhost:9000")

    # env.each{|en| p en}

    @multipart_params = Rack::Multipart.parse_multipart(env)
    # if @multipart_params != nil
    #   @ro.send(:get_multipart_params, @multipart_params) 
    # end


    @request = Rack::Request.new(env)
    # если это запустить в таком виде он блокирует все другие запросы (но очень хорош) не понял как работать с запросом от javascript
    # if @request.post?
    #   @ro.send(:get_params, @request.params) 
    # end

    # p @request.params
    
    @path_info = env["REQUEST_PATH"]
    @env_type = env["HTTP_SEC_FETCH_DEST"]
    @env_meth = env["REQUEST_METHOD"]
    @sock = env["puma.socket"]

    @env_params = env["rack.input"].read
    code = CGI.unescape(@env_params)
    # картинка
    # Проверяем, запрашивает ли пользователь картинку
    
    # if @request.path =~ /\w+\.(?:png|jpeg|jpg)/
    #   file_path = ::File.join(__dir__, 'assets/img', @request.path.chomp) # Путь к файлу на сервере
      
    #   # if ::File.exist?(file_path)
    #   #   return Rack::Files.new(file_path).call(env)
    #   # else
    #   #   return [404, { 'Content-Type' => 'text/plain' }, ['Image not found']]
    #   # end

    #   if ::File.exist?(file_path)
    #     # Определяем тип файла
    #     mime_type = MIME::Types.type_for(file_path).first.to_s || 'image/gif'
    #     data = Rack::Files.new(file_path)
    #     p data
    #     # Возвращаем тело ответа как Rack::File (позволяет стримить)
    #     [
    #       200, 
    #       { 'Content-Type' => mime_type }, 
    #       Rack::Files.new(file_path)
    #       # [File.binread(file_path)]
    #     ]
    #   else
    #     [404, { 'Content-Type' => 'text/plain' }, ['Not Found']]
    #   end

    # end

    # отправляем на сервер drb параметры
    if @env_meth == 'POST'
      if @multipart_params != nil
        # для загрузки картинок
        @ro.send(:set_params, @multipart_params) 
      else
        if @path_info == "/user_podpiska" || @path_info == "/user_delete_podpiska"# идет через javascript в формате json
          params = JSON.parse(code)
          @ro.send(:set_params, params) 
        else
          @ro.send(:set_params, parse(code)) # в формате string
        end
      end
    elsif @env_meth == 'GET'
      # это для пагинации идет запрос через <a> но с параметром ( <li class="page-item" ><a class="page-link" href="?page=<%= num %>"><%= num %></a></li> )
      # @request.params может отправлять все за исключением javascript (но это не точно)
      @ro.send(:set_params, @request.params) if !@request.params.empty?
    end
    
    # отправляем на сервер drb куки
    if env["HTTP_COOKIE"] != nil
      @ro.send(:set_cookie, parse_cookie(env["HTTP_COOKIE"]))
    end

    
    [200, {"content-type" => "#{get_content_type(@env_type)}"}, [get_template{get_block_template(@path_info)}] ]
    
    
  end

  private

  def get_template
    return ERB.new(IO.read('template.html.erb')).result(binding) if block_given?
  end

  def get_block_template(arg)

    file = arg.delete("/").chomp if arg != nil
    
    # if file != "" && file != nil
    #   # поиск файла в текущуй директории
    #   find_comm = "find . -type f -name #{file}"
    #   # find_comm = "find . -name #{file}"
    #   fstdout, fstderr, fstatus = Open3.capture3(find_comm)
    # end
    
    if file =~ /\w+\.(?:png|jpeg|jpg|avi|mp4|xml|mp3|ico|css|xml|js|json|txt|csv|wasm|jquery|html.erb|html)/

      # content_file = File.binread(fstdout.chomp)
      content_file = @ro.send(:read_file, file)
      str = "HTTP/1.1 200 OK\r\nContent-Type: #{get_content_type(@env_type)}\r\nContent-Length: #{content_file.size}\r\n\r\n#{content_file}"
      @sock.write str
      @sock.close
      # return content_file
    # elsif file =~ /\?page=(\d+)/
    #   p file
    #   if @request != nil
    #     @ro.send(:get_params, @request) 
    #   end
    elsif file =~ /\D+\.(?:php)/
      file = File.binread(fstdout.chomp)
      # str = "HTTP/1.1 200 OK\r\nContent-Type: application/octet-stream\r\nContent-Length: #{file.size}\r\n\r\n#{file}"
      # str = system("php .#{file}")
      @sock.write system("php .#{file}")
    elsif file == ""
      File.read("public/index.html.erb")
    elsif file =~ /\D+\.(?:html)/
      File.binread(fstdout.chomp)
    elsif file == "users" || file == "form_new_user" || file == "new_user" || file == "user_podpiska" || file == "user_delete_podpiska" ||
          file == "session" || file == "form_login" || file == "user_delete" || file == "user_select" || file == "add_contacts" ||
          file == "user_update" || file == "profile" || file == "logout" || file == "form_update" || file == "robkab" || file == "create_post" ||
          file == "form_comment" || file == "create_comment" || file == "add_user_photo" || file == "add_post_photo" || file == "delete_post" ||
          file == "send_post" || file == "form_post"
          
          # если с этим url и методом get есть параметры  /  для пагинации
          # if @request.get?
          #   @ro.send(:get_params, @request.params)  if !@request.params.empty?
          # end
          @ro.send(file.to_sym)

    # elsif file == "user_podpiska" 
    #   # use_podpiska осуществляется через javascript (все, что идет через javascript)
    #   p " @env_params = #{@env_params}"
    #   @ro.send(file.to_sym, @env_params) 
    elsif file =~ /([^=]+)=([^;]+)/
      # для javascript не принимает с параметром HttpOnly;
      @sock.write "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nSet-Cookie: #{arg}; Path=/; secure; SameSite=none;"
      # @sock.write"HTTP/1.1 200 OK\r\nContent-Type: text/css\r\nSet-Cookie: #{arg}; Path=/; HttpOnly; secure; SameSite=Lax;"
    else

    end

  end

  def get_content_type(arg)
    if arg == "document"
      return "text/html"
    elsif arg == "style"
      return "text/css"
    elsif arg == "image"
      return "image/jpeg"
    elsif arg == "audio"
      return "audio/mpeg"
    elsif arg == "video"
      return "video/mp4"
    elsif arg == "manifest"
      return "application/json"
    elsif arg == "script"
      return "text/javascript"
    elsif arg == "empty"
      return "application/xml; charset=utf-8"
    else
      return "application/wasm"
    end

  end

  def parse_cookie(str)
    a = []
    arr_str = str.split("; ")
    for line in arr_str
      h = line.split("=")
      a << h
    end
    return a.to_h
  end

  def parse(str)
    a = []
    # перекодировать данные
    # code = CGI.unescape(str)
    str.gsub!("%40", "@")
    arr_str = str.split("&")

    for line in arr_str
      h = line.split("=")
      if h.size == 2
        a << h
      end
    end
    return a.to_h
  end

end

# ============================================================

class UsersApp
  def call(env)
    @env_params = env["rack.input"].read
    DRb.start_service
    @ro = DRbObject.new_with_uri("druby://localhost:9000")
    
    # p resp = ERB.new(@ro.send(env["REQUEST_PATH"].delete("/"), @env_params)).result(binding)
    resp = @ro.send(env["REQUEST_PATH"].delete("/"), @env_params) 
    return [200, {"content-type" => "text/html"}, ["#{resp}"]]
  end
end