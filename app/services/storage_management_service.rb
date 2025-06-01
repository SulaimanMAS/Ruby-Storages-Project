class StorageManagementService
    attr_accessor :decoded_data
    def initialize(storage_id)
      @storage = BlobInfo.storage_type_ids.key(storage_id)
      @storage_type = use_storage(@storage)
    end

    def upload(id, data)
      validate_blob(id, data)
      path = @storage_type.upload(id, @decoded_data)
      BlobInfo.create(name: id, path: path, size: decoded_data.size, storage_type_id: @storage)
    end

    def download(id)
      begin
        blob_info = BlobInfo.find_by_name(id)
        @storage_type =  use_storage(blob_info.storage_type_id)
      rescue
        raise StandardError, "File Not Found"
      end
      begin
        data = @storage_type.download(blob_info.path)
      rescue => e
        raise StandardError, "Couldn't Get the File From #{blob_info.storage_type_id}: #{e.message}"
      end
      encoded_data = Base64.strict_encode64(data)
      result  = BlobDto.new(id: id, data: encoded_data, size: blob_info.size, created_at: blob_info.created_at)
      result
    end


    private
    def use_storage(storage)
      case storage.to_sym
      when :db then DatabaseStorageService.new
      when :local then LocalStorageService.new
      when :aws then AwsStorageService.new
      when :ftp then FtpStorageService.new
      else raise StandardError, "Invalid Storage"
      end
    end

    def validate_blob(id, data)
      if id.empty? || data.empty? || id.nil? || data.nil?
        raise StandardError, "Please fill the requirements"
      end
      if BlobInfo.exists?(id: id)
        raise StandardError, "File Already exist"
      end
      begin
        @decoded_data = Base64.strict_decode64(data)
      rescue
        raise StandardError, "Invalid File"
      end
    end
end
