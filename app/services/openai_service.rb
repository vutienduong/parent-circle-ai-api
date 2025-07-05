class OpenaiService
  include HTTParty
  base_uri 'https://api.openai.com/v1'

  def initialize
    @api_key = ENV['OPENAI_API_KEY']
    @options = {
      headers: {
        'Authorization' => "Bearer #{@api_key}",
        'Content-Type' => 'application/json'
      }
    }
  end

  def chat_completion(messages, user_context = {})
    return mock_response if @api_key.blank?

    system_prompt = build_system_prompt(user_context)
    
    body = {
      model: 'gpt-3.5-turbo',
      messages: [
        { role: 'system', content: system_prompt },
        *messages
      ],
      max_tokens: 500,
      temperature: 0.7
    }

    response = self.class.post('/chat/completions', @options.merge(body: body.to_json))

    if response.success?
      response.dig('choices', 0, 'message', 'content')
    else
      Rails.logger.error "OpenAI API Error: #{response.body}"
      fallback_response(messages.last['content'])
    end
  rescue => e
    Rails.logger.error "OpenAI Service Error: #{e.message}"
    fallback_response(messages.last['content'])
  end

  private

  def build_system_prompt(user_context)
    location = user_context[:location] || 'Việt Nam'
    children_ages = user_context[:children_ages] || []
    parenting_goals = user_context[:parenting_goals] || []

    prompt = <<~PROMPT
      Bạn là một chuyên gia tư vấn nuôi dạy con chuyên nghiệp tại #{location}. 
      
      Thông tin về người dùng:
      - Địa điểm: #{location}
      - Độ tuổi con: #{children_ages.join(', ')} tuổi
      - Mục tiêu nuôi dạy: #{parenting_goals.join(', ')}
      
      Hãy trả lời bằng tiếng Việt, thân thiện và hữu ích. Đưa ra lời khuyên thực tế, 
      phù hợp với văn hóa và điều kiện tại Việt Nam. Nếu cần thiết, gợi ý người dùng 
      tham gia các cộng đồng phụ huynh địa phương hoặc tìm kiếm sự hỗ trợ từ 
      chuyên gia y tế.
      
      Luôn nhớ rằng bạn không thể thay thế lời khuyên y tế chuyên nghiệp.
    PROMPT

    prompt
  end

  def mock_response
    responses = [
      "Đây là một câu hỏi rất hay! Dựa trên kinh nghiệm, tôi khuyên bạn nên thử phương pháp từng bước. Bạn có thể tham gia nhóm thảo luận với các phụ huynh khác trên ParentCircle để chia sẻ thêm kinh nghiệm.",
      "Tôi hiểu lo lắng của bạn. Đây là vấn đề khá phổ biến với trẻ ở độ tuổi này. Hãy thử áp dụng những phương pháp tích cực và kiên nhẫn. Nếu vấn đề kéo dài, nên tham khảo ý kiến bác sĩ nhi khoa.",
      "Cảm ơn bạn đã chia sẻ! Theo kinh nghiệm, việc tạo thói quen tích cực từ sớm rất quan trọng. Bạn có thể tham khảo thêm kinh nghiệm từ cộng đồng phụ huynh địa phương.",
      "Đây là giai đoạn phát triển bình thường của trẻ. Hãy kiên nhẫn và áp dụng các phương pháp giáo dục tích cực. Nếu cần hỗ trợ thêm, đừng ngần ngại liên hệ với các chuyên gia."
    ]
    
    responses.sample
  end

  def fallback_response(user_message)
    if user_message.downcase.include?('ngủ')
      "Về vấn đề giấc ngủ của trẻ, tôi khuyên bạn nên tạo thói quen đi ngủ đều đặn và môi trường ngủ thoải mái. Nếu vấn đề kéo dài, nên tham khảo ý kiến bác sĩ nhi khoa."
    elsif user_message.downcase.include?('ăn')
      "Việc ăn uống của trẻ rất quan trọng. Hãy tạo thói quen ăn đều đặn, đa dạng thực phẩm và kiên nhẫn với trẻ. Tham khảo ý kiến chuyên gia dinh dưỡng nếu cần thiết."
    elsif user_message.downcase.include?('học')
      "Việc học của trẻ cần được khuyến khích một cách tích cực. Hãy tạo môi trường học tập vui vẻ và phù hợp với độ tuổi. Khen ngợi những tiến bộ nhỏ của con."
    else
      "Cảm ơn bạn đã chia sẻ. Đây là vấn đề khá phổ biến trong việc nuôi dạy con. Tôi khuyên bạn nên kiên nhẫn và áp dụng các phương pháp giáo dục tích cực. Bạn cũng có thể tham gia thảo luận với các phụ huynh khác trên ParentCircle để chia sẻ kinh nghiệm."
    end
  end
end