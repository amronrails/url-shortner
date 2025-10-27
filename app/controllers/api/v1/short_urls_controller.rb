module Api
  module V1
    class ShortUrlsController < ApplicationController
      def encode
        @url = ShortUrl.find_or_create_by!(original_url: encode_params[:original_url])
        if @url.persisted?
          render json: { short_code: @url.short_code }, status: :created
        else
          render json: { errors: @url.errors.full_messages }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordInvalid => e
        render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
      end

      def decode
        cached_url = Rails.cache.read(decode_params[:short_code])
        if cached_url.present?
          render json: { original_url: cached_url, cache: "hit" }, status: :ok
        else
          @url = ShortUrl.find_by_short_code(decode_params[:short_code])
          if @url.present?
            Rails.cache.write(decode_params[:short_code], @url.original_url, expires_in: 30.days)
            render json: { original_url: @url.original_url, cache: "miss" }, status: :ok
          else
            render json: { error: "Short code not found" }, status: :not_found
          end
        end
      end


      private
      def encode_params
        params.require(:short_url).permit(:original_url)
      end

      def decode_params
        params.require(:short_url).permit(:short_code)
      end
    end
  end
end
