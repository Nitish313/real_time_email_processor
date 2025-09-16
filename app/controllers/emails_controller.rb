class EmailsController < ApplicationController
  def new
  end

  def create
    email_text = params[:body]
    processor = EmailProcessor.new(email_text)
    @result = processor.process

    respond_to do |format|
      format.turbo_stream  # respond to Turbo
      format.html { render :result }  # fallback for non-Turbo
    end
  end
end
  