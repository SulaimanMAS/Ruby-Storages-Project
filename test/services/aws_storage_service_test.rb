require "test_helper"
class AwsStorageServiceTest < ActiveSupport::TestCase
    def test_upload_when_succeed
      host = Rails.application.credentials.aws.Host
      uri = "https://#{host}/test"
      stub_request(:put, uri)
      .to_return(status: 200)
      assert AwsStorageService.new.upload("test", "data")
    end

    def test_upload_when_faild
      host = Rails.application.credentials.aws.Host
      uri = "https://#{host}/test"
      stub_request(:put, uri)
      .to_return(status: 400)
      assert_raises(StandardError) do
        AwsStorageService.new.upload("test", "data")
      end
    end
    def test_when_download_succeed
      host = Rails.application.credentials.aws.Host
      uri = "https://#{host}/test"
      stub_request(:get, uri)
      .to_return(status: 200, body: "test")

      result = AwsStorageService.new.download("test")
      assert_equal "test", result
    end

    def test_when_download_failed
      host = Rails.application.credentials.aws.Host
      uri = "https://#{host}/test"
      stub_request(:get, uri)
      .to_return(status: 400, body: "test")

      assert_raises(StandardError) do
        AwsStorageService.new.download("test")
      end
    end
end
