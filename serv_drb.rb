require 'drb'
require 'erb'
require 'open3'
require 'sqlite3'
require 'json'
require 'cgi'
require 'digest'
require 'fileutils'
require 'rack/multipart'
require 'stringio'
require 'rack'
require 'action_view'
require 'action_view/helpers'
require 'active_support/all'

require 'find'
# пагинация
require 'kaminari'
require 'kaminari/helpers/helper_methods'
require 'pagy'



class Tag
    
    def self.type_tag(tag, attr={})
        tag_str = ""
        attr.map(){|k, v| tag_str += "#{k}=\"#{v}\""}
        return "<#{tag} #{tag_str}><div>#{yield}</div></#{tag}>" if block_given?
    end
    def self.button(value, attr={})
       
        return "<form action=\"#{attr[:action]}\" method=\"#{attr[:method]}\">
                  <input type=\"text\" name=\"#{attr[:name]}\" value=\"#{attr[:context]}\" hidden>
                  <input type=\"submit\" value=\"#{value}\">
                </form>"
    end
end

class MyService < Tag

  include ActionView::Helpers::NumberHelper
  include ActionView::Helpers::DateHelper
  include ActionView::Helpers::TagHelper
  include ActionView::Helpers::FormHelper
  include ActionView::Helpers::AssetTagHelper
  include ActionView::Helpers::FormTagHelper
  include ActionView::Helpers::FormOptionsHelper
  include Kaminari::Helpers::HelperMethods
  include Pagy::HelperLoader

  attr_accessor :cookie, :params, :multipart_params
  def initialize()
    @user = nil
    @users = nil
    @user_array = nil
    @cookie = nil
    @params = nil
    @cook = nil
    @user_post = nil
    @data = nil
    @form_update = nil

  end

  # ==============block cookie=================================
  def set_cookie(cook)
    @cookie = cook
  end
  # ==============block params=================================
  def set_params(params)
    # p "params in get_params = #{params}"

    # code = CGI.unescape(params)
    # распарсить str в хэш
    # @params = parse(code)
# ------------------------------------------
    # if !request.params.empty?
    #   @params = request.params
    # end
    @params = params
  end

  # def get_multipart_params(multipart_params)
  #   p multipart_params
  #   if !multipart_params.empty?
  #     @multipart_params = multipart_params
  #   end
  # end

  def read_file(file)
    # поиск файла в текущуй директории
    find_comm = "find . -type f -name #{file}"
    stdout, stderr, status = Open3.capture3(find_comm)
    # if status.success?
    #   STDOUT.flush #для опустошения буфера вывода.
    #   STDOUT.sync = true
    #   File.umask(0200) #определяет начальные разрешения для всех созданных им файлов.
    #   str = File.binread(stdout.chomp) 
    # else
    #   puts "Error: #{stderr}"
    # end
# ==================================================================
    if status.success?
      STDOUT.flush #для опустошения буфера вывода.
      STDOUT.sync = true
      File.umask(0200) #определяет начальные разрешения для всех созданных им файлов.

      path = File.expand_path(stdout.chomp) #expand_path преобразует относительное путевое имя в абсолютный путь.

      str = File.binread(path)
      # str = Rack::Files.new(path)
      # input = File.new(path)
      # str = input.sysread(input.size)
      # input.close
    else
      puts "Error: #{stderr}"
    end
# ==================================================================
    # path = findfiles("./", file.chomp)
    # STDOUT.flush #для опустошения буфера вывода.
    # STDOUT.sync = true
    # File.umask(0200) #определяет начальные разрешения для всех созданных им файлов.

    # path_exp = File.expand_path(path[0]) #expand_path преобразует относительное путевое имя в абсолютный путь.

    # str = File.binread(path_exp)
# ==================================================================
    # p Dir.glob(stdout.chomp) 
    # path = Dir.getwd + stdout.chomp.sub(".", "")
    # str = File.binread(path)

    return str
  end

  # ==============block forms=================================
  def form_new_user
    return ERB.new(IO.read("./public/form_new_user.html.erb")).result(binding)
  end

  def form_login
    return ERB.new(IO.read("./public/form_login.html.erb")).result(binding)
  end

  def form_update
    @user = nil
    @users = nil
    @user_array = nil
    @cookie
    @user_post = nil
    @data = nil
    @form_update = " "
    db = SQLite3::Database.new("dev.sqlite3")
    # нужен id для photo
    @id = db.execute "SELECT id FROM users WHERE email='#{@cookie["/email"]}';"
    id = @id[0][0]
    photo = db.execute "SELECT photo FROM user_photo WHERE user_id='#{id}';"
    if photo.join != nil && photo.join != ""
      @photo = photo[0][0]
    end
    ERB.new(IO.read("./public/form_update_user.html.erb")).result(binding)
  end

  def form_comment
    
    @comments = []
    # id = parse(data)
    db = SQLite3::Database.new("dev.sqlite3")
    db.results_as_hash = true
    # нужен id для photo
    # это пост
    @post = db.execute "SELECT id, title, content, photo  FROM posts WHERE id='#{params["id"]}';"

    # это массив комментариев
    @comments = db.execute "SELECT commentator, comments, datatime  FROM comments WHERE post_id='#{params["id"]}';"
    # это количестиво комментариев
    # @count = @comments.count
    return ERB.new(IO.read("./public/form_comment.html.erb")).result(binding)
  end
  

  # ==========================================================

  def new_user
    # получить str
    # user = str
    # перекодировать строку
    # code = CGI.unescape(user)
    # распарсить str в хэш
    # params = parse(code)
    # pars = JSON.parse(code)
    # открыть базу даных
    db = SQLite3::Database.new("dev.sqlite3")
    # db.execute("PRAGMA key = 'seka';")
    # занести даные
    db.execute "INSERT INTO users(name, email, created_at, password) VALUES ('#{params["name"]}', '#{params["email"]}', '#{Time.now}', '#{ Digest::SHA256.hexdigest(params["password"])}' );"
    # закрыть базу данных
    db.close
    # перенаправить на другой ресурс
    return ERB.new(IO.read("./public/form_login.html.erb")).result(binding)
    
  end

  
  def session
    # p str
    # code = CGI.unescape(str)
    # распарсить str в хэш
    # params = parse(code)
    # открыть базу даных
    db = SQLite3::Database.new("dev.sqlite3")
    # преобразование в хэш
    db.results_as_hash = true
    # выбрать юзера из таблицы
    begin
       @user_array = db.execute "SELECT * FROM users WHERE email='#{params["email"]}';" #получаем массив в нём хэш юзера
    
    
      # получаем хэш юзера
      @user = @user_array[0]

      # нужно сравнить парль с формы  Base64.encode64(pars["password"]) и пароль из таблица @user["password"]
      if Digest::SHA256.hexdigest(params["password"]).chomp == @user["password"].chomp
        # если пароли совпали
        # получаем пости юзера
        @user_post = db.execute "SELECT * FROM posts WHERE user_id='#{@user["id"]}';"
        #  если мы на кого-то подписаны получаем посты того юзера
        if @user["podpiska"] != nil
          array_podpiska = @user["podpiska"].split(",").uniq
          for item in array_podpiska
            # добавляум посты к своему
            @user_post += db.execute "SELECT * FROM posts WHERE user_id='#{item}';"
          end
          # если не подписаны то только свой пост
        else
          @user_post
        end
        # добавить куки
        @cookie = "<link rel=\"stylesheet\" href=\"/email=#{@user["email"]}\"><link rel=\"stylesheet\" href=\"/password=#{@user["password"]}\">"
        ERB.new(IO.read("./public/user.html.erb")).result(binding)
        
      else
        "<br><div class='container' ><p text-color=\"red\">Вы не правильно ввели email или password попробуйте ещё</p></div>"
        

      end
    rescue NoMethodError
        
        "<meta http-equiv=\"Refresh\" content=\"0; URL= /form_login\"/>"
        # "<alert>гражданин с таким логином в базе отсуствует</alert>"
    end
    
  end
  def users
    @cookie
    @users = []
    @us = []
    @users_without_photo = []
    @user_with_photo = []
    db = SQLite3::Database.new("dev.sqlite3")
    @podpiska = db.execute "SELECT podpiska FROM users WHERE email='#{@cookie['/email']}'"
# хочу сложный запрос 
    @users = db.execute "SELECT users.id, name, email, photo, podpiska FROM users LEFT JOIN user_photo ON users.id = user_photo.user_id;"
    # закрыть базу данных
    db.close
    ERB.new(IO.read("./public/users.html.erb")).result(binding)
  end

  def user_delete
    # p str.to_h
    # id = str.read.delete("Delete+")
    # pars = JSON.parse(str)
    db = SQLite3::Database.new("dev.sqlite3")
    # db.execute("PRAGMA key = 'seka';")
    # занести даные
    @users = db.execute "DELETE FROM users WHERE id=#{params["id"]};"
    # закрыть базу данных
    @users = db.execute "SELECT * FROM users"
    db.close
    ERB.new(IO.read("./public/users.html.erb")).result(binding)
  end

  def user_update
    @cookie
    # code = CGI.unescape(str)
    # распарсить str в хэш
    # pars = parse(code)
    
    
    # занести даные
    # UPDATE Users SET Age = 31, City = 'London' WHERE Name = 'Alice';
    @user = db.execute "UPDATE users SET name = '#{params["name"]}', email = '#{params["email"]}', password = '#{Digest::SHA256.hexdigest(params["password"])}' WHERE email='#{@cookie["/email"]}';"
    # закрыть базу данных
    @users = db.execute "SELECT * FROM users"
    db.close
    ERB.new(IO.read("./public/users.html.erb")).result(binding)
  end

  def add_user_photo
    @cookie
    # загрузить фото на сервер
    uploaded_file = params['fileToUpload']
    if uploaded_file
      
      File.open("./assets/img/#{uploaded_file[:filename]}", "wb") do |f|
        f.write(uploaded_file[:tempfile].read)
      end
      puts "Файл сохранен: #{uploaded_file[:filename]}"
    end
    # открыть базу
    db = SQLite3::Database.new("dev.sqlite3")
    # выбрать юзера по куки его id
    @id = db.execute "SELECT id FROM users WHERE email='#{@cookie["/email"]}';"
    # получить id
    id = @id[0][0]


    exist = db.execute "SELECT EXISTS(SELECT 1 FROM user_photo WHERE user_id = #{id});"

    # занести photo в таблицу
    begin 
      if exist.join == "0"
        db.execute "INSERT INTO user_photo(user_id, photo) VALUES ('#{id}', '#{uploaded_file[:filename]}' );"
      else
        db.execute "UPDATE contacts SET photo='#{uploaded_file[:filename]}' WHERE user_id=#{id};"
      end
    rescue NoMethodError
      "<alert>Неверный логин или пароль, вероятно вы подделали куки"
    end
    # UPDATE Users SET Age = 31, City = 'London' WHERE Name = 'Alice';
    # @user = db.execute "UPDATE users SET name = '#{pars["name"]}', email = '#{pars["email"]}', password = '#{Digest::SHA256.hexdigest(pars["password"])}' WHERE email='#{@cookie["/email"]}';"
    
  end
  def add_contacts
    p cookie
    p params
    # открыть базу
    db = SQLite3::Database.new("dev.sqlite3")
    # выбрать юзера по куки его id
    @id = db.execute "SELECT id FROM users WHERE email='#{@cookie["/email"]}';"
    # получить id
    id = @id[0][0]
    keys = params.keys
    values = params.values
    result = params.map { |k, v| "#{k}='#{v}'" }
    # Разделенные запятой и пробелом
    result.join(", ") 


    # zapros = "INSERT INTO contacts(user_id, email, #{keys.join(', ')}) VALUES (#{id}, '#{cookie['/email']}', '#{values.join("', '")}') ON DUPLICATE KEY UPDATE email = '#{cookie['/email']}', #{result.join(", ")};"

    # zapros = "UPDATE contacts SET #{keys.join(", ")} WHERE user_id = '#{id}';

    # IF @@ROWCOUNT = 1 
    # BEGIN
    #     INSERT INTO contacts (#{keys.join(", ")}) VALUES ('#{values.join("', '")}');
    # END;"

    exist = db.execute "SELECT EXISTS(SELECT 1 FROM contacts WHERE user_id = #{id});"

    p exist.join
    # занести contacts в таблицу
    begin 
      if exist.join == "0"
        db.execute "INSERT INTO contacts(user_id, email, #{keys.join(', ')}) VALUES (#{id}, '#{cookie['/email']}', '#{values.join("', '")}');"
      else
        db.execute "UPDATE contacts SET #{result.join(", ")} WHERE user_id=#{id};"
      end
      # db.execute zapros
    rescue NoMethodError
      "<alert>Неверный логин или пароль, вероятно вы подделали куки"
    end
db.close
  end

  def user_podpiska
   
   
    db = SQLite3::Database.new("dev.sqlite3")
    db.results_as_hash = true
    # id = str.read.delete("Delete+")
    # распарсить строку
    if @cookie["/email"] != nil
      # pars = JSON.parse(str)
      # pars = parse(str)
      # получить доступ к своей строке в таблице используя куки
      @user = db.execute "SELECT * FROM users WHERE email='#{@cookie["/email"]}';"
      # db.execute("PRAGMA key = 'seka';")
      # 
    end
      @user_hash = @user[0]
# на кого ты подписан
    # новое
      begin
        db.execute "UPDATE users SET podpiska = COALESCE(podpiska, '') || ',#{params["id"]}' WHERE email='#{@cookie["/email"]}' ;" 
      rescue NoMethodError
        "<alert>Неверный логин или пароль, вероятно вы подделали куки"
      end
# кто на тебя подписан
      begin
        db.execute "UPDATE users SET watcher = COALESCE(watcher, '') || ',#{@user_hash["id"]}' WHERE id='#{params["id"]}' ;" 
      rescue NoMethodError
        "<alert>Неверный логин или пароль, вероятно вы подделали куки"
      end

    # получить опять всех пользователей
        @users = db.execute "SELECT * FROM users"
        # закрыть базу данных
        db.close
        ERB.new(IO.read("./public/users.html.erb")).result(binding)

    
  end

  def user_delete_podpiska
    # params
    # cookie
    db = SQLite3::Database.new("dev.sqlite3")
    db.results_as_hash = true
    # получить поле подписок, удалить id удаляемого из подписки юзера и updatim себя
    user = db.execute "SELECT id, podpiska FROM users WHERE email='#{@cookie["/email"]}';"
    user_hash = user[0]
    podpiska = user_hash["podpiska"].gsub(",#{params["id"]}", "")

    user_watcher = db.execute "SELECT watcher FROM users WHERE id='#{params["id"]}';"
    watcher_hash = user_watcher[0]
    watcher = watcher_hash["watcher"].gsub(",#{user_hash["id"]}", "")
    
# изменить у себя
      begin
        db.execute "UPDATE users SET podpiska = '#{podpiska}' WHERE email='#{@cookie["/email"]}' ;" 
      rescue NoMethodError
        "<alert>Неверный логин или пароль, вероятно вы подделали куки"
      end

# удалить свой id у удаляемого пользователя
      begin
        db.execute "UPDATE users SET watcher = '#{watcher}' WHERE id='#{params["id"]}' ;" 
      rescue NoMethodError
        "<alert>Неверный логин или пароль, вероятно вы подделали куки"
      end

      db.close
      return "<meta http-equiv=\"Refresh\" content=\"0; URL= /profile\"/>"

  end

  def profile
    
    @user = nil
    @user_post = nil
    @users_id = []
    @user_posts = []
    @posts = []
    @users = []
    @result = []
    db = SQLite3::Database.new("dev.sqlite3")
    db.results_as_hash = true
    # находим юзера что-бы по его id найти все посты
    @user = db.execute "SELECT id, name, podpiska FROM users WHERE email='#{@cookie["/email"]}';"
    # преобразуем массив в хэш
    @us_hash = @user[0] # id, name, podpiska
    
    # @users_id << @us_hash['id']
    # if @us_hash["podpiska"] != nil #массив в поле подписка
    #   for item in @us_hash["podpiska"].split(", ")
    #     @users_id << item.to_i
    #   end
    # end
    
    # for item in @us_hash['podpiska'].split(',')
    #   @users += db.execute "SELECT users.name, user_photo.photo FROM users LEFT JOIN user_photo ON users.id = user_photo.user_id  WHERE users.id='#{item}'"
    #   @posts += db.execute "SELECT posts.id, posts.title, posts.content, posts.photo, posts.created_at, posts.publisher, COUNT(comments.post_id) AS comments_count FROM posts LEFT JOIN comments ON posts.id = comments.post_id WHERE posts.user_id='#{item}';"
    # end

    # еще один способ
    @users1 = db.execute "SELECT users.id, users.name, user_photo.photo, contacts.address, contacts.email, contacts.phone, contacts.twiter, contacts.viber, contacts.telegram  FROM users LEFT JOIN contacts ON users.id = contacts.user_id LEFT JOIN user_photo ON users.id = user_photo.user_id  WHERE users.id IN (#{@us_hash['podpiska']});"
    # @posts1 = db.execute "SELECT * FROM posts WHERE user_id IN (#{@us_hash['podpiska']});"
    @posts2 = db.execute "SELECT posts.id, posts.title, posts.content, posts.photo, posts.created_at, posts.publisher, COUNT(comments.post_id) AS comments_count FROM posts LEFT JOIN comments ON posts.id = comments.post_id WHERE posts.user_id IN (#{@us_hash['podpiska']}) GROUP BY posts.id;"
 
    # -----------------------------------------------

    @items = Kaminari.paginate_array(@posts2).page(@params['page']).per(3)

    # -----------------------------------------------
    db.close
    
    ERB.new(IO.read("./public/post.html.erb")).result(binding)
  end

  def logout
    # p @cookie
    @cook = "<link rel=\"stylesheet\" href=\"/email=#{@cookie["/email"]};max-age=0;\">""<link rel=\"stylesheet\" href=\"/password=#{@cookie[" /password"]};max-age=0;\">"
    # ERB.new(IO.read("./public/user_select.html.erb")).result(binding)
    # "<meta http-equiv=\"Refresh\" content=\"0; URL= /form_login\"/>"
  end

  

  def robkab
    @user = nil
    @user_post = nil
    @user_posts = []
    @users = []
    @result = []
    db = SQLite3::Database.new("dev.sqlite3")
    db.results_as_hash = true
    @user = db.execute "SELECT id, watcher FROM users WHERE email='#{@cookie["/email"]}';"
    @us_hash = @user[0]
    # все твои посты
    @user_post = db.execute "SELECT *, id AS post_id FROM posts WHERE user_id='#{@us_hash["id"]}';"
    
    @user_post.map{|item| @result << item.merge(@user[0])}
    # те кто тебя читает
    if @user[0]['watcher'] != nil && @user[0]['watcher'] != ""
    watcher = @user[0]['watcher'].split(',')
      
      begin
        for id in watcher
          us = db.execute "SELECT users.name, user_photo.photo FROM users LEFT JOIN user_photo ON users.id = user_photo.user_id WHERE users.id='#{id}';"
          @users << us
        end
      rescue NoMethodError
          "error"
      end
    end
    
    db.close
    ERB.new(IO.read("./public/robkab.html.erb")).result(binding)
  end

  def create_post
    # 
    # p data['title']
    # p data['content']
    # p data['fileToUpload'][:filename]

    uploaded_file = params['fileToUpload']
    if uploaded_file
      # Имя файла: uploaded_file[:filename]
      # Тип файла: uploaded_file[:type]
      # Путь к временному файлу: uploaded_file[:tempfile].path
      
      File.open("./assets/img/#{uploaded_file[:filename]}", "wb") do |f|
        f.write(uploaded_file[:tempfile].read)
      end
      puts "Файл сохранен: #{uploaded_file[:filename]}"
    end

    # parse_form(data)
    # получить куки
    @cookie
    # открыть базу
    db = SQLite3::Database.new("dev.sqlite3")
    db.results_as_hash = true
    # db.execute("PRAGMA key = 'seka';")
    # найти юзера по email from cookie
    user = db.execute "SELECT id, name FROM users WHERE email='#{@cookie["/email"]}';"
    us_hash = user[0] #это его id
    # занести даные
    db.execute "INSERT INTO posts(user_id, title, content, photo, created_at, publisher) VALUES ('#{us_hash['id']}', '#{params['title']}', 
    '#{params['content']}', '#{params['fileToUpload'][:filename]}', '#{Time.now}', '#{us_hash['name']}' );"
    # закрыть базу данных
    db.close
    # вернуться на страницу
    "<meta http-equiv=\"Refresh\" content=\"0; URL= /robkab\"/>"
    # IO.read("./public/create_post.html")

  end

  def delete_post
    # задачи - удалить пост, удалить картинки, удалить комментарии
    # pars = parse(data)
   
    arr_img_files = []

    db = SQLite3::Database.new("dev.sqlite3")
    # db.execute("PRAGMA key = 'seka';")
    # получить в виде массива список фото соотв. этому посту
    image = db.execute "SELECT photo FROM posts WHERE id=#{params['id']}"
    arr_img_files = image[0].join.split(",")

    # в цикле удалить с папки img указаные файлы
    arr_img_files.map{|img| 
      path = ""
      # находим пути к файлу
      path = get_path_to_file(img).chomp
      # удаляем файл
      File.delete(path)
    }
    # удалить комментарии
    db.execute("PRAGMA foreign_keys = ON;")

    # удалить пост
    begin
      db.execute "DELETE FROM posts WHERE id=#{params["id"]};"
    rescue StandardError => e
    end

    db.close
    "<meta http-equiv=\"Refresh\" content=\"0; URL= /form_login\"/>"
    # ERB.new(IO.read("./public/users.html.erb")).result(binding)
  end

  def add_post_photo
   
    uploaded_file = params['fileToUpload']
    if uploaded_file
      File.open("./assets/img/#{uploaded_file[:filename]}", "wb") do |f|
        f.write(uploaded_file[:tempfile].read)
      end
      puts "Файл сохранен: #{uploaded_file[:filename]}"
    end
    
    db = SQLite3::Database.new("dev.sqlite3")
    db.results_as_hash = true
    @post = db.execute "SELECT photo FROM posts WHERE id='#{params["post_id"]}';"
    @post_hash = @post[0]

# # добавление фото
      if @post_hash["photo"] == nil || @post_hash["photo"] == ""
        begin
          db.execute "UPDATE posts SET photo = COALESCE(photo, '') || '#{uploaded_file[:filename]}' WHERE id='#{params["post_id"]}' ;" 
        rescue NoMethodError
          "<alert>Короче какая-то ошибка</alert>"
        end
      else
        begin
         db.execute "UPDATE posts SET photo = COALESCE(photo, '') || ',#{uploaded_file[:filename]}' WHERE id='#{params["post_id"]}' ;" 
        rescue NoMethodError
          "<alert>Короче какая-то ошибка</alert>"
        end
      end

  end

  def create_comment

    @cookie
    # code = CGI.unescape(data)
    # pars = parse(code)
    # получить имя комментатора
    db = SQLite3::Database.new("dev.sqlite3")
    name = db.execute "SELECT name FROM users WHERE email='#{@cookie["/email"]}';"
    @name = name[0][0] #получили имя комментатора
    # внести комментарий к посту в таблицу comments
    # p "INSERT INTO comments(post_id, commentator, content, datetime) VALUES ('#{pars['id']}', '#{@name}', '#{pars['comment']}', '#{Time.now}');"
    db.execute "INSERT INTO comments(post_id, commentator, comments, datatime) VALUES ('#{params['id']}', '#{@name}', '#{params['comment']}', '#{Time.now}');"
    # "<meta http-equiv=\"Refresh\" content=\"0; URL= /form_comment\"/>"
    return ERB.new(IO.read("./public/form_comment.html.erb")).result(binding)
  end


  # почта

  # форма отправки
  def form_post
    File.read("./public/email.html")
  end

  def send_post
    # имеем

    script_to_run = "post.rb"
    parameters = ["--email_from", "#{cookie["/email"]}", "--email_to", "#{params["to"]}", "--sub", "#{params["subject"].gsub(" ", "+")}", "--msg", "#{params["msg"].gsub(" ", "+")}"]

    #   # child_pid = Process.spawn("sleep 5")
    #   # puts "Родительский процесс: запустил команду с PID: #{child_pid + 1}"
    #   # run_process_with_params_system(script_to_run, parameters)
      
    pid = Process.fork do
      child_pid = Process.spawn("sleep 5")
    #   puts "Родительский процесс: запустил команду с PID: #{child_pid}"
    #   # Process.wait
    #   # puts "Я - дочерний процесс, мой PID: #{Process.pid}"
      run_process_with_params_system(script_to_run, parameters)
        
    end 
  end


# ============javascript====================================

  def user_select(str)

    pars = JSON.parse(str)
    db = SQLite3::Database.new("dev.sqlite3")
    # db.results_as_hash = true
    @user = nil
    @users = nil
    @user_array = nil
    @cook = nil
    @user_post = nil
    @data = nil
    @form_update = nil

    case pars["item"].chomp

      when "users"
        # получить даные
        @users = db.execute "SELECT * FROM users"
        # закрыть базу данных
        # db.close
        ERB.new(IO.read("./public/user_select.html.erb")).result(binding)
      when "profile"
        # получаем пользователя многомерный массив
        @user = db.execute "SELECT * FROM users WHERE email='#{pars["/email"]}';" 
        # переводим в одномерный массив  user_array[4] = password      
        @user_array = @user.flatten
        
        # проверяем на пароль
        if pars["/password"].chomp == @user_array[4].chomp
          @user_post = db.execute "SELECT * FROM posts WHERE user_id='#{@user_array[0]}';"
          ERB.new(IO.read("./public/user_select.html.erb")).result(binding)
          # @user_post.inspect
        else
          "<p>Вы подделали куки, пока </p>"
        end
        # получить куки
      when "update"
        @form_update = " "
        @email = pars["/email"]
        @password = pars["/password"].chomp
        ERB.new(IO.read("./public/user_select.html.erb")).result(binding)
      when "logout"
        # @cookie = "<link rel=\"stylesheet\" href=\"/email=#{pars["/email"]};max-age=0;\">""<link rel=\"stylesheet\" href=\"/password=#{pars["/password"]};max-age=0;\"><meta http-equiv=\"Refresh\" content=\"0; URL= /form_login\"/>"
        @cook = "<link rel=\"stylesheet\" href=\"/email=#{pars["/email"]};max-age=0;\">""<link rel=\"stylesheet\" href=\"/password=#{pars["/password"]};max-age=0;\">"
        ERB.new(IO.read("./public/user_select.html.erb")).result(binding)
        # @redirect = "<meta http-equiv=\"Refresh\" content=\"0; URL= /form_login\"/>"
      end 
      
  end
  
  
  

  private

  def parse(str)
    
    a = []
    # перекодировать данные
    code = CGI.unescape(str)
    str.gsub!("%40", "@")
    arr_str = str.split("&")
    for line in arr_str
      h = line.split("=")
      a << h
    end
    return a.to_h
  end


  def findfiles(dir, name)
    list = []
    Find.find(dir) do |path|
      Find.prune if [".",".."].include? path
      case name
      when String
        list << path if File.basename(path) == name
      when Regexp
        list << path if File.basename(path) =~ name
      else
      raise ArgumentError
      end
    end
    list
  end

  def get_path_to_file(file)
    path = ""
    if file != "" && file != nil
      # поиск файла в текущуй директории
      find_comm = "find . -type f -name #{file}"
      # find_comm = "find . -name #{file}"
      path, stderr, status = Open3.capture3(find_comm)
    end
    if status.success?
      return path
    else
      puts "Error: #{stderr}"
    end
  end

  def run_process_with_params_system(script_path, params)
  command = "ruby #{script_path} #{params.join(' ')}"
  success = system(command)

  if success
    puts "Process finished successfully."
  else
    puts "Process failed."
  end

end

  def parse_javascript
  end

  def authenticate(str)
    return str
  end



end

server = MyService.new

DRb.start_service('druby://:9000', server)
puts "Сервер запущен на druby://:9000"
DRb.thread.join

# system("kill #{Process.pid}")
