require "test_helper"
class DatabaseStorageServiceTest < ActiveSupport::TestCase
    def test_upload_when_succeed
      id = DatabaseStorageService.new.upload("123", "hello")
      record = BlobStorage.find(id)
      assert_equal id, record.id
    end

    def test_download_when_succeed
      path = BlobInfo.find_by_name("testdb").path
      data  = DatabaseStorageService.new.download(path)
      assert_equal "test db", data
    end

    def test_download_when_failed
      assert_nil DatabaseStorageService.new.download("not_exist")
    end
end
