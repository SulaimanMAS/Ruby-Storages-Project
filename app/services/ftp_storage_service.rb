require "net/ftp"
require "stringio"

class FtpStorageService < StorageManagement
    def upload(id, data)
      begin
        ftp = connect()
      rescue
        raise StandardError, "Couldn't Reach the Server"
      end
      path = Rails.application.credentials.ftp_server.directory + id
      file = StringIO.new(data)
      ftp.storbinary("STOR #{path}", file, 4096)
      ftp.close
      path
    end

    def download(path)
      begin
        ftp = connect()
      rescue
        raise StandardError, "Couldn't Reach the Server"
      end
      data = ""
      ftp.retrbinary("RETR "+path, 4096) do |file|
        data << file
      end
      ftp.close
      data
    end

    private

    def connect
      ftp = Net::FTP.new
      ftp.connect(Rails.application.credentials.ftp_server.server, Rails.application.credentials.ftp_server.port)
      ftp.login(Rails.application.credentials.ftp_server.user, Rails.application.credentials.ftp_server.password)
      ftp.passive = true
      ftp
    end
end
