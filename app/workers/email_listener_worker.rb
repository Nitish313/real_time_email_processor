class EmailListenerWorker
  include Sidekiq::Worker

  def perform
    IdleEmailListener.new.listen
  end
end
  