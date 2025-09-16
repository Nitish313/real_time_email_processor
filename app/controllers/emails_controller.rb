class EmailsController < ApplicationController
  def index
    @emails = EmailRecord.order(created_at: :desc).limit(10)
  end
end
  