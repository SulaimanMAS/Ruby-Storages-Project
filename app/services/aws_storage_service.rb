class AwsStorageService <StorageManagement
  require "net/http"
  require "uri"
    def upload(id, data)
      host = Rails.application.credentials.aws.Host
      region = Rails.application.credentials.aws.region
      uri = "https://#{host}/#{id}"
      request = Net::HTTP::Put.new(URI(uri))
      request = prepare_request(id, data, request, uri, region, host)
      uri = URI(uri)
      https = Net::HTTP.new(uri.host, uri.port)
      https.use_ssl = true
      request.body =  data
      response = https.request(request)
      if response.code == "200"
        return id
      end
      raise StandardError, "Something went wrong"
    end

    def download(path)
      host = Rails.application.credentials.aws.Host
      region = Rails.application.credentials.aws.region
      uri = "https://#{host}/#{path}"
      request = Net::HTTP::Get.new(URI(uri))
      request = prepare_request(path, "", request, uri, region, host)
      uri = URI(uri)
      https = Net::HTTP.new(uri.host, uri.port)
      https.use_ssl = true
      response = https.request(request)
      if response.code =="200"
        return response.body
      end
      raise StandardError, "Something went wrong"
    end

    private

    def prepare_request(id, data, request, uri, region, host)
      time = Time.now.utc
      formatted_time = time.strftime("%Y%m%dT%H%M%SZ")
      request["Host"] = host
      hashed_data = Digest::SHA256.hexdigest(data)
      request["x-Amz-Content-Sha256"] = hashed_data
      request["X-Amz-Date"] = formatted_time
      formatted_time_credential = time.strftime("%Y%m%d")
      algorithm = "AWS4-HMAC-SHA256"
      credential_scope = formatted_time_credential+ "/" + region + "/s3/aws4_request"

      hashed_canonical_request = create_canonical_request(id, hashed_data, host, formatted_time, request.method)

      string_to_sign = algorithm + "\n" + formatted_time + "\n" + credential_scope+ "\n" + hashed_canonical_request

      authorization = create_authorization(formatted_time_credential, region, string_to_sign, algorithm, credential_scope)
      request["Authorization"] = authorization
      request
    end

    def create_canonical_request(id, hashed_data, host, formatted_time, http_method)
      http_method = http_method+"\n"
      canonicalURI = "/#{id}\n\n"
      canonical_host = "host:"+ host+"\n"
      x_amz_content_sha256 ="x-amz-content-sha256:" + hashed_data + "\n"
      x_amz_date =  "x-amz-date:" + formatted_time + "\n\n"
      signed_headers = "host;x-amz-content-sha256;x-amz-date\n"

      canonical_request = http_method+canonicalURI+canonical_host+x_amz_content_sha256+x_amz_date+signed_headers+hashed_data
      hashed_canonical_request = Digest::SHA256.hexdigest(canonical_request)
      hashed_canonical_request
    end

    def create_authorization(formatted_time_credential, region, string_to_sign, algorithm, credential_scope)
      date_key = hmac_sha256("AWS4#{Rails.application.credentials.aws.secret_access_key}", formatted_time_credential)
      date_region_key = hmac_sha256(date_key, region)
      date_region_service_key = hmac_sha256(date_region_key, "s3")
      signing_key = hmac_sha256(date_region_service_key, "aws4_request")

      signature = OpenSSL::HMAC.hexdigest("SHA256", signing_key, string_to_sign)
      credential_scope = Rails.application.credentials.aws.access_key + "/"+credential_scope
      authorization = algorithm+" Credential=" + credential_scope + "," + "SignedHeaders=host;x-amz-content-sha256;x-amz-date,Signature=#{signature}"
      authorization
    end

    def hmac_sha256(key, data)
      OpenSSL::HMAC.digest("SHA256", key, data)
    end
end
