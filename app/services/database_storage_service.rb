class DatabaseStorageService < StorageManagement
    def upload(id, data)
      file = BlobStorage.create!(data: data)
      file.id
    end
    def download(path)
        BlobStorage.find_by_id(path)&.data
    end
end
