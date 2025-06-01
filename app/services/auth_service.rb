class AuthService
  def self.encode_token(payload)
    token = JWT.encode payload, Rails.application.secret_key_base, "HS256"
    token
  end
  def self.decode_token(token)
      begin
        data = JWT.decode(token, Rails.application.secret_key_base)[0]
        data
      rescue
        nil
      end
  end
end
