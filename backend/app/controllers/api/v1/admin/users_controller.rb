class Api::V1::Admin::UsersController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  def index
    page = (params[:page] || 1).to_i
    scope = User.order(created_at: :desc)
    users = scope.limit(50).offset((page - 1) * 50)
    render json: { users: users.as_json(only: [ :id, :email, :username, :is_admin, :created_at ]), total: scope.count }
  end

  def destroy
    user = User.find(params[:id])
    render json: { error: "Cannot delete yourself" }, status: :unprocessable_content and return if user == current_user
    if user.is_admin? && User.where(is_admin: true).count == 1
      render json: { error: "Cannot delete the last admin account" }, status: :unprocessable_content and return
    end
    user.destroy!
    head :no_content
  end
end
