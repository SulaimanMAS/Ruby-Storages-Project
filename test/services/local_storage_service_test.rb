require "test_helper"

class LocalStorageServiceTest < ActiveSupport::TestCase
    def test_upload_when_succeed
      storage_path = Rails.application.credentials.dig(:local_storage)
      id = "test local"
      data = "test local"
      file_path = storage_path  + id

      result = LocalStorageService.new.upload(id, data)

      assert_equal file_path, result
      assert_equal data, File.read(file_path)
    ensure
        File.delete(file_path) if File.exist?(file_path)
    end

    def test_download_when_succeed
      storage_path = Rails.application.credentials.dig(:local_storage)
      id = "test local"
      data = "test local"
      file_path = storage_path  + id
      LocalStorageService.new.upload(id, data)
      result = LocalStorageService.new.download(file_path)
      assert_equal data, result
    ensure
        File.delete(file_path) if File.exist?(file_path)
    end

    def test_download_when_failed
      wrong_path = "wrong/file"
      assert_raises(Errno::ENOENT) do
        LocalStorageService.new.download(wrong_path)
      end
    end
end
