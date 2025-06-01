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
    # Mock AI response for now - replace with actual OpenAI integration
    context = build_user_context(user)
    
    # This would be replaced with actual OpenAI API call
    mock_responses = [
      "Dựa trên thông tin của bạn, tôi khuyên bạn nên thử phương pháp sleep training dần dần. Bạn có thể tham gia nhóm 'Sleep Training Hanoi' để chia sẻ kinh nghiệm với các bậc phụ huynh khác.",
      "Đây là một câu hỏi rất hay! Với trẻ ở độ tuổi này, bạn có thể thử các hoạt động vui chơi giáo dục. Tôi gợi ý bạn xem thêm trong nhóm 'Hoạt động giáo dục cho trẻ' trên ParentCircle.",
      "Tôi hiểu lo lắng của bạn. Hãy thử tham khảo ý kiến từ cộng đồng phụ huynh tại Hà Nội trong nhóm thảo luận phù hợp. Bạn cũng có thể đặt lịch khám với bác sĩ nhi khoa gần nhà."
    ]
    
    mock_responses.sample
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
