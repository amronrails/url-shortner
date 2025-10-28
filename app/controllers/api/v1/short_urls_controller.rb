module Api
  module V1
    class ShortUrlsController < ApplicationController
      rate_limit to: 10, within: 3.minutes, by: -> { request.remote_ip }, only: :encode

      def encode
        @url = ShortUrl.find_or_create_by!(original_url: encode_params[:original_url])
        if @url.persisted?
          render_success({ short_code: @url.short_code }, :created)
        else
          render_error(@url.errors.full_messages, :unprocessable_entity)
        end
      rescue ActiveRecord::RecordInvalid => e
        render_error(e.record.errors.full_messages, :unprocessable_entity)
      end

      def decode
        cached_url = Rails.cache.read("short_code:#{decode_params[:short_code]}")
        if cached_url.present?
          render_success({ original_url: cached_url, cache: "hit" })
        else
          @url = ShortUrl.find_by_short_code(decode_params[:short_code])
          if @url.present?
            Rails.cache.write("short_code:#{decode_params[:short_code]}", @url.original_url, expires_in: 30.days)
            render_success({ original_url: @url.original_url, cache: "miss" })
          else
            render_error([ "Short code not found" ], :not_found)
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
