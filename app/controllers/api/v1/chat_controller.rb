class Api::V1::ChatController < ApplicationController
  def query
    user_message = params[:message]
    session_id = params[:session_id] || SecureRandom.uuid
    
    if !user_message.is_a?(String) || user_message.blank?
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
      result = get_ai_response(user_chat, current_user)
      
      # Save AI response
      assistant_chat = current_user.chat_messages.create!(
        content: result.text,
        role: 'assistant',
        session_id: session_id
      )

      render_success({
        session_id: session_id,
        user_message: user_message,
        ai_response: result.text,
        response_source: result.source,
        response_model: result.model,
        created_at: assistant_chat.created_at
      }, 'Query processed successfully')

    rescue StandardError
      render_error('ParentChat could not finish the request. Please try again.')
    end
  end

  private

  def get_ai_response(user_chat, user)
    # The user turn is already in this session. Include it exactly once.
    recent_messages = user.chat_messages
                          .where(session_id: user_chat.session_id)
                          .where.not(id: user_chat.id)
                          .order(:created_at, :id)
                          .last(9)
    messages = recent_messages.map { |chat| { role: chat.role, content: chat.content } }
    messages << { role: 'user', content: user_chat.content }
    OpenaiService.new.chat_completion_result(messages, build_user_context(user))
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
