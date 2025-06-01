class Api::V1::BlobsController < ApplicationController
  before_action :authentication
  def upload
    id = params[:id]
    data = params[:data]
    begin
      StorageManagementService.new(storage).upload(id, data)
      render json: {}, status: :created
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  def download
    id = params[:id]
    begin
      result = StorageManagementService.new(storage).download(id)
      render json: result
    rescue => e
      render json: { error: e.message }, status: :not_found
    end
  end
end
