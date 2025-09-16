require "langchain"

class EmailProcessor
  def initialize(email_text)
    access_token = Rails.application.credentials.dig(:open_api_key)
    @llm = Langchain::LLM::OpenAI.new(api_key: access_token)
    @prompt = Langchain::Prompt::PromptTemplate.new(
      input_variables: ["email"],
      template: <<~PROMPT
        You are an assistant that processes professional emails.

        Task:
        1. Summarize the email in 2 concise sentences.
        2. Extract actionable items (if any) as a JSON array of strings.

        Example Output:
        {{
        "summary": "Meeting request about project launch next week.",
        "actions": ["Confirm availability", "Prepare launch deck"]
        }}

        Email:
        {email}
      PROMPT
    )
    @email_text = email_text
  end

  def process
    # Render final prompt
    final_prompt = @prompt.format(email: @email_text)

    # Call the LLM in chat mode (safer for JSON formatting)
    response = @llm.chat(messages: [{ role: "user", content: final_prompt }])

    # Extract the assistant's reply
    content = response.chat_completion

    # Try parsing JSON
    begin
      JSON.parse(content)
    rescue JSON::ParserError
      { "summary" => content, "actions" => [] }
    end
  end
end
