require "test_helper"
require "minitest/mock"
class FtpStorageServiceTest < ActiveSupport::TestCase
    def test_upload_when_succeed
      path = Rails.application.credentials.ftp_server.directory + "test"

      mock_ftp = Minitest::Mock.new
      mock_ftp.expect(:storbinary, nil, [ "STOR #{path}", StringIO, 4096 ])
      mock_ftp.expect(:close, nil)

      service = FtpStorageService.new
      service.stub(:connect, mock_ftp) do
        result = service.upload("test", "hello")
        assert_equal path, result
      end

      mock_ftp.verify
    end
end
