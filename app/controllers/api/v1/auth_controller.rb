class Api::V1::AuthController < ApplicationController
  def login
    user = User.find_by_email(params[:email])
    storageType = params[:storageType]
    if user && user.password == params[:password]
      token = AuthService.encode_token({ user_id: user.id, storage: storageType })
      render json: { token: token }
    else
      render json: { message: "invalid credentials" }
    end
  end
end
