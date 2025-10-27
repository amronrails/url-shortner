class ApplicationController < ActionController::API
  private
  def render_error(errors, status = :unprocessable_entity)
    render json: { data: nil, errors: errors }, status: status
  end

  def render_success(data, status = :ok)
    render json: { data: data, errors: nil }, status: status
  end
end
