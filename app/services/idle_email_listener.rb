require "net/imap"
require "mail"

class IdleEmailListener
  def initialize
    creds = Rails.application.credentials
    @imap = Net::IMAP.new("imap.gmail.com", 993, true)
    @imap.login(creds[:gmail_username], creds[:gmail_password])
    @imap.select("INBOX")
  end

  def listen
    loop do
      @imap.idle(5) do |resp|
        case resp
        when Net::IMAP::ContinuationRequest
          Rails.logger.info "🔄 Entered IDLE mode (waiting for new mail)"
        when Net::IMAP::UntaggedResponse
          Rails.logger.info "📩 Mailbox event: #{resp.name}"
          if ["EXISTS", "RECENT"].include?(resp.name)
            fetch_and_process_latest
          end
        else
          Rails.logger.info "ℹ️ Other IMAP response: #{resp.inspect}"
        end
      end
    rescue Net::IMAP::Error, IOError => e
      Rails.logger.error "IMAP connection dropped: #{e}, reconnecting..."
      sleep 5
      retry
    end
  end

  private

  def fetch_and_process_latest
    ids = @imap.search(["UNSEEN"])
    ids.each do |id|
      msg = @imap.fetch(id, "RFC822")[0].attr["RFC822"]
      mail = Mail.read_from_string(msg)
      body = mail.text_part ? mail.text_part.decoded : mail.body.decoded
      result = EmailProcessor.new(body).process

      EmailRecord.create!(
        subject: mail.subject,
        sender: mail.from&.first,
        summary: result["summary"],
        actions: result["actions"]
      )

      # Broadcast update to UI in real-time
      broadcast_update
    end
  end

  def broadcast_update
    Turbo::StreamsChannel.broadcast_replace_to(
      "emails",
      target: "emails_list",
      partial: "emails/list",
      locals: { emails: EmailRecord.order(created_at: :desc).limit(10) }
    )
  end
end
