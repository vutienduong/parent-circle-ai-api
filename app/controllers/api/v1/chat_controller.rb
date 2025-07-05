class Api::V1::ChatController < ApplicationController
  def query
    user_message = params[:message]
    session_id = params[:session_id] || SecureRandom.uuid
    
    if user_message.blank?
      render_error('Message cannot be empty')
      return
    end

    # Save user message
    user_chat = current_user.chat_messages.create!(
      content: user_message,
      role: 'user',
      session_id: session_id
    )

    begin
      # Get AI response using OpenAI
      ai_response = get_ai_response(user_message, current_user)
      
      # Save AI response
      assistant_chat = current_user.chat_messages.create!(
        content: ai_response,
        role: 'assistant',
        session_id: session_id
      )

      render_success({
        session_id: session_id,
        user_message: user_message,
        ai_response: ai_response,
        created_at: assistant_chat.created_at
      }, 'Query processed successfully')

    rescue => e
      render_error("AI service error: #{e.message}")
    end
  end

  private

  def get_ai_response(message, user)
    context = build_user_context(user)
    
    # Get recent conversation history for context
    recent_messages = user.chat_messages
                          .where(session_id: params[:session_id])
                          .order(:created_at)
                          .last(10)
    
    # Format messages for OpenAI
    messages = recent_messages.map do |chat_msg|
      {
        role: chat_msg.role,
        content: chat_msg.content
      }
    end
    
    # Add current message
    messages << { role: 'user', content: message }
    
    # Call OpenAI service
    openai_service = OpenaiService.new
    response = openai_service.chat_completion(messages, context)
    
    response || "Xin lỗi, tôi đang gặp sự cố kỹ thuật. Vui lòng thử lại sau hoặc tham gia thảo luận với cộng đồng."
  end

  def build_user_context(user)
    {
      location: user.location,
      children_ages: user.children_ages,
      parenting_goals: user.parenting_goals,
      preferences: user.preferences
    }
  end
end
