class ApplicationController < ActionController::API
  rescue_from ActionController::TooManyRequests, with: :render_rate_limit_exceeded
  private

  def render_success(data, status = :ok)
    render json: { data: data, errors: nil }, status: status
  end

  def render_error(errors, status = :unprocessable_entity)
    render json: { data: nil, errors: errors }, status: status
  end

  def render_rate_limit_exceeded
    render_error([ "Rate limit exceeded" ], :too_many_requests)
  end
end
