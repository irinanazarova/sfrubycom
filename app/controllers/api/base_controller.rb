class Api::BaseController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods

  before_action :authenticate_api_token!

  rescue_from ActiveRecord::RecordNotFound do
    render json: {error: "No record with this key"}, status: :not_found
  end

  rescue_from ActionController::ParameterMissing do |error|
    render json: {error: "Send the attributes as an object: #{error.message}"}, status: :bad_request
  end

  rescue_from ActiveRecord::NotNullViolation, ActiveRecord::InvalidForeignKey, ActiveRecord::CheckViolation, ActiveRecord::RecordNotUnique do |error|
    render json: {error: "The database refused these values: #{error.cause.message}"}, status: :unprocessable_content
  end

  rescue_from ActiveModel::RangeError do |error|
    render json: {error: "The database refused these values: #{error.message}"}, status: :unprocessable_content
  end

  private

  attr_reader :api_token

  def authenticate_api_token!
    @api_token = authenticate_with_http_token { |plain_token, _options| ApiToken.authenticate(plain_token) }
    if api_token
      api_token.record_use
    else
      render json: {error: "Use a valid API token. The token is missing, unknown or revoked, or its user is not an organizer."}, status: :unauthorized
    end
  end
end
