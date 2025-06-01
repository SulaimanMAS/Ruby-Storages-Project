require "test_helper"
class StorageManagementServiceTest < ActiveSupport::TestCase
    def test_upload_when_null_empty_id_data
      assert_raises(StandardError) do
        StorageManagementService.new(1).upload("", "")
      end
      assert_raises(StandardError) do
        StorageManagementService.new(1).upload("nil", "")
      end
      assert_raises(StandardError) do
        StorageManagementService.new(1).upload("", "nil")
      end
      assert_raises(StandardError) do
        StorageManagementService.new(1).upload(nil, nil)
      end
      assert_raises(StandardError) do
        StorageManagementService.new(1).upload(nil, "d")
      end
      assert_raises(StandardError) do
        StorageManagementService.new(1).upload("d", nil)
      end
    end

    def test_upload_when_file_already_exist
      BlobInfo.create!(name: "test", path: "test", size: 3, storage_type_id: 3)
       assert_raises(StandardError) do
        StorageManagementService.new(1).upload("test", "test")
      end
    end

    def test_upload_when_not_base64
       assert_raises(StandardError) do
        StorageManagementService.new(1).upload("test2", "test")
      end
    end

    def test_download_when_file_not_found
      assert_raises(StandardError) do
        StorageManagementService.new(1).download("test3")
      end
    end
    def test_invalid_storage
      assert_raises(StandardError) do
        StorageManagementService.new(5).download("test")
      end
    end
end
