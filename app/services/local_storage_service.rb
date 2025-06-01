class LocalStorageService < StorageManagement
    def upload(id, data)
      path = Rails.application.credentials.dig(:local_storage)+id
      File.write(path, data)
      path
    end
    def download(path)
      File.read(path)
    end
end
