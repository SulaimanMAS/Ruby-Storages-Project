class ApplicationController < ActionController::API
  attr_reader :storage
  def authentication
    tokenHeader = request.headers["Authorization"]
    token = tokenHeader.split(" ").last if tokenHeader
    if !token
      return render json: { error: "Unauthorized" }, status: :unauthorized
    end
    data = AuthService.decode_token(token)
    if data.nil?
      return render json: { error: "Unauthorized" }, status: :unauthorized
    end
    @storage = data["storage"]
    userId = data["user_id"]
    user = User.find_by_id(userId)
    if !user
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end
end
